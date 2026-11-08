package com.example.eunora.usage

import android.content.Context
import android.content.Intent
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.os.Build
import android.os.ParcelFileDescriptor
import android.os.SystemClock
import android.provider.Settings
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.After
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

@RunWith(AndroidJUnit4::class)
class UsageCaptureAndroidTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context: Context = instrumentation.targetContext
    private val runtime = UsageCaptureRuntime.get(context)
    private val owner = "instrumented-owner"

    private fun shell(command: String): String = ParcelFileDescriptor.AutoCloseInputStream(
        instrumentation.uiAutomation.executeShellCommand(command)
    ).bufferedReader().use { it.readText() }

    private fun call(action: () -> Map<String, Any?>): Map<String, Any?> {
        val ready = CountDownLatch(1)
        var output: Map<String, Any?>? = null
        var failure: Exception? = null
        runtime.dispatch(action) { value, error -> output = value; failure = error; ready.countDown() }
        assertTrue("Native capture worker did not respond", ready.await(15, TimeUnit.SECONDS))
        if (failure != null) throw failure!!
        return output!!
    }

    private fun launch() {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)!!
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        instrumentation.startActivitySync(intent)
        instrumentation.waitForIdleSync()
    }

    private fun allow() {
        shell("input keyevent KEYCODE_WAKEUP")
        shell("input keyevent 82")
        shell("appops set ${context.packageName} GET_USAGE_STATS allow")
        assertEquals("granted", AndroidUsageReader(context).access())
    }

    private fun start(): Map<String, Any?> {
        allow(); launch()
        val state = call { runtime.status(owner) }
        call { runtime.pause(owner, false, (state["pause_version"] as? Number)?.toLong() ?: 0) }
        call { runtime.configure(owner, "00000000-0000-4000-8000-000000000001", System.currentTimeMillis() + 300_000, true, true) }
        val limit = SystemClock.elapsedRealtime() + 10_000
        while (SystemClock.elapsedRealtime() < limit) {
            val current = call { runtime.status(owner) }
            if (current["running"] == true) return current
            SystemClock.sleep(100)
        }
        throw AssertionError("Foreground capture did not start")
    }

    @Before fun clean() { call { runtime.stop("test_setup", System.currentTimeMillis()) } }
    @After fun finish() {
        call { runtime.stop("test_finished", System.currentTimeMillis()) }
        shell("appops set ${context.packageName} GET_USAGE_STATS ignore")
    }

    @Test fun deniedPermissionDoesNotReturnEmptyUsageAsIfItWereZero() {
        shell("appops set ${context.packageName} GET_USAGE_STATS ignore")
        val reader = AndroidUsageReader(context)
        assertEquals("denied", reader.access())
        val now = System.currentTimeMillis()
        assertNull(reader.read(now - 60_000, now))
    }

    @Test fun actualAppTransitionsProduceLocalCategoryDurations() {
        allow()
        val reader = AndroidUsageReader(context)
        // UserManager can be unlocked before UsageStats has consumed boot events.
        // Require observable SDK data before measuring a controlled visit.
        val readyBy = SystemClock.elapsedRealtime() + 30_000
        var ready = false
        do {
            val now = System.currentTimeMillis()
            ready = reader.read(now - 600_000, now)?.isNotEmpty() == true
            if (!ready) SystemClock.sleep(300)
        } while (!ready && SystemClock.elapsedRealtime() < readyBy)
        assertTrue("Android usage stream was not ready after granting access", ready)
        val start = System.currentTimeMillis()
        // Exercise the reader independently of Flutter engine startup. Dwell on
        // both sides of the measured visit instead of clipping a resume at the
        // wall-clock boundary while Android converts its event timestamps.
        val home = "am start -W -a android.intent.action.MAIN -c android.intent.category.HOME"
        shell(home)
        SystemClock.sleep(2_000)
        val started = shell("am start -W -a ${Settings.ACTION_SETTINGS}")
        assertFalse("Settings could not start", started.contains("Error:"))
        SystemClock.sleep(2_000)
        shell(home)
        SystemClock.sleep(2_000)
        val end = System.currentTimeMillis()
        var events: List<UsageSignal>? = null
        var entered: UsageSignal? = null
        var exited: UsageSignal? = null
        val timeout = SystemClock.elapsedRealtime() + 15_000
        do {
            events = reader.read(start, end)
            val resume = events?.firstOrNull { it.kind == SignalKind.RESUME && it.app == "com.android.settings" }
            entered = resume
            exited = events?.firstOrNull { resume != null && it.kind == SignalKind.PAUSE && it.app == resume.app && it.at > resume.at }
            if (exited != null) break
            SystemClock.sleep(300)
        } while (SystemClock.elapsedRealtime() < timeout)
        if (entered == null || exited == null) {
            // Only test failures expose SDK counts/times, never real package data.
            val raw = context.getSystemService(UsageStatsManager::class.java).queryEvents(start - 60_000, end + 60_000)
            val sample = UsageEvents.Event()
            val times = mutableListOf<String>()
            while (raw.hasNextEvent() && times.size < 30) {
                raw.getNextEvent(sample)
                times.add("${sample.eventType}@${sample.timeStamp - start}")
            }
            fail("Settings visit missing: API ${Build.VERSION.SDK_INT}, permission ${AndroidUsageReader(context).access()}, range $start..$end, signals ${events?.size}, SDK types/offsets $times")
        }
        val windows = mutableListOf<UsageWindow>()
        val accumulator = UsageAggregation(start, context.packageName, Build.VERSION.SDK_INT >= 29, "focus", windows::add)
        events!!.forEach(accumulator::accept)
        accumulator.advance(end); accumulator.flush()
        assertTrue(windows.sumOf { it.categories["unknown"]?.milliseconds ?: 0 } >= exited!!.at - entered!!.at)
        assertEquals(end - start, windows.sumOf { it.unobserved + it.idle + it.excluded + it.categories.values.sumOf { category -> category.milliseconds } })
    }

    @Test fun foregroundCaptureHonorsPauseAndRevokedPermission() {
        assertEquals(true, start()["running"])
        call { runtime.waitForConsent() }
        assertEquals(false, call { runtime.status(owner) }["running"])
        assertEquals(true, runtime.serviceRunning)
        val renewed = call { runtime.configure(owner, "00000000-0000-4000-8000-000000000001", System.currentTimeMillis() + 300_000, true, false) }
        assertEquals(true, renewed["running"])
        val paused = call { runtime.pause(owner, true) }
        assertEquals(false, paused["running"])
        assertEquals(true, paused["paused"])
        val retry = call { runtime.configure(owner, "00000000-0000-4000-8000-000000000001", System.currentTimeMillis() + 60_000, true, true) }
        assertEquals(false, retry["running"])
        assertEquals("paused", retry["state"])
        val version = (retry["pause_version"] as Number).toLong()
        // An old grant response must not override a newer stop from the notification.
        call { runtime.pause(owner, true) }
        assertEquals(true, call { runtime.pause(owner, false, version) }["paused"])
        val latest = call { runtime.status(owner) }
        call { runtime.pause(owner, false, (latest["pause_version"] as Number).toLong()) }
        start()
        shell("appops set ${context.packageName} GET_USAGE_STATS ignore")
        val revoked = call { runtime.status(owner) }
        assertEquals("denied", revoked["permission"])
        assertEquals(false, revoked["running"])
    }

    @Test fun noConsentAndBackgroundStartRemainStopped() {
        allow(); launch()
        assertEquals(false, call { runtime.configure("owner-other", null, null, false, true) }["running"])
        val state = call { runtime.configure("owner-other", "00000000-0000-4000-8000-000000000001", System.currentTimeMillis() + 60_000, true, false) }
        assertEquals(false, state["running"])
        assertEquals("waiting_foreground", state["state"])
    }

    @Test fun aggregatePersistenceIsPrivateOwnerScopedAndContextCanBeInvalidated() {
        val name = "eunora_usage_instrumented"
        context.deleteSharedPreferences(name)
        val store = UsageWindowStore(context, name)
        store.bind("first")
        val now = System.currentTimeMillis()
        store.append(UsageWindow(now - 60_000, now, "focus", mapOf("video" to CategoryUsage(30_000, 1)), 30_000, 0, 0), now)
        val recreated = UsageWindowStore(context, name)
        val snapshot = recreated.snapshot("first", now)
        assertEquals(1, (snapshot["windows"] as List<*>).size)
        val text = snapshot.toString()
        assertFalse(text.contains("com.google.android.youtube"))
        assertFalse(text.contains("package_name"))
        recreated.invalidateContextAfter(now - 1)
        assertNull(((recreated.snapshot("first", now)["windows"] as List<*>).single() as Map<*, *>)["focus_session_id"])
        recreated.bind("second")
        assertTrue((recreated.snapshot("first", now)["windows"] as List<*>).isEmpty())
        assertTrue((recreated.snapshot("second", now)["windows"] as List<*>).isEmpty())
        context.deleteSharedPreferences(name)
    }
}
