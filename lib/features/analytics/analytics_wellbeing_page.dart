import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'analytics_patterns_page.dart';
import 'analytics_progress_page.dart';
import 'data/demo_progress_repository.dart';
import 'data/demo_wellbeing_repository.dart';
import 'domain/progress_data.dart';
import 'analytics_focus_pattern_page.dart';
import 'domain/wellbeing_data.dart';
import '../home/data/mood_energy_store.dart';
import 'presentation/analytics_section_header.dart';

/// Figma 03.3. El gráfico cambia según el período; los patrones se calculan
/// de forma independiente del selector Ánimo/Energía y muestran hasta cinco.
class EunoraAnalyticsWellbeingPage extends StatefulWidget {
  const EunoraAnalyticsWellbeingPage({
    super.key,
    required this.repository,
    required this.onTabSelected,
    this.onSelectSection,
    this.moodEnergyStore,
  });

  final WellbeingRepository repository;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<String>? onSelectSection;
  final MoodEnergyStore? moodEnergyStore;

  @override
  State<EunoraAnalyticsWellbeingPage> createState() => _WellbeingState();
}

class _WellbeingState extends State<EunoraAnalyticsWellbeingPage> {
  static const _assets = 'assets/images/analitica/';
  static const _ink = Color(0xFF102A31);
  static const _muted = Color(0xFF667980);
  static const _teal = Color(0xFF176B66);
  static const _border = Color(0xFFD7E4E0);

  List<WellbeingRecord> _all = const [];
  bool _loading = true;
  bool _failed = false;
  int _request = 0;
  WellbeingPeriod _period = WellbeingPeriod.week;
  WellbeingMetric _metric = WellbeingMetric.mood;
  DateTimeRange? _custom;

  @override
  void initState() {
    super.initState();
    widget.moodEnergyStore?.addListener(_onMoodEnergyChanged);
    _load();
  }

  @override
  void dispose() {
    widget.moodEnergyStore?.removeListener(_onMoodEnergyChanged);
    super.dispose();
  }

  void _onMoodEnergyChanged() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final records = await widget.repository.loadRecords();
      if (!mounted || request != _request) return;
      setState(() {
        _all = records;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  void didUpdateWidget(covariant EunoraAnalyticsWellbeingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moodEnergyStore != widget.moodEnergyStore) {
      oldWidget.moodEnergyStore?.removeListener(_onMoodEnergyChanged);
      widget.moodEnergyStore?.addListener(_onMoodEnergyChanged);
    }
    if (oldWidget.repository != widget.repository ||
        oldWidget.moodEnergyStore != widget.moodEnergyStore) {
      _load();
    }
  }

  List<WellbeingRecord> get _records {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime from;
    DateTime to = today;

    switch (_period) {
      case WellbeingPeriod.today:
        from = today;
      case WellbeingPeriod.week:
        from = today.subtract(Duration(days: today.weekday - 1));
      case WellbeingPeriod.month:
        from = DateTime(today.year, today.month, 1);
      case WellbeingPeriod.custom:
        if (_custom == null) return const [];
        from = _custom!.start;
        to = _custom!.end;
    }

    return WellbeingAnalysis(_all).between(from, to);
  }

  TextStyle _style(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = _ink,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      color: color,
      fontWeight: weight,
    );
  }

  void _openTab(String tab) {
    if (widget.onSelectSection != null) {
      widget.onSelectSection!(tab);
    } else if (tab == 'Resumen') {
      Navigator.of(context).maybePop();
    } else if (tab == 'Progreso') {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => EunoraAnalyticsProgressPage(
            repository: widget.repository is DemoWellbeingRepository
                ? DemoProgressRepository()
                : EmptyProgressRepository(),
            onTabSelected: widget.onTabSelected,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$tab: pantalla pendiente.')));
    }
  }

  void _openAllPatterns() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsPatternsPage(
          repository: widget.repository,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );
  }

  Future<void> _choosePeriod(int index) async {
    if (index < 3) {
      setState(() => _period = WellbeingPeriod.values[index]);
      return;
    }

    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _custom,
      helpText: 'Selecciona un período',
      saveText: 'Aplicar',
    );

