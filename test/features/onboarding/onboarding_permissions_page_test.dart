import 'package:eunora/features/onboarding/onboarding_permissions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('permite conceder una autorización desde la simulación', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    EunoraPermissionType? changedPermission;
    EunoraPermissionStatus? changedStatus;

    await tester.pumpWidget(
      MaterialApp(
        home: EunoraOnboardingPermissionsPage(
          onPermissionStatusChanged: (permission, status) {
            changedPermission = permission;
            changedStatus = status;
          },
        ),
      ),
    );

    expect(find.text('Pendiente'), findsOneWidget);

    await tester.tap(find.byKey(const Key('permission-card-notifications')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        '¿Quieres recibir recordatorios y sugerencias suaves de Eunora?',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('permission-allow-button')));
    await tester.pumpAndSettle();

    expect(find.text('Pendiente'), findsNothing);
    expect(find.text('Concedido'), findsNWidgets(2));
    expect(changedPermission, EunoraPermissionType.notifications);
    expect(changedStatus, EunoraPermissionStatus.granted);
  });

  testWidgets('admite reemplazar la simulación por un solicitador real', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: EunoraOnboardingPermissionsPage(
          onPermissionRequested: (permission, currentStatus) async {
            expect(permission, EunoraPermissionType.appUsage);
            expect(currentStatus, EunoraPermissionStatus.granted);
            return EunoraPermissionStatus.notConnected;
          },
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('permission-card-appUsage')));
    await tester.pump();

    expect(find.byKey(const Key('permission-allow-button')), findsNothing);
    expect(find.text('No conectado'), findsNWidgets(2));
  });
}
