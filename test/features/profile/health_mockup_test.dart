import 'package:eunora/core/demo/ai_mockup.dart';
import 'package:eunora/features/auth/auth.dart';
import 'package:eunora/features/home/home.dart';
import 'package:eunora/features/profile/profile.dart';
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
  tearDown(() async {
    AiMockup.setPermissions(<String>{});
    await accounts.signOut();
  });

  test('permisos y actualización separados por cuenta', () async {
    await accounts.signIn('tania.dp.soto@gmail.com', 'Eunora2026!');
    AiMockup.setPermissions({'Sueño', 'no permitido'});
    expect(AiMockup.permissions, {'Sueño'});
    expect(AiMockup.sleepLabel, '5 h 35 min');
    expect(AiMockup.healthUpdatedAt, isNotNull);
    await accounts.signIn('facundolazo71@gmail.com', 'Eunora2026!');
    expect(AiMockup.connected, isFalse);
    expect(AiMockup.healthUpdatedAt, isNull);
    await accounts.signIn('tania.dp.soto@gmail.com', 'Eunora2026!');
    expect(AiMockup.connected, isTrue);
    AiMockup.refreshHealth();
    expect(AiMockup.healthUpdatedAt, isNotNull);
    AiMockup.setPermissions(<String>{});
    expect(AiMockup.healthUpdatedAt, isNull);
  });

  testWidgets('Inicio abre la página y permite conectar y desconectar', (tester) async {
    await tester.runAsync(() async {
      await accounts.signIn('tania.dp.soto@gmail.com', 'Eunora2026!');
    });
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: EunoraHomePage(repository: DemoHomeRepository())));
    await tester.pumpAndSettle();
    final shortcut = find.byKey(const ValueKey('home_health_shortcut'));
    await tester.ensureVisible(shortcut);
    await tester.tap(shortcut);
    await tester.pumpAndSettle();
    expect(find.byType(EunoraHealthPage), findsOneWidget);
    expect(find.text('Sin conexión'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('health_permission_Sueño')));
    await tester.pumpAndSettle();
    final save = find.byKey(const ValueKey('health_save_permissions'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(AiMockup.permissions, {'Sueño'});
    expect(find.text('5 h 35 min'), findsOneWidget);
    expect(find.text('4.200 pasos'), findsNothing);
    final disconnect = find.byKey(const ValueKey('health_disconnect'));
    await tester.ensureVisible(disconnect);
    await tester.tap(disconnect);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desconectar').last);
    await tester.pumpAndSettle();
    expect(AiMockup.connected, isFalse);
    expect(find.text('5 h 35 min'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Privacidad refleja los permisos guardados y permite retirar sueño', (tester) async {
    await tester.runAsync(() async {
      await accounts.signIn('tania.dp.soto@gmail.com', 'Eunora2026!');
      AiMockup.setPermissions({'Sueño', 'Actividad física'});
    });
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: EunoraPrivacyPage(
      usagePermission: true,
      onUsagePermissionChanged: (_) {},
      onTabSelected: (_) {},
    )));
    await tester.pumpAndSettle();
    String status(String type) => tester.widget<Text>(
      find.byKey(ValueKey('privacy_health_status_$type')),
    ).data!;
    expect(status('Sueño'), 'Autorizado');
    expect(status('Frecuencia cardíaca'), 'No autorizado');
    final manage = find.byKey(const ValueKey('privacy_manage_health'));
    await tester.ensureVisible(manage);
    await tester.tap(manage);
    await tester.pumpAndSettle();
    expect(find.byType(EunoraHealthPage), findsOneWidget);
    final sleep = find.byKey(const ValueKey('health_permission_Sueño'));
    await tester.ensureVisible(sleep);
    await tester.tap(sleep);
    await tester.pumpAndSettle();
    // A draft does not revoke the actual consent until it is saved.
    expect(AiMockup.permissions, contains('Sueño'));
    final save = find.byKey(const ValueKey('health_save_permissions'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(AiMockup.permissions, {'Actividad física'});
    expect(AiMockup.sleepAverageMinutes, isNull);
    expect(AiMockup.sleepBelowUsual, isFalse);
    expect(find.text('5 h 35 min'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('profile-back')));
    await tester.tap(find.byKey(const Key('profile-back')));
    await tester.pumpAndSettle();
    expect(status('Sueño'), 'No autorizado');
    expect(status('Actividad física'), 'Autorizado');
    expect(tester.takeException(), isNull);
  });

}
