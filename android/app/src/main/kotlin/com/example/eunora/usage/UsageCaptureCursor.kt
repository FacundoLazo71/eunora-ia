package com.example.eunora.usage

const val USAGE_QUERY_MARGIN_MS = 2_000L
const val USAGE_POLL_MS = 15_000L
// Keep one aggregation window mutable. Publication time is not event time.
const val USAGE_REPLAY_MS = WINDOW_MS

/** Only the settled prefix reaches aggregation; overlapping SDK reads cannot double count. */
class UsageCaptureCursor(
    private val aggregation: UsageAggregation,
    private val read: (Long, Long) -> List<UsageSignal>?,
) {
    var observedThrough = aggregation.cursor
        private set

    fun collect(now: Long, workEnd: Long, synthetic: List<UsageSignal> = emptyList()): Boolean {
        val start = aggregation.cursor
        val end = minOf(now - USAGE_QUERY_MARGIN_MS, workEnd)
        if (end <= start) return true
        val events = read(start, end) ?: return false
        val settled = minOf(end, maxOf(start, now - USAGE_QUERY_MARGIN_MS - USAGE_REPLAY_MS))
        (events + synthetic).filter { it.at >= start && it.at < settled }
            .distinct().sortedBy { it.at }.forEach(aggregation::accept)
        aggregation.advance(settled)
        observedThrough = end
        return true
    }

    /** Stop immediately. An unsettled tail is missing coverage, never inferred usage. */
    fun finish(at: Long) {
        if (at > aggregation.cursor) aggregation.advanceUnobserved(at)
        aggregation.flush()
    }
}
