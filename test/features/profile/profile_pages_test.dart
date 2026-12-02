import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eunora/features/profile/profile.dart';
import 'package:eunora/features/auth/auth.dart';

void main() {
  testWidgets('Perfil abre las pantallas de datos, cuenta y preferencias', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final userStore = EunoraUserStore(persist: false);
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraProfilePage(onTabSelected: (_) {}, userStore: userStore),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Perfil'), findsNWidgets(2));
    expect(find.text('Privacidad y control'), findsOneWidget);
    expect(find.text('Preferencias'), findsOneWidget);

    // Routes retain their scroll position when returning from a child page.
    // Make each target visible before tapping instead of tapping off-screen.
    Future<void> tapVisible(Finder target) async {
      expect(target, findsOneWidget);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      expect(target.hitTestable(), findsOneWidget);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tapVisible(find.text('Lo que Eunora conoce'));
    expect(find.text('Datos de Eunora'), findsOneWidget);
    expect(find.text('Información que puedes registrar'), findsOneWidget);
    await tapVisible(find.byKey(const Key('profile-back')));

    await tapVisible(find.text('Cuenta y acceso'));
    expect(find.text('Estás usando Eunora sin cuenta'), findsOneWidget);
    expect(find.text('Crear cuenta'), findsOneWidget);

    await tapVisible(find.text('Crear cuenta'));
    expect(find.text('¿Ya tienes una cuenta?'), findsOneWidget);
    await tapVisible(find.byKey(const Key('account-back')));

    await tapVisible(find.byKey(const ValueKey('profile-back')));
    await tapVisible(find.text('Notificaciones'));
    expect(find.text('Qué quieres recibir'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(5));
  });

  testWidgets('Privacidad permite activar y desactivar uso de apps', (
    tester,
  ) async {
    var latestUsagePermission = true;

    await tester.pumpWidget(
      MaterialApp(
        home: EunoraPrivacyPage(
          usagePermission: true,
          onUsagePermissionChanged: (value) => latestUsagePermission = value,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Privacidad y permisos'), findsOneWidget);
    expect(find.text('Permisos del dispositivo'), findsOneWidget);
    expect(find.text('Uso de apps'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(3));

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(latestUsagePermission, isFalse);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
  });

  testWidgets('Perfil se adapta a una pantalla compacta sin overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final userStore = EunoraUserStore(persist: false);
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraProfilePage(onTabSelected: (_) {}, userStore: userStore),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
  testWidgets('Intervenciones abre directamente el historial de Analítica', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraInterventionsPage(onOpenHistory: () async => opened = true),
      ),
    );

    await tester.ensureVisible(find.text('Ver mis intervenciones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver mis intervenciones'));
    await tester.pump();

    expect(opened, isTrue);
  });

  testWidgets('Recordatorios permite elegir la anticipación', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: EunoraFocusRemindersPage()),
    );

    await tester.tap(find.text('Antes de una actividad'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuándo quieres que te recordemos?'), findsOneWidget);

    await tester.ensureVisible(find.text('30 minutos antes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 minutos antes'));
    await tester.pumpAndSettle();

    expect(find.text('30 minutos antes'), findsOneWidget);
  });

  testWidgets('El nombre editado se comparte con Cuenta y acceso', (
    tester,
  ) async {
    final userStore = EunoraUserStore(persist: false);
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraProfilePage(onTabSelected: (_) {}, userStore: userStore),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Editar').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tania');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(userStore.displayName, 'Tania');
    expect(find.text('Tania'), findsOneWidget);

    await tester.tap(find.text('Cuenta y acceso'));
    await tester.pumpAndSettle();
    expect(find.text('Tania'), findsOneWidget);
  });
}
