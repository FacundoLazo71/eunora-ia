import 'package:flutter/material.dart';

import 'agenda_item.dart';
import 'contextual_agenda_plan.dart';

enum AgendaOverloadKind { overlap, capacity, longBlock }

/// Local, deterministic estimate from the selected day's agenda, not a diagnosis.
class AgendaOverload {
  const AgendaOverload({required this.kind, required this.reason,
    required this.affected, required this.pendingMinutes,
    required this.availableMinutes, required this.extraBreakMinutes});

  final AgendaOverloadKind kind;
  final String reason;
  final List<AgendaItem> affected;
  final int pendingMinutes, availableMinutes, extraBreakMinutes;
  int get requiredMinutes => pendingMinutes + extraBreakMinutes;

  static String formatMinutes(int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours == 0) return '$rest min';
    return rest == 0 ? '$hours h' : '$hours h $rest min';
  }

  static AgendaOverload? assess({required List<AgendaItem> items,
    required DateTime day, required AgendaPlanContext context}) {
    final planned = ContextualAgendaPlanner.sorted(items.where((i) =>
      i.time != null && DateUtils.isSameDay(i.scheduledDate ?? DateTime.now(), day)));
    final pending = planned.where((i) => !i.completed).toList();
    if (pending.isEmpty) return null;
    const from = ContextualAgendaPlanner.dayStart;
    const to = ContextualAgendaPlanner.dayEnd;
    int clippedStart(AgendaItem i) => ContextualAgendaPlanner.start(i).clamp(from, to).toInt();
    int clippedEnd(AgendaItem i) => ContextualAgendaPlanner.end(i).clamp(from, to).toInt();
    // Completed commitments occupy part of the day's planning window only once.
    var used = 0;
    var cursor = from;
    for (final item in planned.where((i) => i.completed)) {
      final start = clippedStart(item);
      final end = clippedEnd(item);
      final beginning = start > cursor ? start : cursor;
      if (end > beginning) used += end - beginning;
      if (end > cursor) cursor = end;
    }
    final available = to - from - used;
    final load = pending.fold<int>(0, (sum, i) => sum +
      (ContextualAgendaPlanner.flexible(i) ? ContextualAgendaPlanner.duration(i) : clippedEnd(i) - clippedStart(i)));
    final work = pending.where(ContextualAgendaPlanner.isWork).toList();
    final flexibleWork = work.where(ContextualAgendaPlanner.flexible).toList();
    final plannedBreaks = pending.where((i) => i.id.startsWith('pause-replan-'))
        .fold<int>(0, (sum, i) => sum + clippedEnd(i) - clippedStart(i));
    final desiredBreaks = flexibleWork.fold<int>(0, (sum, i) => sum + context.breakMinutes *
      (ContextualAgendaPlanner.canSplit(i) ? (ContextualAgendaPlanner.duration(i) + context.blockMinutes - 1) ~/ context.blockMinutes : 1));
    final extraBreaks = (desiredBreaks - plannedBreaks).clamp(0, to - from).toInt();
    AgendaOverload result(AgendaOverloadKind kind, String reason, List<AgendaItem> affected) =>
      AgendaOverload(kind: kind, reason: reason, affected: affected,
        pendingMinutes: load, availableMinutes: available, extraBreakMinutes: extraBreaks);
    for (var a = 0; a < planned.length; a++) {
      for (var b = a + 1; b < planned.length; b++) {
        if (planned[a].completed && planned[b].completed) continue;
        if (ContextualAgendaPlanner.overlaps(planned[a], planned[b])) {
          return result(AgendaOverloadKind.overlap, 'Dos actividades coinciden en el horario.', [planned[a], planned[b]]);
        }
      }
    }
    if (load + extraBreaks > available) {
      final longest = List<AgendaItem>.of(pending)..sort((a, b) => ContextualAgendaPlanner.duration(b).compareTo(ContextualAgendaPlanner.duration(a)));
      return result(AgendaOverloadKind.capacity, 'Tus actividades y descansos superan el tiempo disponible.', longest.take(3).toList());
    }
    // A continuous stretch is interrupted by enough free minutes for a pause.
    // Only suggest a block adjustment if there is a flexible work activity.
    final stretch = <AgendaItem>[];
    var stretchStart = 0;
    var stretchEnd = 0;
    for (final item in flexibleWork) {
      final start = ContextualAgendaPlanner.start(item);
      final end = ContextualAgendaPlanner.end(item);
      if (stretch.isEmpty || start - stretchEnd >= context.breakMinutes) {
        stretch.clear();
        stretchStart = start;
        stretchEnd = end;
      }
      stretch.add(item);
      if (end > stretchEnd) stretchEnd = end;
      final threshold = context.needsRest ? context.blockMinutes : context.blockMinutes * 2;
      if (stretchEnd - stretchStart > threshold && stretch.any(ContextualAgendaPlanner.flexible)) {
        // A single fixed-length goal task cannot be split automatically.
        if (stretch.length == 1 && !ContextualAgendaPlanner.canSplit(item)) continue;
        final reason = context.energy != null && context.energy! <= 2
            ? 'Tienes un bloque largo y poca energía.'
            : context.needsRest ? 'Tu descanso pide bloques más ligeros.'
            : 'Tienes un bloque largo sin pausas.';
        return result(AgendaOverloadKind.longBlock, reason, List.of(stretch));
      }
    }
    return null;
  }

  /// Order-independent signature, so edits/completion can reveal a new suggestion.
  String signature(List<AgendaItem> items, DateTime day) {
    final rows = items.where((i) => DateUtils.isSameDay(i.scheduledDate ?? DateTime.now(), day))
      .map((i) => '${i.id}/${i.title}/${i.time}/${i.durationMinutes}/${i.completed}/${i.goalId}/${i.kind}/${i.source}/${i.taskId}/${i.habitId}')
      .toList()..sort();
    return '${DateUtils.dateOnly(day)}|${kind.name}|$reason|$pendingMinutes|$availableMinutes|$extraBreakMinutes|${rows.join("|")}';
  }
}
