import 'package:eunora/features/wellbeing/data/mood_energy_store.dart';
import 'package:eunora/features/wellbeing/pages/wellbeing_history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'history supports compact width and deletion of an older record',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = MoodEnergyStore();
      await store.save(
        mood: 4,
        energy: 2,
        note: 'nota privada',
        recordedAt: DateTime.now().subtract(const Duration(days: 10)),
      );
      await tester.pumpWidget(
        MaterialApp(home: WellbeingHistoryPage(store: store)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('nota privada'), findsOneWidget);
      expect(find.text('Consultar servidor'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byTooltip('Eliminar registro'));
      await tester.tap(find.byTooltip('Eliminar registro'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      expect(store.entries, isEmpty);
      expect(find.text('Aún no hay registros.'), findsOneWidget);
    },
  );

  testWidgets('export omits notes until explicitly selected', (tester) async {
    final store = MoodEnergyStore();
    await store.save(mood: 4, energy: 3, note: 'nota privada');
    await tester.pumpWidget(
      MaterialApp(home: WellbeingHistoryPage(store: store)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exportar dispositivo'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      isNot(contains('nota privada')),
    );
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exportar dispositivo'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      contains('nota privada'),
    );
  });
}
