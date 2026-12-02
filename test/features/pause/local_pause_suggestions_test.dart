import 'package:eunora/features/agenda/domain/agenda_item.dart';
import 'package:eunora/features/pause/data/local_pause_suggestions.dart';
import 'package:eunora/features/pause/models/pause_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 2, 15);
  AgendaItem appointment(int hour, int minute, {bool completed = false}) =>
      AgendaItem(id: 'meeting', title: 'Reunión', subtitle: 'Trabajo',
        kind: AgendaActivityKind.work, scheduledDate: now,
        time: TimeOfDay(hour: hour, minute: minute), durationMinutes: 30,
        completed: completed);

  test('normal energy and no relevant signal leave the original shortcut', () {
    expect(LocalPauseSuggestions.suggest(now: now, items: [], energy: 4), isNull);
  });
  test('low energy suggests breathing with the catalog duration', () {
    final result = LocalPauseSuggestions.suggest(now: now, items: [], energy: 2)!;
    expect(result.spec.kind, PauseKind.breathing);
    expect(result.spec.durationSeconds, 120);
    expect(result.reason, contains('energía'));
  });
  test('historical choices can prioritize a suitable exercise', () {
    final result = LocalPauseSuggestions.suggest(now: now, items: [],
      screenMinutes: 80, preferences: {PauseKind.stretch: 3})!;
    expect(result.spec.kind, PauseKind.stretch);
  });
  test('next appointment restricts even the preferred exercise', () {
    final result = LocalPauseSuggestions.suggest(now: now,
      items: [appointment(15, 2)], screenMinutes: 80,
      preferences: {PauseKind.walk: 5})!;
    expect(result.spec.kind, PauseKind.breathing);
    expect(result.spec.durationSeconds, 120);
  });
  test('do not suggest a break during an appointment', () {
    expect(LocalPauseSuggestions.suggest(now: now, items: [appointment(14, 45)],
      energy: 1), isNull);
  });
  test('completed appointments do not block a break', () {
    expect(LocalPauseSuggestions.suggest(now: now,
      items: [appointment(14, 45, completed: true)], lowSleep: true), isNotNull);
  });
  test('a gap less than the duration does not fit a breathing break', () {
    expect(LocalPauseSuggestions.suggest(now: now.add(const Duration(seconds: 20)),
      items: [appointment(15, 2)], energy: 1), isNull);
  });
}
