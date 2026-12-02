import 'package:flutter/material.dart';

import '../../goals/domain/goals_data.dart';
import 'agenda_item.dart';

/// Local proposal for the presentation. No model inference or network calls.
class AgendaPlanContext {
  const AgendaPlanContext({this.intention, this.category, this.energy,
    this.sleepMinutes, this.sleepAverageMinutes, this.focusHour, this.goals = const []});
  final String? intention, category;
  final int? energy, sleepMinutes, sleepAverageMinutes, focusHour;
  final List<EunoraGoal> goals;
  // A drop of at least one hour versus the user's own recent average.
  static bool sleepRequiresRest(int? latest, int? average) =>
      latest != null && average != null && average - latest >= 60;
  bool get needsRest => (energy != null && energy! <= 2) ||
      sleepRequiresRest(sleepMinutes, sleepAverageMinutes) ||
      category == 'descanso';
  int get blockMinutes => needsRest ? 25 : 45;
  int get breakMinutes => needsRest ? 10 : 5;
}

class ContextualAgendaPlan {
  const ContextualAgendaPlan({required this.before, required this.after,
    required this.reasons, this.conflict, this.pauseCount = 0});
  final List<AgendaItem> before, after;
  final Map<String, String> reasons;
  final String? conflict;
  final int pauseCount;
  bool get canApply => conflict == null;
  int get changedCount => before.where((old) => after.any((next) =>
    next.id == old.id && (next.time != old.time ||
      next.durationMinutes != old.durationMinutes))).length;
}

abstract final class ContextualAgendaPlanner {
  static const dayStart = 8 * 60;
  static const dayEnd = 20 * 60;
  static bool isWork(AgendaItem item) => item.kind == AgendaActivityKind.study || item.kind == AgendaActivityKind.work;
  static bool canSplit(AgendaItem item) => isWork(item) && item.source == AgendaSource.activity && item.taskId == null;
  static int start(AgendaItem item) => item.time!.hour * 60 + item.time!.minute;
  static int duration(AgendaItem item) => (item.durationMinutes ?? 30).clamp(1, 1440).toInt();
  static int end(AgendaItem item) => start(item) + duration(item);
  static bool overlaps(AgendaItem a, AgendaItem b) => a.time != null &&
      b.time != null && start(a) < end(b) && start(b) < end(a);
  static TimeOfDay clock(int minute) => TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
  static bool flexible(AgendaItem item) => !item.completed && item.time != null &&
      item.habitId == null && item.source != AgendaSource.habit &&
      (item.goalId != null || item.id == 'project');
  static List<AgendaItem> sorted(Iterable<AgendaItem> items) => items.toList()
    ..sort((a,b) => (a.time == null ? 1440 : start(a)).compareTo(b.time == null ? 1440 : start(b)));

