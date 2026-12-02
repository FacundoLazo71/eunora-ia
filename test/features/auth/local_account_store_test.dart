import 'package:eunora/features/auth/data/local_account_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cuenta preparada permite entrar con nombre correcto', () async {
    final store = LocalAccountStore();
    final account = await store.signIn(' CAMILA.TORRES@EUNORA.CL ', 'Eunora2026!');
    expect(account.displayName, 'Camila Torres');
    expect(account.email, 'camila.torres@eunora.cl');
    expect(account.isPrepared, isTrue);
    expect((await store.restore())?.email, account.email);
  });

  test('correo inexistente y contraseña incorrecta se rechazan', () async {
    final store = LocalAccountStore();
    await expectLater(
      store.signIn('desconocido@eunora.cl', 'Eunora2026!'),
      throwsA(isA<LocalAccountException>()),
    );
    await expectLater(
      store.signIn('camila.torres@eunora.cl', 'malaclave'),
      throwsA(isA<LocalAccountException>()),
    );
    expect(store.activeAccount, isNull);
  });

  test('registrar, evitar duplicados, cerrar sesión y recuperar', () async {
    final store = LocalAccountStore();
    final account = await store.register('Valentina Soto', 'VALENTINA@EXAMPLE.CL', 'claveFuerte1');
    expect(account.displayName, 'Valentina Soto');
    expect(account.email, 'valentina@example.cl');
    expect(account.isPrepared, isFalse);
    await expectLater(
      store.register('Otra', 'valentina@example.cl', 'claveFuerte2'),
      throwsA(isA<LocalAccountException>()),
    );
    await store.signOut();
    expect(await store.restore(), isNull);
    final restoredFromDisk = LocalAccountStore();
    expect((await restoredFromDisk.restore()), isNull);
    expect(
      (await restoredFromDisk.signIn('valentina@example.cl', 'claveFuerte1'))
          .displayName,
      'Valentina Soto',
    );
  });

  test('editar nombre se mantiene al volver a iniciar sesión', () async {
    final store = LocalAccountStore();
    await store.signIn('camila.torres@eunora.cl', 'Eunora2026!');
    await store.updateDisplayName('Cami Torres');
    await store.signOut();
    final otherProcess = LocalAccountStore();
    final account = await otherProcess.signIn(
      'camila.torres@eunora.cl',
      'Eunora2026!',
    );
    expect(account.displayName, 'Cami Torres');
  });
}
