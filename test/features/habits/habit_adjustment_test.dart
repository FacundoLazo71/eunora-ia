import 'package:eunora/core/demo/demo_personas.dart';
import 'package:eunora/features/habits/data/in_memory_habit_repository.dart';
import 'package:eunora/features/habits/domain/habit.dart';
import 'package:eunora/features/habits/domain/habit_adjustment.dart';
import 'package:eunora/features/habits/pages/mis_habitos_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final reference = DateTime(2026, 12, 2);
  final monday = HabitAdjustment.weekStart(reference);
  DateTime offset(int days) => DateTime(monday.year, monday.month, monday.day + days);

  Habit daily(Set<DateTime> dates) => Habit(id: 'daily', title: 'Caminar',
      category: 'Bienestar', frequency: HabitFrequency.daily,
      targetPerWeek: 7, completedDates: dates);

  test('dos semanas completas de bajo cumplimiento, sin contar esta semana', () {
    final habit = daily({offset(-21), offset(-14), offset(-12), offset(-10),
      offset(-7), offset(-5), offset(-3), offset(0), offset(1)});
    final result = HabitAdjustment.forExisting(habit, reference)!;
    expect(result.previousCounts, [3, 3]);
    expect(result.suggestedTarget, 3);
  });

  test('sin historial, semana parcial o cumplimiento adecuado no hay alerta', () {
    expect(HabitAdjustment.forExisting(daily({}), reference), isNull);
    expect(HabitAdjustment.forExisting(daily({offset(-3), offset(0)}), reference), isNull);
    expect(HabitAdjustment.forExisting(daily({for (var i = -14; i < 0; i++) offset(i)}), reference), isNull);
    expect(HabitAdjustment.forExisting(daily({offset(-150)}), reference), isNull);
  });

  test('el hábito nuevo recibe una propuesta inicial, no un historial inventado', () {
    expect(HabitAdjustment.forNew(title: '', target: 7), isNull);
    expect(HabitAdjustment.forNew(title: 'Caminar', target: 3), isNull);
    final result = HabitAdjustment.forNew(title: 'Caminar', target: 7)!;
    expect(result.suggestedTarget, 3);
    expect(result.previousCounts, isNull);
  });

  test('los dos perfiles tienen escenarios reproducibles cualquier día', () {
    for (final day in [reference, DateTime(2026, 12, 7)]) {
      final tania = DemoPersona.tania.createHabits(today: day)
          .singleWhere((h) => h.id == 't-habit-night');
      final sebastian = DemoPersona.sebastian.createHabits(today: day)
          .singleWhere((h) => h.id == 's-habit-walk');
      expect(HabitAdjustment.forExisting(tania, day)?.suggestedTarget, 3);
      expect(HabitAdjustment.forExisting(sebastian, day)?.suggestedTarget, 2);
    }
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openList(WidgetTester tester, InMemoryHabitRepository repository) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: EunoraMisHabitosPage(
      repository: repository, onTabSelected: (_) {},
    )));
    await tester.pumpAndSettle();
  }

  testWidgets('editar a simple vista, aplicar y guardar sin perder historial', (tester) async {
    final habit = DemoPersona.tania.createHabits().singleWhere((h) => h.id == 't-habit-night');
    final repository = InMemoryHabitRepository([habit]);
    await openList(tester, repository);
    await tap(tester, find.byKey(const ValueKey('habit_edit_t-habit-night')));
    expect(find.byKey(const ValueKey('habit_adjustment')), findsOneWidget);
    await tap(tester, find.text('Usar sugerencia'));
    expect(find.byKey(const ValueKey('habit_adjustment')), findsNothing);
    await tap(tester, find.byKey(const ValueKey('add_habit_save')));
    final saved = (await repository.loadHabits()).single;
    expect(saved.frequency, HabitFrequency.timesPerWeek);
    expect(saved.targetPerWeek, 3);
    expect(saved.completedDates, habit.completedDates);
    expect(saved.scheduledTime, habit.scheduledTime);
    expect(saved.relatedGoalId, habit.relatedGoalId);
    await tap(tester, find.byKey(const ValueKey('habit_edit_t-habit-night')));
    expect(find.byKey(const ValueKey('habit_adjustment')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mantener hábito oculta propuesta sin cambiar datos al reabrir', (tester) async {
    final habit = DemoPersona.tania.createHabits().singleWhere((h) => h.id == 't-habit-night');
    final repository = InMemoryHabitRepository([habit]);
    await openList(tester, repository);
    final edit = find.byKey(const ValueKey('habit_edit_t-habit-night'));
    await tap(tester, edit);
    await tap(tester, find.text('Mantener mi hábito'));
    expect(find.byKey(const ValueKey('habit_adjustment')), findsNothing);
    await tap(tester, find.byKey(const ValueKey('add_habit_back')));
    await tap(tester, edit);
    expect(find.byKey(const ValueKey('habit_adjustment')), findsNothing);
    expect((await repository.loadHabits()).single.targetPerWeek, 7);
  });

  testWidgets('crear hábito permite adoptar la frecuencia inicial', (tester) async {
    final repository = InMemoryHabitRepository();
    await openList(tester, repository);
    await tap(tester, find.text('Agregar hábito'));
    expect(find.byKey(const ValueKey('habit_adjustment')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('add_habit_title')), 'Caminar');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Usar sugerencia'));
    await tap(tester, find.byKey(const ValueKey('add_habit_save')));
    final saved = (await repository.loadHabits()).single;
    expect(saved.frequency, HabitFrequency.timesPerWeek);
    expect(saved.targetPerWeek, 3);
    expect(saved.completedDates, isEmpty);
  });
}
