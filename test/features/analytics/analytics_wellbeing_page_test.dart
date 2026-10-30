import 'package:eunora/features/analytics/analytics_wellbeing_page.dart';
import 'package:eunora/features/analytics/data/demo_wellbeing_repository.dart';
import 'package:eunora/features/analytics/domain/wellbeing_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void viewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  test('Analítica calcula las tendencias desde los eventos', () async {
    final events = await DemoWellbeingRepository().loadRecords();
    expect(events, hasLength(14));
    expect(events.any((e) => e.mood != null), true);
    final patterns = WellbeingAnalysis(events).patterns(events);
    expect(patterns.map((p) => p.id), contains('best-focus-hours'));
    expect(WellbeingAnalysis([]).patterns([]), isEmpty);
    expect(WellbeingAnalysis.mean([null, null]), isNull);
  });

  for (final size in [const Size(320, 640), const Size(360, 800), const Size(412, 915)]) {
    testWidgets('03.3 sin desbordes $size, pestañas fijas y gráfico dinámico', (tester) async {
      viewport(tester, size);
      await tester.pumpWidget(MaterialApp(home: EunoraAnalyticsWellbeingPage(
        repository: DemoWellbeingRepository(), onTabSelected: (_) {})));
      await tester.pumpAndSettle();
      expect(find.text('Bienestar y patrones'), findsOneWidget);
      expect(find.byKey(const ValueKey('wellbeing_chart')), findsOneWidget);
      final tab = find.byKey(const ValueKey('wellbeing_tab_bienestar'));
      final before = tester.getTopLeft(tab).dy;
      await tester.drag(find.byKey(const ValueKey('wellbeing_scroll')), const Offset(0,-350));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(tab).dy, before);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('03.3 empty sin indicadores artificiales', (tester) async {
    viewport(tester, const Size(360,800));
    await tester.pumpWidget(MaterialApp(home: EunoraAnalyticsWellbeingPage(
      repository: EmptyWellbeingRepository(), onTabSelected: (_) {})));
    await tester.pumpAndSettle();
    expect(find.text('Sin registros para este período.'), findsOneWidget);
    expect(find.textContaining('registros suficientes'), findsOneWidget);
    expect(find.byKey(const ValueKey('wellbeing_pattern_best-focus-hours')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('03.3 cambia entre ánimo y energía y filtra períodos', (tester) async {
    viewport(tester, const Size(360,800));
    await tester.pumpWidget(MaterialApp(home: EunoraAnalyticsWellbeingPage(
      repository: DemoWellbeingRepository(), onTabSelected: (_) {})));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('wellbeing_metric_energy')));
    await tester.pumpAndSettle();
    expect(find.text('Energía en el período'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wellbeing_period_0')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
