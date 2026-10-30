import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'domain/wellbeing_data.dart';
import 'presentation/analytics_section_header.dart';

/// Figma 03.3. Gráfico y patrones derivados de registros provistos por repositorio.
class EunoraAnalyticsWellbeingPage extends StatefulWidget {
  const EunoraAnalyticsWellbeingPage({
    super.key,
    required this.repository,
    required this.onTabSelected,
    this.onSelectSection,
  });
  final WellbeingRepository repository;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<String>? onSelectSection;

  @override
  State<EunoraAnalyticsWellbeingPage> createState() => _WellbeingState();
}

class _WellbeingState extends State<EunoraAnalyticsWellbeingPage> {
  static const _assets = 'assets/images/analitica/';
  static const _ink = Color(0xFF102A31);
  static const _muted = Color(0xFF667980);
  static const _teal = Color(0xFF176B66);
  static const _border = Color(0xFFD7E4E0);
  static const _pink = Color(0xFFE56CB0);
  List<WellbeingRecord> _all = const [];
  bool _loading = true;
  bool _failed = false;
  bool _allPatterns = false;
  WellbeingPeriod _period = WellbeingPeriod.week;
  WellbeingMetric _metric = WellbeingMetric.mood;
  DateTimeRange? _custom;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _failed = false; });
    try {
      final records = await widget.repository.loadRecords();
      if (!mounted) return;
      setState(() { _all = records; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _failed = true; _loading = false; });
    }
  }

  @override
  void didUpdateWidget(covariant EunoraAnalyticsWellbeingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) _load();
  }

  List<WellbeingRecord> get _records {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime from;
    DateTime to = today;
    switch (_period) {
      case WellbeingPeriod.today: from = today;
      case WellbeingPeriod.week: from = today.subtract(Duration(days: today.weekday - 1));
      case WellbeingPeriod.month: from = DateTime(today.year, today.month, 1);
      case WellbeingPeriod.custom:
        if (_custom == null) return const [];
        from = _custom!.start;
        to = _custom!.end;
    }
    return WellbeingAnalysis(_all).between(from, to);
  }

  TextStyle _style(double size, {FontWeight weight = FontWeight.w400, Color color = _ink}) =>
      TextStyle(fontFamily: 'Inter', fontSize: size, color: color, fontWeight: weight);

  void _openTab(String tab) {
    if (widget.onSelectSection != null) widget.onSelectSection!(tab);
    else if (tab == 'Resumen') Navigator.of(context).maybePop();
    else ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$tab: pantalla pendiente.')));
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
    setState(() { _custom = selected; _period = WellbeingPeriod.custom; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF9),
    body: SafeArea(child: Column(children: [
      Expanded(child: Stack(fit: StackFit.expand, children: [
        IgnorePointer(child: Opacity(opacity: .20, child: Image.asset(
          '${_assets}resumen_fondo.png', fit: BoxFit.cover, alignment: Alignment.topCenter,
          errorBuilder: (_, _, _) => const SizedBox.shrink()))),
        Column(children: [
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
          Expanded(child: SingleChildScrollView(
            key: const ValueKey('wellbeing_scroll'),
            physics: const ClampingScrollPhysics(),
            child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _body(),
              ),
            )),
          )),
        ]),
      ])),
      SizedBox(height: 56, child: EunoraBottomNav(
        selectedIndex: 2, onDestinationSelected: widget.onTabSelected)),
    ])),
  );

  Widget _body() {
    final records = _records;
    final patterns = WellbeingAnalysis(_all).patterns(records);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _periodTabs(),
      const SizedBox(height: 14),
      if (_loading) const Padding(
        padding: EdgeInsets.all(44), child: Center(child: CircularProgressIndicator()))
      else if (_failed) Center(child: TextButton(onPressed: _load, child: const Text('No se pudo cargar. Reintentar')))
      else ...[
        _chart(records),
        const SizedBox(height: 6),
        _metricSwitch(),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Text('Patrones que te ayudan', style: _style(14, weight: FontWeight.w600))),
          if (patterns.length > 3) TextButton(
            key: const ValueKey('wellbeing_view_all'),
            onPressed: () => setState(() => _allPatterns = !_allPatterns),
            child: Text(_allPatterns ? 'Ver menos' : 'Ver todos', style: _style(10, color: _teal)),
          ),
        ]),
        const SizedBox(height: 4),
        if (patterns.isEmpty) _info('Aún no hay registros suficientes para identificar patrones.')
        else for (final pattern in (_allPatterns ? patterns : patterns.take(3))) ...[
          _pattern(pattern),
          const SizedBox(height: 10),
        ],
      ],
    ]);
  }

  Widget _periodTabs() => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Row(children: [
      for (var i = 0; i < 4; i++) Expanded(child: Material(
        color: _period.index == i ? const Color(0xFF317C78) : const Color(0xFFBFEDDD),
        child: InkWell(key: ValueKey('wellbeing_period_$i'), onTap: () => _choosePeriod(i),
          child: SizedBox(height: 32, child: Center(child: Text(
            const ['Hoy','Esta semana','Este mes','Personalizar'][i],
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: _style(9.4, weight: FontWeight.w500,
              color: _period.index == i ? Colors.white : _teal),
          )))),
      )),
    ]),
  );

  Widget _chart(List<WellbeingRecord> records) {
    final valid = records.where((r) => _metric == WellbeingMetric.mood ? r.mood != null : r.energy != null).toList();
    return Container(
      key: const ValueKey('wellbeing_chart'),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(18)),
      constraints: const BoxConstraints(minHeight: 162),
      padding: const EdgeInsets.fromLTRB(15, 8, 15, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_metric == WellbeingMetric.mood ? 'Estado de ánimo en el período' : 'Energía en el período',
          style: _style(13, weight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (valid.isEmpty) SizedBox(height: 120, child: Center(child: Text(
          'Sin registros para este período.', style: _style(11, color: _muted))))
        else SizedBox(height: 120, child: Row(children: [
          SizedBox(width: 31, child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _face(Icons.sentiment_very_satisfied_outlined, const Color(0xFFEEB7D5)),
              _face(Icons.sentiment_neutral_outlined, const Color(0xFFF5D4E9)),
              _face(Icons.sentiment_dissatisfied_outlined, const Color(0xFFE8A3CD)),
            ])),
          const SizedBox(width: 10),
          Expanded(child: LayoutBuilder(builder: (_, constraints) =>
            CustomPaint(painter: _MoodPainter(records, _metric),
              size: Size(constraints.maxWidth, 120)))),
        ])),
      ]),
    );
  }

  Widget _face(IconData symbol, Color color) => Container(
    width: 27, height: 27, decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Icon(symbol, size: 19, color: const Color(0xFF8B4268)),
  );

  Widget _metricSwitch() => Align(
    alignment: Alignment.centerRight,
    child: Container(
      height: 26, width: 164,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), color: const Color(0xFFC1E7DA)),
      child: Row(children: [
        for (final m in WellbeingMetric.values) Expanded(child: InkWell(
          key: ValueKey('wellbeing_metric_${m.name}'),
          onTap: () => setState(() => _metric = m),
          borderRadius: BorderRadius.circular(13),
          child: Container(alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(13),
              color: _metric == m ? _teal : Colors.transparent),
            child: Text(m == WellbeingMetric.mood ? 'Ánimo' : 'Energía',
              style: _style(13, weight: FontWeight.w500,
                color: _metric == m ? Colors.white : _teal))),
        )),
      ]),
    ),
  );

  Widget _pattern(WellbeingPattern pattern) => Container(
    key: ValueKey('wellbeing_pattern_${pattern.id}'),
    constraints: const BoxConstraints(minHeight: 56),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(14)),
    child: Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(
        shape: BoxShape.circle, color: _patternColor(pattern.id)),
        child: Padding(padding: const EdgeInsets.all(8), child: Image.asset(
          pattern.iconAsset, fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Icon(_patternFallback(pattern.id),
            color: _ink, size: 22)))),
      const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(pattern.title, style: _style(10, weight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(pattern.description, style: _style(9, color: _muted)),
        ])),
    ]),
  );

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

  Widget _info(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Text(message, style: _style(11, color: _muted), textAlign: TextAlign.center));
}

