#!/usr/bin/env python3
"""Ajusta únicamente las pantallas existentes de Analítica (rama dev/facundo).

El ZIP contiene los Dart completos de Inicio, main y el store. Los archivos
extensos de Analítica se actualizan con sustituciones verificadas para no
sobrescribir accidentalmente cambios que el usuario haya agregado después.

Ejecutar DESDE la raíz de eunora: python scripts/aplicar_ajustes_analitica.py
"""
from pathlib import Path
import sys

root = Path.cwd()
files = {
    "analytics": root / "lib/features/analytics/analytics_page.dart",
    "wellbeing": root / "lib/features/analytics/analytics_wellbeing_page.dart",
    "wellbeing_tests": root / "test/features/analytics/analytics_wellbeing_page_test.dart",
}
for label, path in files.items():
    if not path.exists():
        sys.exit(f"Falta {path}; ejecuta desde la raíz del repositorio Eunora.")

originals = {key: path.read_text(encoding="utf-8") for key, path in files.items()}
changed = dict(originals)


def change(key: str, old: str, new: str, label: str) -> None:
    content = changed[key]
    if new in content:
        print(f"  Ya aplicado: {label}")
        return
    if content.count(old) != 1:
        sys.exit(f"No se modificó nada: marcador {label!r} no coincide una vez "
                 "con el archivo actual. No sobrescribas archivos actualizados; "
                 "comparte la diferencia para adaptar el parche.")
    changed[key] = content.replace(old, new, 1)
    print(f"  Preparado: {label}")


# Inyectar en 03.1 el MISMO repositorio y store usado por los accesos de Inicio.
change("analytics",
       "import 'domain/wellbeing_data.dart';",
       "import 'domain/wellbeing_data.dart';\nimport '../home/data/mood_energy_store.dart';",
       "analytics import store")
change("analytics",
       "    this.messagesInterventionsRepository,\n  });",
       "    this.messagesInterventionsRepository,\n    this.wellbeingRepository,\n    this.moodEnergyStore,\n  });",
       "analytics constructor shared data")
change("analytics",
       "  final MessagesInterventionsRepository? messagesInterventionsRepository;",
       "  final MessagesInterventionsRepository? messagesInterventionsRepository;\n"
       "  final WellbeingRepository? wellbeingRepository;\n"
       "  final MoodEnergyStore? moodEnergyStore;",
       "analytics shared fields")
change("analytics",
       "  WellbeingRepository get _wellbeingRepository => (_summary?.isDemo ?? false)\n"
       "      ? DemoWellbeingRepository()\n"
       "      : EmptyWellbeingRepository();",
       "  WellbeingRepository get _wellbeingRepository =>\n"
       "      widget.wellbeingRepository ??\n"
       "      ((_summary?.isDemo ?? false)\n"
       "          ? DemoWellbeingRepository()\n"
       "          : EmptyWellbeingRepository());",
       "analytics use shared repository")
change("analytics",
       "        builder: (_) => EunoraAnalyticsWellbeingPage(\n"
       "          repository: _wellbeingRepository,",
       "        builder: (_) => EunoraAnalyticsWellbeingPage(\n"
       "          repository: _wellbeingRepository,\n"
       "          moodEnergyStore: widget.moodEnergyStore,",
       "analytics forward store to wellbeing")

# 03.3: el día muestra entradas individuales; semana/mes mantiene gráfico.
change("wellbeing",
       "import 'domain/wellbeing_data.dart';",
       "import 'domain/wellbeing_data.dart';\n"
       "import '../home/data/mood_energy_store.dart';",
       "wellbeing import user records")
change("wellbeing",
       "    this.onSelectSection,\n  });",
       "    this.onSelectSection,\n    this.moodEnergyStore,\n  });",
       "wellbeing constructor")
change("wellbeing",
       "  final ValueChanged<String>? onSelectSection;",
       "  final ValueChanged<String>? onSelectSection;\n"
       "  final MoodEnergyStore? moodEnergyStore;",
       "wellbeing store field")
