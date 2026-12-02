import 'package:eunora/app/app_dependencies.dart';
import 'package:eunora/app/eunora_shell.dart';
import 'package:eunora/core/demo/ai_mockup.dart';
import 'package:eunora/core/demo/demo_personas.dart';
import 'package:eunora/features/agenda/agenda.dart';
import 'package:eunora/features/agenda/domain/contextual_agenda_plan.dart';
import 'package:eunora/features/auth/auth.dart';
import 'package:eunora/features/home/home.dart';
import 'package:eunora/features/wellbeing/wellbeing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final accounts = LocalAccountStore.shared;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await accounts.ready;
  });
  Future<void> signInTania() async {
    await accounts.signIn('tania.dp.soto@gmail.com', 'Eunora2026!');
    final key = AiMockup.restRecommendationKey();
    if (key != null) {
      AiMockup.restoreRestRecommendation(key);
      AiMockup.restoreEnergyRecommendation(key);
    }
    AiMockup.setPermissions({'Sueño'});
  }
  tearDown(() async {
    final key = AiMockup.restRecommendationKey();
    if (key != null) {
      AiMockup.restoreRestRecommendation(key);
      AiMockup.restoreEnergyRecommendation(key);
    }
    AiMockup.setPermissions(<String>{});
    await accounts.signOut();
  });

  test('personal baseline, consent and per-account daily dismissal', () async {
    await signInTania();
    expect(AiMockup.sleepAverageMinutes, 450);
    expect(AiMockup.visibleRestRecommendation, isTrue);
    expect(AiMockup.sleepReason, contains('5 h 35 min'));
    expect(AiMockup.sleepReason, contains('7 h 30 min'));
    final key = AiMockup.restRecommendationKey()!;
    AiMockup.dismissRestRecommendation();
    expect(AiMockup.visibleRestRecommendation, isFalse);
    await accounts.signIn('facundolazo71@gmail.com', 'Eunora2026!');
    AiMockup.setPermissions({'Sueño'});
    expect(AiMockup.sleepBelowUsual, isFalse);
    expect(AiMockup.restRecommendationKey(), isNot(key));
    AiMockup.setPermissions(<String>{});
    await accounts.signIn('tania.dp.soto@gmail.com', 'Eunora2026!');
    expect(AiMockup.visibleRestRecommendation, isFalse);
    AiMockup.restoreRestRecommendation(key);
    expect(AiMockup.visibleRestRecommendation, isTrue);
    AiMockup.setPermissions({'Actividad física'});
    expect(AiMockup.sleepAverageMinutes, isNull);
    expect(AiMockup.visibleRestRecommendation, isFalse);
  });

  test('sleep alone adapts the work blocks, even with normal energy', () {
    const rest = AgendaPlanContext(energy: 4, sleepMinutes: 380, sleepAverageMinutes: 450);
    expect(rest.needsRest, isTrue);
    expect(rest.blockMinutes, 25);
    expect(rest.breakMinutes, 10);
    const normal = AgendaPlanContext(energy: 4, sleepMinutes: 350, sleepAverageMinutes: 390);
    expect(normal.needsRest, isFalse);
    expect(normal.breakMinutes, 5);
    expect(const AgendaPlanContext(energy: 4, sleepMinutes: 335).needsRest, isFalse);
  });

  Future<AppDependencies> openWellbeing(WidgetTester tester) async {
    await tester.runAsync(signInTania);
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dependencies = AppDependencies(
      homeRepository: DemoHomeRepository(persona: DemoPersona.tania),
      agendaStore: AgendaSessionStore(initialItems: DemoPersona.tania.createAgenda()),
      moodEnergyStore: MoodEnergyStore(),
      wellbeingRepository: DemoWellbeingRepository(persona: DemoPersona.tania),
    );
    await tester.pumpWidget(MaterialApp(home: EunoraShell(dependencies: dependencies)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home_metric_conscious_use')));
    await tester.pumpAndSettle();
    expect(find.byType(EunoraAnalyticsWellbeingPage), findsOneWidget);
    expect(find.text('Gestionar registros'), findsNothing);
    expect(find.text('Gestionar'), findsNothing);
    expect(find.text('Fuente: Health Connect'), findsNothing);
    expect(find.text('Tus datos de hoy'), findsNothing);
    expect(find.textContaining('Última actualización'), findsNothing);
    expect(tester.getTopLeft(find.byKey(const ValueKey('wellbeing_health_metrics'))).dy,
      greaterThan(tester.getBottomLeft(find.byKey(const ValueKey('wellbeing_chart'))).dy));
    final card = find.byKey(const ValueKey('wellbeing_rest_suggestion'));
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('5 h 35 min')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('7 h 30 min')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('Promedio de 7 noches')), findsOneWidget);
    expect(tester.getTopLeft(card).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('wellbeing_health_metrics'))).dy));
    return dependencies;
  }

  testWidgets('maintaining the plan hides the card after navigating away and back', (tester) async {
    await openWellbeing(tester);
    final keep = find.text('Mantener mi planificación');
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wellbeing_rest_suggestion')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('wellbeing_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home_metric_conscious_use')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wellbeing_rest_suggestion')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('energy recommendation opens agenda without requiring sleep consent', (tester) async {
    final dependencies = await openWellbeing(tester);
    AiMockup.setPermissions(<String>{});
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('wellbeing_energy_suggestion'));
    expect(card, findsOneWidget);
    final review = find.descendant(of: card, matching: find.text('Revisar planificación'));
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.byType(EunoraAgendaPage), findsOneWidget);
    expect(tester.widget<EunoraAgendaPage>(find.byType(EunoraAgendaPage)).store,
      same(dependencies.agendaStore));
    expect(find.byType(EunoraAgendaReplanPage), findsNothing);
    expect(AiMockup.visibleEnergyRecommendation, isTrue);
    final replan = find.byKey(const ValueKey('agenda_replan'));
    await tester.ensureVisible(replan);
    await tester.tap(replan);
    await tester.pumpAndSettle();
    // The normal dock opens the choice sheet; overload opens the planner directly.
    final adjust = find.text('Ajustar mi planificación');
    if (adjust.evaluate().isNotEmpty) {
      await tester.tap(adjust);
      await tester.pumpAndSettle();
    }
    expect(find.byType(EunoraAgendaReplanPage), findsOneWidget);
    final changes = find.text('Ver cambios');
    await tester.scrollUntilVisible(changes, 150, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(changes);
    await tester.pumpAndSettle();
    expect(AiMockup.visibleEnergyRecommendation, isTrue);
    final apply = find.text('Aplicar cambios');
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();
    expect(AiMockup.visibleEnergyRecommendation, isFalse);
    await tester.tap(find.byKey(const ValueKey('agenda_back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wellbeing_energy_suggestion')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('review opens existing planner and only approval applies it', (tester) async {
    final dependencies = await openWellbeing(tester);
    final before = List<AgendaItem>.of(dependencies.agendaStore.items);
    final review = find.text('Revisar agenda');
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.byType(EunoraAgendaReplanPage), findsOneWidget);
    expect(dependencies.agendaStore.items, orderedEquals(before));
    expect(AiMockup.visibleRestRecommendation, isTrue);
    // The normal dock opens the choice sheet; overload opens the planner directly.
    final adjust = find.text('Ajustar mi planificación');
    if (adjust.evaluate().isNotEmpty) {
      await tester.tap(adjust);
      await tester.pumpAndSettle();
    }
    expect(find.byType(EunoraAgendaReplanPage), findsOneWidget);
    final changes = find.text('Ver cambios');
    await tester.scrollUntilVisible(changes, 150, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(changes);
    await tester.pumpAndSettle();
    expect(find.byType(EunoraAgendaPreviewPage), findsOneWidget);
    expect(dependencies.agendaStore.items, orderedEquals(before));
    final apply = find.text('Aplicar cambios');
    await tester.ensureVisible(apply);
    await tester.pumpAndSettle();
    await tester.tap(apply);
    await tester.pumpAndSettle();
    expect(find.byType(EunoraAgendaPage), findsOneWidget);
    final pauses = dependencies.agendaStore.items.where((item) => item.id.startsWith('pause-replan-'));
    expect(pauses, isNotEmpty);
    expect(pauses.every((item) => item.durationMinutes == 10), isTrue);
    expect(AiMockup.visibleRestRecommendation, isFalse);
    await tester.tap(find.byKey(const ValueKey('agenda_back')));
    await tester.pumpAndSettle();
    expect(find.byType(EunoraAnalyticsWellbeingPage), findsOneWidget);
    expect(find.byKey(const ValueKey('wellbeing_rest_suggestion')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
