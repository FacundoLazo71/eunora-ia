package com.example.eunora.usage

import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.PowerManager
import android.os.SystemClock

data class CapturePolicy(val owner: String, val focusId: String, val workEnd: Long)

/** A single serial worker shared by the activity and its visible focus service. */
class UsageCaptureRuntime private constructor(private val context: Context) {
    companion object {
        @Volatile private var instance: UsageCaptureRuntime? = null
        fun get(context: Context): UsageCaptureRuntime = instance ?: synchronized(this) {
            instance ?: UsageCaptureRuntime(context.applicationContext).also { instance = it }
        }
    }
    private val thread = HandlerThread("eunora-usage").apply { start() }
    val worker = Handler(thread.looper)
    private val main = Handler(context.mainLooper)
    private val reader = AndroidUsageReader(context)
    private val store = UsageWindowStore(context)
    private var policy: CapturePolicy? = null
    private var aggregation: UsageAggregation? = null
    private var captureCursor: UsageCaptureCursor? = null
    private var leaseEnd = 0L
    private var wall = System.currentTimeMillis()
    private var elapsed = SystemClock.elapsedRealtime()
    private var reason = "no_active_focus"
    private val synthetic = mutableListOf<UsageSignal>()
    @Volatile var generation = 0L
        private set
    @Volatile var serviceRunning = false
        private set

    fun dispatch(action: () -> Map<String, Any?>, complete: (Map<String, Any?>?, Exception?) -> Unit) {
        worker.post {
            try { val value = action(); main.post { complete(value, null) } }
            catch (error: Exception) {
                runCatching { stop("storage_or_platform_error", System.currentTimeMillis()) }
                main.post { complete(null, error) }
            }
        }
    }

    fun status(owner: String?): Map<String, Any?> {
        val now = System.currentTimeMillis()
        val access = reader.access()
        if (!store.healthy) reason = "storage_or_platform_error"
        if (policy != null && access != "granted") stop(access, now)
        if (policy != null && SystemClock.elapsedRealtime() >= leaseEnd) waitForConsent()
        if (policy != null && now >= policy!!.workEnd) stop("no_active_focus", policy!!.workEnd)
        val matching = owner == null || owner == store.owner
        return mapOf("permission" to access, "state" to if (matching) reason else "profile_changed",
            "running" to (matching && serviceRunning && policy != null && aggregation != null), "taxonomy_version" to USAGE_TAXONOMY,
            "mapping_version" to USAGE_MAPPING) + if (owner == null) emptyMap() else store.snapshot(owner, now)
    }

    fun configure(owner: String, focusId: String?, workEnd: Long?, allowed: Boolean, foreground: Boolean): Map<String, Any?> {
        val now = System.currentTimeMillis()
        if (!store.healthy) { stop("storage_or_platform_error", now); return status(owner) }
        if (owner != store.owner) { stop("profile_changed", now); store.bind(owner) }
        if (!allowed || focusId == null || workEnd == null || workEnd <= now) {
            stop(if (allowed) "no_active_focus" else "consent_required", now)
            return status(owner)
        }
        if (store.paused) { stop("paused", now); return status(owner) }
        val access = reader.access()
        if (access != "granted") { stop(access, now); return status(owner) }
        if (now < store.lastEnd) { stop("clock_changed", now); return status(owner) }
        val next = CapturePolicy(owner, focusId, minOf(workEnd, now + 86_400_000L))
        if (policy?.owner != owner || policy?.focusId != focusId || aggregation == null) {
            if (serviceRunning && policy?.owner == owner && policy?.focusId == focusId) {
                aggregation?.flush()
            } else { stop("changing_context", now) }
            policy = next
            aggregation = UsageAggregation(now, context.packageName, Build.VERSION.SDK_INT >= 29, focusId) {
                store.append(it, System.currentTimeMillis())
            }.also {
                it.seedOwnActivity(context.getSystemService(PowerManager::class.java).isInteractive,
                    context.getSystemService(KeyguardManager::class.java).isKeyguardLocked, foreground)
            }
            captureCursor = UsageCaptureCursor(aggregation!!, reader::read)
            wall = now
            elapsed = SystemClock.elapsedRealtime()
        } else { policy = next }
        leaseEnd = SystemClock.elapsedRealtime() + 120_000L
        if (!serviceRunning) {
            if (!foreground) { stop("waiting_foreground", now); return status(owner) }
            reason = "starting"
            main.post {
                try {
                    val intent = Intent(context, UsageCaptureService::class.java)
                        .putExtra("generation", generation)
                    if (Build.VERSION.SDK_INT >= 26) context.startForegroundService(intent) else context.startService(intent)
                } catch (_: RuntimeException) {
                    worker.post { stop("background_unavailable", System.currentTimeMillis()) }
                }
            }
        } else { reason = "capturing" }
        return status(owner)
    }