change("wellbeing",
       "  int _request = 0;", "  int _request = 0;", "existing request guard") if "  int _request = 0;" in changed["wellbeing"] else None
change("wellbeing",
       "  bool _failed = false;\n  WellbeingPeriod _period = WellbeingPeriod.week;",
       "  bool _failed = false;\n  int _request = 0;\n"
       "  WellbeingPeriod _period = WellbeingPeriod.week;",
       "wellbeing load generation")
change("wellbeing",
       "  void initState() {\n    super.initState();\n    _load();\n  }",
       "  void initState() {\n    super.initState();\n"
       "    widget.moodEnergyStore?.addListener(_onMoodEnergyChanged);\n"
       "    _load();\n  }\n\n"
       "  @override\n  void dispose() {\n"
       "    widget.moodEnergyStore?.removeListener(_onMoodEnergyChanged);\n"
       "    super.dispose();\n  }\n\n"
       "  void _onMoodEnergyChanged() {\n"
       "    if (mounted) _load();\n  }",
       "wellbeing subscribe store")
change("wellbeing",
       "  Future<void> _load() async {\n    setState(() {",
       "  Future<void> _load() async {\n    final request = ++_request;\n"
       "    setState(() {",
       "wellbeing track load request")
change("wellbeing",
       "      if (!mounted) return;\n      setState(() {\n        _all = records;",
       "      if (!mounted || request != _request) return;\n      setState(() {\n        _all = records;",
       "wellbeing stale read guard")
change("wellbeing",
       "      if (!mounted) return;\n      setState(() {\n        _failed = true;",
       "      if (!mounted || request != _request) return;\n      setState(() {\n        _failed = true;",
       "wellbeing stale failure guard")
change("wellbeing",
       "    if (oldWidget.repository != widget.repository) {\n      _load();\n    }",
       "    if (oldWidget.moodEnergyStore != widget.moodEnergyStore) {\n"
       "      oldWidget.moodEnergyStore?.removeListener(_onMoodEnergyChanged);\n"
       "      widget.moodEnergyStore?.addListener(_onMoodEnergyChanged);\n"
       "    }\n"
       "    if (oldWidget.repository != widget.repository ||\n"
       "        oldWidget.moodEnergyStore != widget.moodEnergyStore) {\n"
       "      _load();\n    }",
       "wellbeing update listener")
change("wellbeing",
       "          _chart(records),\n"
       "          const SizedBox(height: 6),\n"
       "          _metricSwitch(),",
       "          if (_period == WellbeingPeriod.today)\n"
       "            _todayEntries()\n"
       "          else ...[\n"
       "            _chart(records),\n"
       "            const SizedBox(height: 6),\n"
       "            _metricSwitch(),\n"
       "          ],",
       "wellbeing today list not graph")

