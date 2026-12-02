import 'package:eunora/core/demo/demo_personas.dart';
import 'package:eunora/features/agenda/agenda.dart';
import 'package:eunora/features/agenda/domain/agenda_overload.dart';
import 'package:eunora/features/agenda/domain/contextual_agenda_plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateUtils.dateOnly(DateTime.now());
  const normal = AgendaPlanContext(energy: 4, focusHour: 10);
  const low = AgendaPlanContext(energy: 2, focusHour: 10);
  AgendaItem task(String id, int h, int m, int duration, {bool flexible = true, bool completed = false}) => AgendaItem(
    id: id, title: id, subtitle: 'Trabajo', kind: AgendaActivityKind.work,
    time: TimeOfDay(hour: h, minute: m), durationMinutes: duration,
    goalId: flexible ? 'goal' : null, completed: completed, scheduledDate: day);
  AgendaOverload? assess(List<AgendaItem> items, [AgendaPlanContext info = normal]) =>
    AgendaOverload.assess(items: items, day: day, context: info);

  test('normal agenda has no suggestion; low energy changes the same agenda', () {
    expect(assess(DemoPersona.facundo.createAgenda(today: day)), isNull);
    final items = DemoPersona.tania.createAgenda(today: day);
    expect(assess(items), isNull);
    final detected = assess(items, low)!;
    expect(detected.kind, AgendaOverloadKind.longBlock);
    expect(detected.affected.single.id, 't-day-work');
    final plan = ContextualAgendaPlanner.propose(items: items, day: day, context: low);
    expect(plan.canApply, isTrue);
    expect(plan.pauseCount, 4);
    expect(assess(plan.after, low), isNull);
  });
  test('Sebastian conflict resolves without changing his meeting', () {
    final items = DemoPersona.sebastian.createAgenda(today: day);
    final detected = assess(items)!;
    expect(detected.kind, AgendaOverloadKind.overlap);
    expect(detected.affected.map((i) => i.id), containsAll(['s-day-dev','s-day-meet']));
    final plan = ContextualAgendaPlanner.propose(items: items, day: day, context: normal);
    expect(plan.canApply, isTrue);
    expect(plan.after.firstWhere((i) => i.id == 's-day-meet'), same(items.firstWhere((i) => i.id == 's-day-meet')));
    expect(assess(plan.after), isNull);
  });
  test('capacity includes completed time and necessary breaks; no task is deleted', () {
    final items = [task('completed', 8, 0, 360, flexible: false, completed: true),
      task('fixed', 14, 0, 180, flexible: false), task('flexible', 17, 0, 180)];
    final detected = assess(items)!;
    expect(detected.kind, AgendaOverloadKind.capacity);
    expect(detected.availableMinutes, 360);
    expect(detected.pendingMinutes, 360);
    expect(detected.extraBreakMinutes, 20);
    final plan = ContextualAgendaPlanner.propose(items: items, day: day, context: normal);
    expect(plan.canApply, isTrue);
    expect(plan.after.firstWhere((i) => i.id == 'flexible').time, isNull);
    expect(plan.after.firstWhere((i) => i.id == 'flexible').durationMinutes, 180);
    expect(assess(plan.after), isNull);
  });
  test('dismissal is scoped to the store, date and unchanged agenda', () {
    final items = DemoPersona.sebastian.createAgenda(today: day);
    final store = AgendaSessionStore(initialItems: items);
    final signature = assess(items)!.signature(items, day);
    store.dismissOverload(signature);
    expect(store.isOverloadDismissed(signature), isTrue);
    final changed = [...items, task('extra', 19, 0, 10)];
    expect(store.isOverloadDismissed(assess(changed)!.signature(changed, day)), isFalse);
    expect(AgendaOverload.assess(items: items, day: day.add(const Duration(days: 1)), context: normal), isNull);
    final anotherStore = AgendaSessionStore(initialItems: items);
    expect(anotherStore.isOverloadDismissed(signature), isFalse);
    anotherStore.dispose(); store.dispose();
  });
  testWidgets('dismiss hides the contextual suggestion until the agenda changes', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = AgendaSessionStore(initialItems: DemoPersona.sebastian.createAgenda(today: day));
    await tester.pumpWidget(MaterialApp(home: EunoraAgendaPage(store: store)));
    await tester.pumpAndSettle();
    final dismiss = find.byKey(const ValueKey('agenda_overload_dismiss'));
    await tester.ensureVisible(dismiss); await tester.tap(dismiss); await tester.pumpAndSettle();
    expect(find.text('Hagamos espacio en tu día'), findsNothing);
    expect(find.text('Reorganizar mi día'), findsOneWidget);
    await store.add(task('extra', 19, 0, 10)); await tester.pumpAndSettle();
    expect(find.text('Hagamos espacio en tu día'), findsOneWidget);
    await store.remove('s-day-dev'); await tester.pumpAndSettle();
    expect(find.text('Hagamos espacio en tu día'), findsNothing);
    await tester.pumpWidget(const SizedBox()); store.dispose();
  });
  testWidgets('same agenda card opens review and changes only after confirmation', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = AgendaSessionStore(initialItems: DemoPersona.sebastian.createAgenda(today: day));
    final original = List<AgendaItem>.of(store.items);
    await tester.pumpWidget(MaterialApp(home: EunoraAgendaPage(store: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agenda_replan_notice')), findsOneWidget);
    final review = find.text('Revisar propuesta');
    await tester.ensureVisible(review); await tester.tap(review); await tester.pumpAndSettle();
    expect(store.items, orderedEquals(original));
    expect(find.byType(EunoraAgendaReplanPage), findsOneWidget);
    final preview = find.text('Ver cambios');
    await tester.scrollUntilVisible(preview, 150, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(preview.hitTestable(), findsOneWidget);
    await tester.tap(preview); await tester.pumpAndSettle();
    expect(find.byType(EunoraAgendaPreviewPage), findsOneWidget);
    expect(store.items, orderedEquals(original));
    final apply = find.text('Aplicar cambios');
    await tester.ensureVisible(apply); await tester.pumpAndSettle();
    expect(apply.hitTestable(), findsOneWidget);
    await tester.tap(apply); await tester.pumpAndSettle();
    expect(find.text('Hagamos espacio en tu día'), findsNothing);
    expect(find.text('Reorganizar mi día'), findsOneWidget);
    expect(store.items.any((i) => i.id.startsWith('pause-replan-')), isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox()); store.dispose();
  });
}