    if (!mounted || selected == null) return;
    setState(() {
      _custom = selected;
      _period = WellbeingPeriod.custom;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF9),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  IgnorePointer(
                    child: Opacity(
                      opacity: .20,
                      child: Image.asset(
                        '${_assets}resumen_fondo.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      EunoraAnalyticsSectionHeader(
                        title: 'Bienestar y patrones',
                        subtitle: 'Tu estado también forma parte del progreso.',
                        selectedTab: 'Bienestar',
                        keyPrefix: 'wellbeing_tab',
                        backKey: const ValueKey('wellbeing_back'),
                        backIconAsset: '${_assets}volver.svg',
                        onBack: () => Navigator.of(context).maybePop(),
                        onSelectTab: _openTab,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          key: const ValueKey('wellbeing_scroll'),
                          physics: const ClampingScrollPhysics(),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  12,
                                ),
                                child: _body(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 56,
              child: EunoraBottomNav(
                selectedIndex: 2,
                onDestinationSelected: widget.onTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    final records = _records;

    // Los patrones son históricos: a diferencia del gráfico no cambian al
    // seleccionar Hoy/Semana/Mes. Tarjeta y detalle usan la MISMA fuente.
    final patternRecords = _all;
    final patterns = WellbeingAnalysis(patternRecords)
        .patterns(patternRecords)
        .take(5)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _periodTabs(),
        const SizedBox(height: 14),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(44),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_failed)
          Center(
            child: TextButton(
              onPressed: _load,
              child: const Text('No se pudo cargar. Reintentar'),
            ),
          )
        else ...[
          if (_period == WellbeingPeriod.today)
            _todayEntries()
          else ...[
            _chart(records),
            const SizedBox(height: 6),
            _metricSwitch(),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Patrones que te ayudan',
                  style: _style(14, weight: FontWeight.w600),
                ),
              ),
              TextButton(
                key: const ValueKey('wellbeing_view_all'),
                onPressed: _openAllPatterns,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 24),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                child: Text('Ver todos', style: _style(10, color: _teal)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Los patrones consideran todo tu historial, no solo el período del gráfico.',
            style: _style(9, color: _muted),
          ),
          const SizedBox(height: 4),
          if (patterns.isEmpty)
            _info('Aún no hay registros suficientes para identificar patrones.')
          else
            for (final pattern in patterns) ...[
              _pattern(pattern, patternRecords),
              const SizedBox(height: 10),
            ],
        ],
      ],
    );
  }