# A list exclusively of user-generated entries when a store is provided,
# so demo hourly synthetic points never masquerade as actual check-ins.
# Other existing external providers continue to supply their dated observations.
insert_before = "  Widget _periodTabs() {"
today_widgets = '''  Widget _todayEntries() {
    final now = DateTime.now();
    final store = widget.moodEnergyStore;
    final entries = store == null
        ? _all
            .where((r) => r.recordedAt != null &&
                _sameDay(r.recordedAt!.toLocal(), now))
            .map((r) => MoodEnergyEntry(
                  recordedAt: r.recordedAt!.toLocal(),
                  mood: r.mood ?? 0,
                  energy: r.energy ?? 0,
                ))
            .toList()
        : store.entries
            .where((e) => _sameDay(e.recordedAt.toLocal(), now))
            .toList();
    entries.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    return Container(
      key: const ValueKey('wellbeing_today_entries'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Registros de hoy',
              style: _style(14, weight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text('Cada registro conserva la hora, el ánimo y la energía.',
              style: _style(10, color: _muted)),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('Aún no hay registros de ánimo y energía hoy.',
                  textAlign: TextAlign.center,
                  style: _style(11, color: _muted)),
            )
          else
            for (var i = 0; i < entries.length; i++) ...[
              _todayEntry(entries[i], i),
              if (i + 1 < entries.length) const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }

  Widget _todayEntry(MoodEnergyEntry entry, int index) {
    final at = entry.recordedAt.toLocal();
    final time = '${at.hour.toString().padLeft(2, '0')}:'
        '${at.minute.toString().padLeft(2, '0')}';

    return Container(
      key: ValueKey('wellbeing_today_entry_$index'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E9F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_outlined, size: 15, color: _teal),
              const SizedBox(width: 5),
              Text(time, style: _style(12, weight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 7,
            children: [
              _entryValue('Ánimo', MoodEnergyStore.moodLabel(entry.mood),
                  const Color(0xFFFFF0F7), const Color(0xFFB6538F)),
              _entryValue('Energía', MoodEnergyStore.energyLabel(entry.energy),
                  const Color(0xFFEAF8F2), _teal),
            ],
          ),
          if (entry.note != null && entry.note!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(entry.note!, style: _style(11, color: _muted)),
          ],
        ],
      ),
    );
  }

  Widget _entryValue(String title, String value, Color background, Color tone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text('$title: $value',
          style: _style(11, weight: FontWeight.w600, color: tone)),
    );
  }

'''
change("wellbeing", insert_before, today_widgets + insert_before,
       "wellbeing records list and cards")

# Real user check-ins take precedence over static demonstration samples when
# calculating a day's average; week and month reuse this method.
change("wellbeing",
       "  double? _dailyValue(DateTime date, List<WellbeingRecord> records) {\n"
       "    final sameDay = records",
       "  double? _dailyValue(DateTime date, List<WellbeingRecord> records) {\n"
       "    final personal = widget.moodEnergyStore?.entries\n"
       "            .where((e) => _sameDay(e.recordedAt.toLocal(), date))\n"
       "            .map((e) => _metric == WellbeingMetric.mood ? e.mood : e.energy)\n"
       "            .toList() ??\n"
       "        const <int>[];\n"
       "    if (personal.isNotEmpty) return _average(personal);\n\n"
       "    final sameDay = records",
       "wellbeing weekly/monthly real values override demo")

# Old test specifically verifies the previous 24-hour line chart. Update it
# to the new requested list without weakening other tests.
change("wellbeing_tests",
       "      await tester.tap(find.byKey(const ValueKey('wellbeing_metric_mood')));\n"
       "      await tester.pumpAndSettle();\n      expect(socialPattern, findsOneWidget);",
       "    await tester.tap(find.byKey(const ValueKey('wellbeing_period_1')));\n"
       "    await tester.pumpAndSettle();\n"
       "      await tester.tap(find.byKey(const ValueKey('wellbeing_metric_mood')));\n"
       "      await tester.pumpAndSettle();\n      expect(socialPattern, findsOneWidget);",
       "wellbeing keep period selector test valid")
change("wellbeing_tests",
       "  testWidgets('Hoy muestra las 24 horas en el eje horizontal', (tester) async {",
       "  testWidgets('Hoy muestra los registros individuales, no el gráfico horario', (tester) async {",
       "wellbeing today test name")
change("wellbeing_tests",
       "    expect(find.text('Estado de ánimo por hora'), findsOneWidget);\n"
       "    expect(find.text('00'), findsOneWidget);\n"
       "    expect(find.text('12'), findsOneWidget);\n"
       "    expect(find.text('23'), findsOneWidget);",
       "    expect(find.byKey(const ValueKey('wellbeing_today_entries')), findsOneWidget);\n"
       "    expect(find.text('Registros de hoy'), findsOneWidget);\n"
       "    expect(find.byKey(const ValueKey('wellbeing_chart')), findsNothing);",
       "wellbeing today expectation")

# All-or-nothing validation: no file is written until every marker matches.
for key, path in files.items():
    if originals[key] != changed[key]:
        path.write_text(changed[key], encoding="utf-8")
        print(f"Actualizado: {path.relative_to(root)}")
print('Archivos de Analítica actualizados sin sobrescribir el resto del código.')