    fun pause(owner: String, paused: Boolean, expectedVersion: Long? = null): Map<String, Any?> {
        if (owner != store.owner) { stop("profile_changed", System.currentTimeMillis()); store.bind(owner) }
        if (!paused && expectedVersion != store.pauseVersion) return status(owner)
        store.setPaused(paused)
        if (paused) stop("paused", System.currentTimeMillis())
        return status(owner)
    }

    fun stop(state: String, at: Long): Map<String, Any?> {
        val current = aggregation
        val currentCursor = captureCursor
        val cutoff = minOf(at, policy?.workEnd ?: at)
        aggregation = null
        captureCursor = null
        policy = null
        synthetic.clear()
        generation++
        serviceRunning = false
        leaseEnd = 0
        reason = state
        try {
            if (current != null) {
                currentCursor?.finish(cutoff) ?: current.flush()
                if (current.cursor > at) store.invalidateContextAfter(at)
            }
        } finally { main.post { context.stopService(Intent(context, UsageCaptureService::class.java)) } }
        return mapOf("state" to state)
    }

    /** Keep the user-started focus service, but query no usage until a fresh grant. */
    fun waitForConsent(): Map<String, Any?> {
        val current = aggregation
        val currentCursor = captureCursor
        aggregation = null
        captureCursor = null
        synthetic.clear()
        leaseEnd = 0
        reason = "confirmation_required"
        if (current != null) currentCursor?.finish(minOf(System.currentTimeMillis(), policy?.workEnd ?: Long.MAX_VALUE)) ?: current.flush()
        return mapOf("state" to reason, "running" to false)
    }

    fun serviceStarted(token: Long) { worker.post {
        runCatching { if (policy == null) stop(reason, System.currentTimeMillis()) else if (token == generation) { serviceRunning = true; reason = "capturing"; collect() } }
            .onFailure { runCatching { stop("storage_or_platform_error", System.currentTimeMillis()) } }
    } }
    fun serviceStopped(token: Long) { worker.post { runCatching { if (token == generation) { serviceRunning = false; if (policy != null) stop("service_stopped", System.currentTimeMillis()) } } } }
    fun userStopped() { worker.post {
        val saved = runCatching { store.setPaused(true) }
        runCatching { stop(if (saved.isSuccess) "paused" else "storage_or_platform_error", System.currentTimeMillis()) }
    } }
    fun permissionChanged() { worker.post { runCatching { if (reader.access() != "granted") stop("denied", System.currentTimeMillis()) } } }

    fun screen(kind: SignalKind) {
        worker.post {
            if (aggregation != null) synthetic.add(UsageSignal(System.currentTimeMillis(), kind))
        }
    }

    fun collect() {
        val active = policy ?: return
        val now = System.currentTimeMillis()
        val tick = SystemClock.elapsedRealtime()
        if (!serviceRunning) return
        if (aggregation == null && now >= active.workEnd) { stop("no_active_focus", active.workEnd); return }
        val accumulator = aggregation ?: return
        if (clockDiscontinuous(now - wall, tick - elapsed)) { stop("clock_changed", accumulator.cursor); return }
        wall = now
        elapsed = tick
        if (tick >= leaseEnd) { waitForConsent(); return }
        if (reader.access() != "granted") { stop(reader.access(), now); return }
        val cursor = captureCursor ?: return
        if (!cursor.collect(now, active.workEnd, synthetic)) { stop("unavailable", now); return }
        synthetic.removeAll { it.at < accumulator.cursor }
        if (now >= active.workEnd) stop("no_active_focus", active.workEnd)
    }
}