  Widget _todayEntries() {
    final now = DateTime.now();
    final store = widget.moodEnergyStore;
    final entries = store == null
        ? _all
              .where(
                (r) =>
                    r.recordedAt != null &&
                    _sameDay(r.recordedAt!.toLocal(), now),
              )
              .map(
                (r) => MoodEnergyEntry(
                  recordedAt: r.recordedAt!.toLocal(),
                  mood: r.mood ?? 0,
                  energy: r.energy ?? 0,
                ),
              )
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
          Text('Registros de hoy', style: _style(14, weight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(
            'Cada registro conserva la hora, el ánimo y la energía.',
            style: _style(10, color: _muted),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Aún no hay registros de ánimo y energía hoy.',
                textAlign: TextAlign.center,
                style: _style(11, color: _muted),
              ),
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
    final time =
        '${at.hour.toString().padLeft(2, '0')}:'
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
              _entryValue(
                'Ánimo',
                MoodEnergyStore.moodLabel(entry.mood),
                const Color(0xFFFFF0F7),
                const Color(0xFFB6538F),
              ),
              _entryValue(
                'Energía',
                MoodEnergyStore.energyLabel(entry.energy),
                const Color(0xFFEAF8F2),
                _teal,
              ),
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
      child: Text(
        '$title: $value',
        style: _style(11, weight: FontWeight.w600, color: tone),
      ),
    );
  }

  Widget _periodTabs() {
    const labels = ['Hoy', 'Esta semana', 'Este mes', 'Personalizar'];

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            Expanded(
              child: Material(
                color: _period.index == index
                    ? const Color(0xFF317C78)
                    : const Color(0xFFBFEDDD),
                child: InkWell(
                  key: ValueKey('wellbeing_period_$index'),
                  onTap: () => _choosePeriod(index),
                  child: SizedBox(
                    height: 32,
                    child: Center(
                      child: Text(
                        labels[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _style(
                          9.4,
                          weight: FontWeight.w500,
                          color: _period.index == index ? Colors.white : _teal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chart(List<WellbeingRecord> records) {
    final buckets = _chartBuckets(records);
    final hasValues = buckets.any((bucket) => bucket.value != null);
    final labels = _chartAxisLabels(buckets);

    final metricLabel = _metric == WellbeingMetric.mood
        ? 'Estado de ánimo'
        : 'Energía';
    final periodLabel = switch (_period) {
      WellbeingPeriod.today => 'por hora',
      WellbeingPeriod.week => 'esta semana',
      WellbeingPeriod.month => 'este mes',
      WellbeingPeriod.custom => 'en el período',
    };

    final emptyMessage = _period == WellbeingPeriod.today
        ? 'Sin registros por hora para este día.'
        : 'Sin registros para este período.';

    return Container(
      key: const ValueKey('wellbeing_chart'),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(18),
      ),
      constraints: const BoxConstraints(minHeight: 162),
      padding: const EdgeInsets.fromLTRB(15, 8, 15, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$metricLabel $periodLabel',
            style: _style(13, weight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 31,
                height: 112,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _face(
                      Icons.sentiment_very_satisfied_outlined,
                      const Color(0xFFEEB7D5),
                    ),
                    _face(
                      Icons.sentiment_neutral_outlined,
                      const Color(0xFFF5D4E9),
                    ),
                    _face(
                      Icons.sentiment_dissatisfied_outlined,
                      const Color(0xFFE8A3CD),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 96,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(painter: _MoodPainter(buckets)),
                          if (!hasValues)
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                color: Colors.white.withValues(alpha: .88),
                                child: Text(
                                  emptyMessage,
                                  textAlign: TextAlign.center,
                                  style: _style(9, color: _muted),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 12,
                      child: Row(
                        children: [
                          for (final label in labels)
                            Expanded(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: _style(
                                  _period == WellbeingPeriod.today ? 6.2 : 8,
                                  color: _muted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<_WellbeingChartBucket> _chartBuckets(List<WellbeingRecord> records) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_period) {
      case WellbeingPeriod.today:
        return List.generate(24, (hour) {
          final values = records
              .where((record) {
                final timestamp = record.recordedAt?.toLocal();
                return timestamp != null &&
                    _sameDay(timestamp, today) &&
                    timestamp.hour == hour;
              })
              .map(_metricValue)
              .whereType<int>()
              .where((value) => value >= 1 && value <= 5)
              .toList();

          return _WellbeingChartBucket(
            label: hour.toString().padLeft(2, '0'),
            value: _average(values),
          );
        });

      case WellbeingPeriod.week:
        final monday = today.subtract(
          Duration(days: today.weekday - DateTime.monday),
        );
        const labels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

        return List.generate(7, (index) {
          final date = monday.add(Duration(days: index));
          return _WellbeingChartBucket(
            label: labels[index],
            value: _dailyValue(date, records),
          );
        });

      case WellbeingPeriod.month:
        final firstDay = DateTime(today.year, today.month, 1);
        final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
        final weekdayOffset = firstDay.weekday - DateTime.monday;
        final weekCount = (weekdayOffset + daysInMonth + 6) ~/ 7;

        return List.generate(weekCount, (weekIndex) {
          final values = <double>[];

          for (var day = 1; day <= daysInMonth; day++) {
            final index = (weekdayOffset + day - 1) ~/ 7;
            if (index != weekIndex) continue;

            final value = _dailyValue(
              DateTime(today.year, today.month, day),
              records,
            );
            if (value != null) values.add(value);
          }

          return _WellbeingChartBucket(
            label: 'S${weekIndex + 1}',
            value: values.isEmpty
                ? null
                : values.reduce((a, b) => a + b) / values.length,
          );
        });

      case WellbeingPeriod.custom:
        if (_custom == null) return const [];

        final start = DateTime(
          _custom!.start.year,
          _custom!.start.month,
          _custom!.start.day,
        );
        final end = DateTime(
          _custom!.end.year,
          _custom!.end.month,
          _custom!.end.day,
        );
        final totalDays = end.difference(start).inDays + 1;

        if (totalDays <= 7) {
          return List.generate(totalDays, (index) {
            final date = start.add(Duration(days: index));
            return _WellbeingChartBucket(
              label: date.day.toString(),
              value: _dailyValue(date, records),
            );
          });
        }

        final weekCount = (totalDays + 6) ~/ 7;
        return List.generate(weekCount, (weekIndex) {
          final values = <double>[];
          final first = start.add(Duration(days: weekIndex * 7));
          final last = math.min(6, totalDays - weekIndex * 7 - 1).toInt();

          for (var offset = 0; offset <= last; offset++) {
            final value = _dailyValue(
              first.add(Duration(days: offset)),
              records,
            );
            if (value != null) values.add(value);
          }

          return _WellbeingChartBucket(
            label: 'S${weekIndex + 1}',
            value: values.isEmpty
                ? null
                : values.reduce((a, b) => a + b) / values.length,
          );
        });
    }
  }

  List<String> _chartAxisLabels(List<_WellbeingChartBucket> buckets) {
    if (_period == WellbeingPeriod.today) {
      return List.generate(24, (hour) => hour.toString().padLeft(2, '0'));
    }
    return buckets.map((bucket) => bucket.label).toList();
  }

  double? _dailyValue(DateTime date, List<WellbeingRecord> records) {
    final personal =
        widget.moodEnergyStore?.entries
            .where((e) => _sameDay(e.recordedAt.toLocal(), date))
            .map((e) => _metric == WellbeingMetric.mood ? e.mood : e.energy)
            .toList() ??
        const <int>[];
    if (personal.isNotEmpty) return _average(personal);

    final sameDay = records
        .where((record) => _sameDay(record.day, date))
        .toList();

    // Si hay observaciones con hora, se promedian esas observaciones.
    // Si no, se utiliza el resumen diario. Nunca se mezclan ambos niveles.
    final timed = sameDay.where((record) => record.recordedAt != null).toList();
    final source = timed.isNotEmpty
        ? timed
        : sameDay.where((record) => record.recordedAt == null).toList();

    final values = source
        .map(_metricValue)
        .whereType<int>()
        .where((value) => value >= 1 && value <= 5)
        .toList();

    return _average(values);
  }

  int? _metricValue(WellbeingRecord record) {
    return _metric == WellbeingMetric.mood ? record.mood : record.energy;
  }

  double? _average(List<int> values) {
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _face(IconData symbol, Color color) {
    return Container(
      width: 27,
      height: 27,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(symbol, size: 19, color: const Color(0xFF8B4268)),
    );
  }

  Widget _metricSwitch() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        height: 26,
        width: 164,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: const Color(0xFFC1E7DA),
        ),
        child: Row(
          children: [
            for (final metric in WellbeingMetric.values)
              Expanded(
                child: InkWell(
                  key: ValueKey('wellbeing_metric_${metric.name}'),
                  onTap: () => setState(() => _metric = metric),
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: _metric == metric ? _teal : Colors.transparent,
                    ),
                    child: Text(
                      metric == WellbeingMetric.mood ? 'Ánimo' : 'Energía',
                      style: _style(
                        13,
                        weight: FontWeight.w500,
                        color: _metric == metric ? Colors.white : _teal,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _pattern(
    WellbeingPattern pattern,
    List<WellbeingRecord> patternRecords,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: pattern.id == 'best-focus-hours'
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EunoraAnalyticsFocusPatternPage(
                    records: patternRecords,
                    onTabSelected: (index) {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      widget.onTabSelected(index);
                    },
                  ),
                ),
              )
            : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          key: ValueKey('wellbeing_pattern_${pattern.id}'),
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _patternColor(pattern.id),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    pattern.iconAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      _patternFallback(pattern.id),
                      color: _ink,
                      size: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      pattern.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(10, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pattern.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _style(9, color: _muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _patternColor(String id) => switch (id) {
    'best-focus-hours' => const Color(0xFFFFEDCC),
    'rest' => const Color(0xFFE5F0FF),
    'meditation' => const Color(0xFFEEE5FF),
    _ => const Color(0xFFFFEAF2),
  };

  IconData _patternFallback(String id) => switch (id) {
    'best-focus-hours' => Icons.star_border,
    'rest' => Icons.nightlight_outlined,
    'meditation' => Icons.spa_outlined,
    _ => Icons.favorite_border,
  };

  Widget _info(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text(
        message,
        style: _style(11, color: _muted),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _WellbeingChartBucket {
  const _WellbeingChartBucket({required this.label, required this.value});

  final String label;
  final double? value;
}

/// Dibuja únicamente los valores disponibles. Los huecos de datos no se
/// interpolan ni se conectan con líneas ficticias.
class _MoodPainter extends CustomPainter {
  const _MoodPainter(this.buckets);

  final List<_WellbeingChartBucket> buckets;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFF4BDD9)
      ..strokeWidth = 1;
    final line = Paint()
      ..color = const Color(0xFFE56CB0)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final point = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final pointBorder = Paint()
      ..color = const Color(0xFFE56CB0)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const top = 8.0;
    final chartBottom = size.height - 8;

    for (var index = 0; index < 3; index++) {
      final y = top + (chartBottom - top) * index / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    if (buckets.isEmpty) return;

    final path = Path();
    var previousIndex = -2;

    for (var index = 0; index < buckets.length; index++) {
      final value = buckets[index].value;
      if (value == null || value < 1 || value > 5) {
        previousIndex = -2;
        continue;
      }

      final x = buckets.length == 1
          ? size.width / 2
          : 5 + (size.width - 10) * index / (buckets.length - 1);
      final y = top + (5 - value) * (chartBottom - top) / 4;
      final pointOffset = Offset(x, y);

      if (previousIndex != index - 1) {
        path.moveTo(pointOffset.dx, pointOffset.dy);
      } else {
        path.lineTo(pointOffset.dx, pointOffset.dy);
      }

      previousIndex = index;
      canvas.drawCircle(pointOffset, 3.5, point);
      canvas.drawCircle(pointOffset, 3.5, pointBorder);
    }

    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _MoodPainter oldDelegate) =>
      oldDelegate.buckets != buckets;
}
