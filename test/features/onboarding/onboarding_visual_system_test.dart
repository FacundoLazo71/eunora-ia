import 'package:eunora/features/onboarding/onboarding_features_page.dart';
import 'package:eunora/features/onboarding/onboarding_transition.dart';
import 'package:eunora/features/onboarding/onboarding_welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la transición compartida conserva el ritmo del deslizamiento', () {
    final route = eunoraOnboardingRoute<void>(
      builder: (_) => const SizedBox.shrink(),
    );

    expect(route.transitionDuration, const Duration(milliseconds: 420));
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 320));
  });

  testWidgets('bienvenida y funciones no desbordan en 320 por 640', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final pages = <String, Widget>{
      'bienvenida': const EunoraOnboardingWelcomePage(),
      'funciones': const EunoraOnboardingFeaturesPage(),
    };

    for (final entry in pages.entries) {
      await tester.pumpWidget(MaterialApp(home: entry.value));
      await tester.pump();
      expect(
        tester.takeException(),
        isNull,
        reason: 'La pantalla "${entry.key}" se desbordó en 320 x 640.',
      );
    }
  });

  testWidgets('las tipografías visibles respetan el mínimo legible', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: EunoraOnboardingFeaturesPage()),
    );

    final explicitSizes = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.style?.fontSize)
        .whereType<double>();

    expect(explicitSizes, isNotEmpty);
    expect(explicitSizes.every((size) => size >= 12), isTrue);
  });
}