/// Trazo y puntos del gráfico calculados desde el período seleccionado.
/// No se interpolan registros ausentes: los huecos permanecen vacíos.
class _MoodPainter extends CustomPainter {
  _MoodPainter(this.records, this.metric);
  final List<WellbeingRecord> records;
  final WellbeingMetric metric;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = const Color(0xFFF4BDD9)..strokeWidth = 1;
    final line = Paint()..color = const Color(0xFFE56CB0)..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final point = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final pointBorder = Paint()..color = const Color(0xFFE56CB0)
      ..strokeWidth = 2..style = PaintingStyle.stroke;
    const top = 10.0;
    final chartBottom = size.height - 20;
    for (var i = 0; i < 3; i++) {
      final y = top + (chartBottom - top) * i / 2;
      canvas.drawLine(Offset(0,y), Offset(size.width,y),grid);
    }
    if (records.isEmpty) return;
    final ordered = [...records]..sort((a,b) => a.day.compareTo(b.day));
    final first = DateTime(ordered.first.day.year,ordered.first.day.month,ordered.first.day.day);
    final last = DateTime(ordered.last.day.year,ordered.last.day.month,ordered.last.day.day);
    final span = math.max(6, last.difference(first).inDays);
    final path = Path();
    Offset? previous;
    DateTime? previousDate;
    for (final r in ordered) {
      final v = metric == WellbeingMetric.mood ? r.mood : r.energy;
      if (v == null || v < 1 || v > 5) {
        previous = null;
        previousDate = null;
        continue;
      }
      if (previousDate != null && r.day.difference(previousDate).inDays != 1) {
        previous = null; // No trazar líneas atravesando días sin registros.
      }
      final x = 5 + (size.width - 10) * r.day.difference(first).inDays / span;
      final y = top + (5 - v) * (chartBottom - top) / 4;
      final o = Offset(x,y);
      if (previous == null) { path.moveTo(o.dx,o.dy); } else { path.lineTo(o.dx,o.dy); }
      previous = o;
      previousDate = r.day;
      canvas.drawCircle(o,3.5,point);
      canvas.drawCircle(o,3.5,pointBorder);
    }
    canvas.drawPath(path,line);
    final labels = ['L','M','X','J','V','S','D'];
    for (var i=0; i<7; i++) {
      final painter = TextPainter(text: TextSpan(text:labels[i],style:const TextStyle(
          color: Color(0xFF667980),fontSize:8)),textDirection:TextDirection.ltr)..layout();
      painter.paint(canvas,Offset(5+(size.width-10)*i/6-painter.width/2,chartBottom+3));
    }
  }
  @override
  bool shouldRepaint(covariant _MoodPainter old) =>
    old.metric != metric || old.records != records;
}