  static ContextualAgendaPlan propose({required List<AgendaItem> items,
    required DateTime day, required AgendaPlanContext context, AgendaItem? unexpected}) {
    final before = sorted(items.where((i) => DateUtils.isSameDay(i.scheduledDate ?? DateTime.now(), day)));
    final tasks = before.where(flexible).toList();
    // Pending pauses from a previous proposal are recalculated, not duplicated.
    final fixed = before.where((i) => !flexible(i) &&
      !(tasks.isNotEmpty && !i.completed && i.id.startsWith('pause-replan-'))).toList();
    final reasons = <String,String>{};
    ContextualAgendaPlan blocked(String message) => ContextualAgendaPlan(
      before: before, after: before, reasons: const {}, conflict: message);
    if (unexpected != null) {
      if (unexpected.time == null) return blocked('Elige un horario para el imprevisto.');
      if (end(unexpected) > 1440) return blocked('El imprevisto debe terminar dentro del día.');
      for (final i in fixed) {
        if (overlaps(i, unexpected)) return blocked('El horario coincide con ${i.title}. Elige otro.');
      }
      fixed.add(unexpected.copyWith(scheduledDate: day, subtitle: 'Imprevisto · ${duration(unexpected)} min'));
      reasons[unexpected.id] = 'Nuevo compromiso';
    }
    for (var a = 0; a < fixed.length; a++) {
      for (var b = a + 1; b < fixed.length; b++) {
        if (overlaps(fixed[a], fixed[b])) return blocked('Hay compromisos fijos que coinciden. Revísalos en tu agenda.');
      }
    }
    final occupied = fixed.toList();
    EunoraGoal? goal(AgendaItem item) => context.goals.where((g) => g.id == item.goalId).firstOrNull;
    int priority(AgendaItem item) {
      final g = goal(item);
      var score = 0;
      if (g?.deadline != null) {
        final days = DateUtils.dateOnly(g!.deadline!).difference(DateUtils.dateOnly(day)).inDays;
        score += days <= 1 ? 100 : days <= 7 ? 40 : 10;
      }
      if (g?.duration == GoalDuration.thisWeek) score += 20;
      if (context.category == 'enfoque' && item.kind == AgendaActivityKind.study) score += 30;
      if ((context.category == 'descanso' || context.category == 'bienestar') && item.kind == AgendaActivityKind.wellbeing) score += 30;
      if (context.category == 'organizacion' && item.goalId != null) score += 15;
      return score;
    }
    tasks.sort((a,b) { final p = priority(b).compareTo(priority(a)); return p != 0 ? p : start(a).compareTo(start(b)); });
    final usedIds = items.map((i) => i.id).toSet()..addAll(fixed.map((i) => i.id));
    var serial = 0;
    String nextId(String base) { String id; do { id = '$base-replan-${serial++}'; } while (usedIds.contains(id)); usedIds.add(id); return id; }
    bool free(int from, int to, List<AgendaItem> placed) =>
        !placed.any((i) => i.time != null && from < end(i) && start(i) < to);
    var pauseCount = 0;
    for (final task in tasks) {
      final work = isWork(task);
      final split = canSplit(task);
      final length = duration(task);
      final chunks = <int>[];
      var remaining = length;
      while (remaining > 0) {
        final chunk = split && remaining > context.blockMinutes ? context.blockMinutes : remaining;
        chunks.add(chunk); remaining -= chunk;
      }
      // Plan an entire task or leave its original duration unscheduled.
      final draft = <AgendaItem>[];
      final localReasons = <String,String>{};
      var failed = false;
      for (var attempt = 0; attempt < 2; attempt++) {
        draft.clear(); localReasons.clear();
        var cursor = dayStart;
        failed = false;
        for (var index = 0; index < chunks.length; index++) {
        final chunk = chunks[index];
        final breakLength = work ? context.breakMinutes : 0;
        final candidates = <int>[];
        for (var minute = cursor; minute + chunk + breakLength <= dayEnd; minute += 5) {
          if (free(minute, minute + chunk + breakLength, [...occupied, ...draft])) candidates.add(minute);
        }
        if (candidates.isEmpty) { failed = true; break; }
        final target = index > 0 || attempt > 0 ? cursor : (work && context.focusHour != null ? context.focusHour! * 60 : start(task));
        candidates.sort((a,b) { final d = (a-target).abs().compareTo((b-target).abs()); return d != 0 ? d : a.compareTo(b); });
        final minute = candidates.first;
        final id = index == 0 ? task.id : nextId(task.id);
        final title = chunks.length > 1 ? '${task.title} · bloque ${index+1}/${chunks.length}' : task.title;
        final item = index == 0 ? task.copyWith(title: title, time: clock(minute), durationMinutes: chunk,
          subtitle: chunks.length > 1 ? 'Bloque de enfoque · $chunk min' : task.subtitle, scheduledDate: day) : AgendaItem(
          id: id, title: title, subtitle: 'Bloque de enfoque · $chunk min', kind: task.kind,
          time: clock(minute), durationMinutes: chunk, goalId: task.goalId, scheduledDate: day);
        draft.add(item);
        if (chunks.length > 1) {
          localReasons[id] = context.needsRest ? 'Bloques cortos para cuidar tu energía' : 'Alterna enfoque y descanso';
        } else if (minute != start(task)) {
          localReasons[id] = work && context.focusHour != null && (minute - context.focusHour! * 60).abs() <= 60
              ? 'Cerca de tu mejor horario de enfoque' : 'Espacio libre sin mover compromisos';
        }
        if (breakLength > 0) {
          final pause = AgendaItem(id: nextId('pause'), title: context.needsRest ? 'Pausa de recuperación' : 'Pausa consciente',
            subtitle: 'Descanso · $breakLength min', kind: AgendaActivityKind.wellbeing, time: clock(minute + chunk),
            durationMinutes: breakLength, scheduledDate: day);
          draft.add(pause); localReasons[pause.id] = 'Tiempo para descansar';
        }
        cursor = minute + chunk + breakLength;
        }
        if (!failed) break;
      }
      if (failed) {
        occupied.add(task.copyWith(clearTime: true));
        reasons[task.id] = 'Sin espacio suficiente; queda pendiente';
      } else {
        occupied.addAll(draft);
        reasons.addAll(localReasons);
        pauseCount += draft.length - chunks.length;
      }
    }
    return ContextualAgendaPlan(before: before, after: sorted(occupied), reasons: reasons, pauseCount: pauseCount);
  }
}
