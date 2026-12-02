import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eunora/features/agenda/domain/agenda_item.dart';
import 'package:eunora/features/agenda/domain/contextual_agenda_plan.dart';
import 'package:eunora/features/agenda/data/agenda_session_store.dart';

void main() {
  final day = DateTime(2026, 12, 2);
  AgendaItem task(String id, int h, int m, int duration, {bool flexible = false}) => AgendaItem(
    id: id, title: id, subtitle: '$duration min', kind: AgendaActivityKind.work,
    time: TimeOfDay(hour: h, minute: m), durationMinutes: duration,
    goalId: flexible ? 'goal' : null, scheduledDate: day,
  );
  test('low energy creates shorter blocks, rests and preserves commitments and effort', () {
    final original = task('proposal', 10, 0, 90, flexible: true);
    final meeting = task('meeting', 12, 0, 30);
    final newMeeting = task('new', 10, 0, 30);
    final plan = ContextualAgendaPlanner.propose(items: [original, meeting], day: day,
      context: const AgendaPlanContext(energy: 2, focusHour: 10), unexpected: newMeeting);
    expect(plan.canApply, isTrue);
    expect(plan.after.firstWhere((i) => i.id == 'meeting'), same(meeting));
    expect(plan.after.firstWhere((i) => i.id == 'new').time, newMeeting.time);
    final blocks = plan.after.where((i) => i.goalId == 'goal').toList();
    expect(blocks.length, 4);
    expect(blocks.fold<int>(0, (sum,i) => sum + i.durationMinutes!), 90);
    expect(blocks.every((i) => i.durationMinutes! <= 25), isTrue);
    expect(plan.pauseCount, 4);
    expect(plan.after.where((i) => i.id.startsWith('pause-replan-')).every((i) => i.durationMinutes == 10), isTrue);
    for (var i=0; i<plan.after.length; i++) {
      for (var j=i+1; j<plan.after.length; j++) {
        expect(ContextualAgendaPlanner.overlaps(plan.after[i], plan.after[j]), isFalse);
      }
    }
    expect(original.durationMinutes, 90);
    final again = ContextualAgendaPlanner.propose(items: plan.after, day: day,
      context: const AgendaPlanContext(energy: 2, focusHour: 10));
    expect(again.after.where((i) => i.id.startsWith('pause-replan-')).length, 4);
  });
  test('normal energy uses longer blocks and short breaks', () {
    final plan = ContextualAgendaPlanner.propose(items: [task('work', 10, 0, 90, flexible: true)],
      day: day, context: const AgendaPlanContext(energy: 4));
    expect(plan.pauseCount, 2);
    expect(plan.after.where((i) => i.goalId == 'goal').map((i) => i.durationMinutes), [45,45]);
  });
  test('conflicting fixed appointments prevent applying the proposal', () {
    final fixed = task('fixed', 12, 0, 60);
    final plan = ContextualAgendaPlanner.propose(items: [fixed], day: day,
      context: const AgendaPlanContext(), unexpected: task('new', 12, 30, 30));
    expect(plan.canApply, isFalse);
    expect(plan.after, [fixed]);
  });
  test('when there is no space, the full activity remains pending', () {
    final plan = ContextualAgendaPlanner.propose(items: [task('fixed', 8, 0, 720),
      task('work', 10, 0, 90, flexible: true)], day: day, context: const AgendaPlanContext());
    final pending = plan.after.firstWhere((i) => i.id == 'work');
    expect(pending.time, isNull);
    expect(pending.durationMinutes, 90);
    expect(plan.pauseCount, 0);
  });
  test('apply and undo affect only the selected date', () async {
    final original = task('work', 10, 0, 90, flexible: true);
    final tomorrow = original.copyWith(scheduledDate: day.add(const Duration(days: 1)));
    final store = AgendaSessionStore(initialItems: [original,tomorrow]);
    final plan = ContextualAgendaPlanner.propose(items: store.items, day: day, context: const AgendaPlanContext());
    await store.replaceLocalDay(day, plan.after);
    expect(store.items.contains(tomorrow), isTrue);
    expect(store.items.contains(original), isFalse);
    await store.replaceLocalDay(day, plan.before);
    expect(store.items, containsAll([original,tomorrow]));
    store.dispose();
  });
}
