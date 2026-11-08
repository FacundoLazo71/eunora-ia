package com.example.eunora.usage

const val USAGE_TAXONOMY = "categories-provisional-v1"
const val USAGE_MAPPING = "android-app-categories-v1"
const val WINDOW_MS = 60_000L

/** A provisional local catalogue, never a claim about the user's intention. */
object UsageCategories {
    private val known = mapOf(
        "com.google.android.youtube" to "video",
        "com.netflix.mediaclient" to "video",
        "com.zhiliaoapp.musically" to "video",
        "com.instagram.android" to "social",
        "com.facebook.katana" to "social",
        "com.reddit.frontpage" to "social",
        "com.twitter.android" to "social",
        "com.whatsapp" to "communication",
        "org.telegram.messenger" to "communication",
        "com.google.android.gm" to "communication",
        "com.microsoft.office.outlook" to "communication",
        "com.google.android.apps.messaging" to "communication",
        "com.spotify.music" to "entertainment",
    )
    fun category(packageName: String): String = known[packageName] ?: "unknown"
}

enum class SignalKind { RESUME, PAUSE, SCREEN_ON, SCREEN_OFF, LOCK, UNLOCK, STARTUP, SHUTDOWN }

/** Package and activity identifiers exist only in memory on this device. */
data class UsageSignal(val at: Long, val kind: SignalKind, val app: String = "", val instance: String = "")
data class CategoryUsage(var milliseconds: Long = 0, var openings: Int = 0)
data class UsageWindow(
    val start: Long,
    val end: Long,
    val focusId: String?,
    val categories: Map<String, CategoryUsage>,
    val unobserved: Long,
    val idle: Long,
    val excluded: Long,
    val contextKnown: Boolean = true,
)

/** Half-open windows, disjoint durations, no raw event persistence. */
class UsageAggregation(
    start: Long,
    private val ownPackage: String,
    private val multiResume: Boolean,
    private val focusId: String,
    private val emit: (UsageWindow) -> Unit,
) {
    var cursor = start
        private set
    private var beginning = start
    private var boundary = (start / WINDOW_MS + 1) * WINDOW_MS
    private var categories = linkedMapOf<String, CategoryUsage>()
    private val active = linkedMapOf<String, String>()
    private var interactive: Boolean? = null
    private var locked = false
    private var lastForeground: String? = null
    private var shutdown = false
    private var unobserved = 0L
    private var idle = 0L
    private var excluded = 0L

    fun seedOwnActivity(interactiveNow: Boolean, lockedNow: Boolean, ownForeground: Boolean = true) {
        interactive = interactiveNow
        locked = lockedNow
        if (ownForeground && interactiveNow && !lockedNow && !multiResume) {
            active["own"] = ownPackage
            lastForeground = ownPackage
        }
    }

    fun accept(signal: UsageSignal) {
        if (signal.at < cursor) return
        advance(signal.at)
        when (signal.kind) {
            SignalKind.RESUME -> {
                if (shutdown) return
                if (signal.app.isEmpty()) return
                if (!multiResume) active.clear()
                // Explicit screen-off/lock evidence takes precedence over a resume.
                if (interactive == null) interactive = true
                active[signal.instance.ifEmpty { signal.app }] = signal.app
                val packages = active.values.toSet()
                if (interactive == true && !locked && packages.size == 1 && lastForeground != signal.app) {
                    if (signal.app != ownPackage) {
                        categories.getOrPut(UsageCategories.category(signal.app)) { CategoryUsage() }.openings++
                    }
                    lastForeground = signal.app
                }
            }
            SignalKind.PAUSE -> {
                if (signal.app == ownPackage) active.remove("own")
                val key = signal.instance.ifEmpty { signal.app }
                if (active[key] == signal.app) active.remove(key)
            }
            SignalKind.SCREEN_OFF -> { interactive = false; active.clear(); lastForeground = null }
            SignalKind.SCREEN_ON -> { if (interactive != true) active.clear(); interactive = true }
            SignalKind.LOCK -> { locked = true; active.clear(); lastForeground = null }
            SignalKind.UNLOCK -> { if (locked) active.clear(); locked = false }
            SignalKind.STARTUP, SignalKind.SHUTDOWN -> {
                shutdown = signal.kind == SignalKind.SHUTDOWN
                active.clear()
                interactive = null
                lastForeground = null
            }
        }
    }

    fun advance(end: Long) {
        require(end >= cursor)
        while (cursor < end) {
            val until = minOf(end, boundary)
            val duration = until - cursor
            val packages = active.values.toSet()
            when {
                interactive == false || locked -> idle += duration
                interactive == null || packages.size != 1 -> unobserved += duration
                packages.single() == ownPackage -> excluded += duration
                else -> categories.getOrPut(UsageCategories.category(packages.single())) { CategoryUsage() }.milliseconds += duration
            }
            cursor = until
            if (cursor == boundary) flush()
        }
    }

    fun flush() {
        if (cursor <= beginning) return
        emit(UsageWindow(beginning, cursor, focusId, categories.mapValues { (_, value) -> value.copy() }, unobserved, idle, excluded))
        beginning = cursor
        boundary = (cursor / WINDOW_MS + 1) * WINDOW_MS
        categories = linkedMapOf()
        unobserved = 0
        idle = 0
        excluded = 0
    }

    fun advanceUnobserved(end: Long) {
        active.clear()
        interactive = null
        locked = false
        lastForeground = null
        advance(end)
    }
}

fun clockDiscontinuous(wallDelta: Long, elapsedDelta: Long): Boolean =
    elapsedDelta < 0 || kotlin.math.abs(wallDelta - elapsedDelta) > 2_000L
