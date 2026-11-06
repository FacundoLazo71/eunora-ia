import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eunora/app/app_dependencies.dart';
import 'package:eunora/features/home/data/demo_home_repository.dart';
import 'package:eunora/app/eunora_app.dart';

void main() {
  void setDesignViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Inicio -> Enfoque -> Inicio con navegación inferior', (
    tester,
  ) async {
    setDesignViewport(tester);
    await tester.pumpWidget(
      EunoraApp(
        dependencies: AppDependencies(homeRepository: DemoHomeRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mi agenda de hoy'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav_tab_1')));
    await tester.pumpAndSettle();
    expect(find.text('¿En qué quieres enfocarte?'), findsOneWidget);
    expect(find.text('Trabajo proyecto'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav_tab_0')));
    await tester.pumpAndSettle();
    expect(find.text('Mi agenda de hoy'), findsOneWidget);
  });

  testWidgets('Flecha superior vuelve de Enfoque a Inicio', (tester) async {
    setDesignViewport(tester);
    await tester.pumpWidget(
      EunoraApp(
        dependencies: AppDependencies(homeRepository: DemoHomeRepository()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav_tab_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Volver a Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Mi agenda de hoy'), findsOneWidget);
  });
}
