import 'package:eunora/core/demo/demo_personas.dart';
import 'package:eunora/features/focus/focus.dart';
import 'package:eunora/features/wellbeing/data/mood_energy_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Low energy recommends a short block and extra rest', () async {
    final data = await DemoFocusPreparationRepository(persona: DemoPersona.tania).load();
    expect(data.suggestedFocusMinutes, 25);
    expect(data.suggestedBreakMinutes, 10);
    expect(data.suggestionExplanation, contains('poca energía'));
  });

  test('Latest energy entry overrides the seeded profile', () async {
    final store = MoodEnergyStore();
    final repo = DemoFocusPreparationRepository(
      persona: DemoPersona.facundo, moodEnergyStore: store);
    expect((await repo.load()).suggestedFocusMinutes, 30);
    await store.save(mood: 3, energy: 2);
    final result = await repo.load();
    expect(result.suggestedFocusMinutes, 25);
    expect(result.suggestedBreakMinutes, 10);
    store.dispose();
  });

  test('Historical interruptions trigger a preventive recommendation', () async {
    final result = await DemoFocusPreparationRepository(persona: DemoPersona.sebastian).load();
    expect(result.suggestionSource, 'demo_history');
    expect(result.suggestionExplanation, contains('interrupciones'));
    expect(result.suggestedFocusMinutes, 25);
    expect((await DemoFocusPreparationRepository(persona: DemoPersona.facundo).load()).suggestionSource, isNull);
    expect((await DemoFocusPreparationRepository().load()).suggestionSource, isNull);
  });

  testWidgets('One suggestion selects both minutes without replacing presets', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: EunoraPrepareFocusPage(
      repository: DemoFocusPreparationRepository(persona: DemoPersona.tania),
      selectedActivity: null, eligibleActivities: const [],
    )));
    await tester.pumpAndSettle();
    expect(find.text('Eunora te sugiere:'), findsOneWidget);
    expect(find.text('Anticipa distracciones'), findsNothing);
    expect(find.text('25 min de enfoque + 10 min de descanso'), findsOneWidget);
    final keep = find.byKey(const ValueKey('focus_keep_duration'));
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pumpAndSettle();
    expect(find.text('Duración mantenida'), findsOneWidget);
    expect(find.text('Personalizado'), findsNothing);
    // Open a new preparation to test the independent acceptance path.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(MaterialApp(home: EunoraPrepareFocusPage(
      repository: DemoFocusPreparationRepository(persona: DemoPersona.tania),
      selectedActivity: null, eligibleActivities: const [],
    )));
    await tester.pumpAndSettle();
    final action = find.byKey(const ValueKey('focus_use_suggestion'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('focus_suggestion_selected')), findsOneWidget);
    expect(find.text('Personalizado'), findsOneWidget);
    expect(find.text('25 min + 10 min de descanso'), findsOneWidget);
    expect(find.text('25 min + 5 min de descanso'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
