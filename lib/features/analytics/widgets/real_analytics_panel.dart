import 'package:flutter/material.dart';

import '../domain/analytics_report.dart';

class RealAnalyticsPanel extends StatefulWidget {
  const RealAnalyticsPanel({super.key, required this.repository});
  final AnalyticsHistoryRepository repository;
  @override
  State<RealAnalyticsPanel> createState() => _RealAnalyticsPanelState();
}

class _RealAnalyticsPanelState extends State<RealAnalyticsPanel> {
  AnalyticsReportData? _report;
  String _period = 'week';
  bool _loading = true;
  bool _failed = false;
  DateTimeRange? _range;
  DateTime? _today;
  int _request = 0;
  static const _periods = {
    'today': 'Hoy',
    'week': 'Esta semana',
    'month': 'Este mes',
    'custom': 'Elegir fechas',
  };
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant RealAnalyticsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final report = await widget.repository.loadReport(
        period: _period == 'custom' ? 'week' : _period,
        start: _period == 'custom' ? _range?.start : null,
        end: _period == 'custom' ? _range?.end : null,
      );
      if (_period != 'custom' && request == _request) _today = report.last;
      if (mounted && request == _request) {
        setState(() {
          _report = report;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted && request == _request) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  Future<void> _select(String period) async {
    if (period == 'custom') {
      if (_report == null) return;
      final today = _today ?? _report!.last;
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(today.year - 1),
        lastDate: today,
        initialDateRange:
            _range ?? DateTimeRange(start: _report!.first, end: today),
      );
      if (!mounted || range == null) return;
      final count =
          DateTime.utc(range.end.year, range.end.month, range.end.day)
              .difference(
                DateTime.utc(
                  range.start.year,
                  range.start.month,
                  range.start.day,
                ),
              )
              .inDays +
          1;
      if (count > 31) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Elige hasta 31 fechas.')));
        return;
      }
      _range = range;
    }
    setState(() => _period = period);
    await _load();
  }

  Widget _value(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
  String _count(dynamic value) => value?.toString() ?? 'Sin dato';
  Widget _section(String title, List<Widget> children) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD7E4E0)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final data = report?.period;
    final responses =
        data?['intervention_responses'] as Map<String, dynamic>? ?? {};
    final categories =
        data?['usage_by_category'] as Map<String, dynamic>? ?? {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final period in _periods.entries)
              ChoiceChip(
                key: ValueKey('real_period_${period.key}'),
                label: Text(period.value),
                selected: _period == period.key,
                onSelected: _loading ? null : (_) => _select(period.key),
              ),
          ],
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_failed)
          TextButton(
            onPressed: _load,
            child: const Text('No pudimos cargar las estadísticas. Reintentar'),
          )
        else if (report != null && data != null) ...[
          Text(
            '${report.data['start_date']} a ${report.data['end_date']} · ${report.zone}',
            key: const ValueKey('real_analytics_range'),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'),
            ),
          ),
          _section('Tiempo registrado', [
            _value(
              'Uso observado',
              analyticsDuration(data['usage_seconds'] as int?),
            ),
            _value(
              'Foco efectivo',
              analyticsDuration(data['focus_effective_seconds'] as int?),
            ),
            _value(
              'Cobertura con captura completa',
              analyticsDuration(
                data['usage_complete_coverage_seconds'] as int?,
              ),
            ),
            _value(
              'Sesiones con duración desconocida',
              _count(data['focus_unknown_sessions']),
            ),
            const Text(
              'Sin dato no significa cero. La cobertura corresponde a ventanas recibidas; no prueba captura continua de todo el día.',
            ),
            if ((data['usage_excluded_windows'] as int) > 0)
              Text(
                '${data['usage_excluded_windows']} ventanas ambiguas excluidas para no duplicar tiempo.',
              ),
            if ((data['usage_boundary_windows'] as int) > 0)
              const Text(
                'Hay ventanas que cruzan el límite del periodo; no se reparte su duración sin evidencia.',
              ),
          ]),
          _section('Uso por categoría', [
            if (categories.isEmpty)
              const Text('No hay uso atribuible con suficiente precisión.'),
            for (final category in categories.entries)
              _value(switch (category.key) {
                'study' => 'Estudio',
                'work' => 'Trabajo',
                'social' => 'Redes sociales',
                'video' => 'Videos',
                'entertainment' => 'Entretenimiento',
                'communication' => 'Comunicación',
                'other' => 'Otras actividades',
                'rest' => 'Descanso',
                'wellbeing' => 'Bienestar',
                'unknown' => 'Categoría desconocida',
                _ => 'Otras categorías',
              }, analyticsDuration(category.value as int)),
          ]),
          _section('Días en la zona elegida', [
            for (final day in report.daily) ...[
              _value(
                day['label'] as String,
                'Uso ${analyticsDuration(day['usage_seconds'] as int?)} · Foco ${analyticsDuration(day['focus_effective_seconds'] as int?)}',
              ),
              if ((day['usage_boundary_windows'] as int) > 0)
                const Text(
                  'Distribución diaria incompleta: una ventana cruza medianoche.',
                ),
            ],
          ]),
          if (report.first == report.last)
            _section('Horas observadas', [
              for (final hour in report.hourly)
                _value(
                  hour['label'] as String,
                  'Uso ${analyticsDuration(hour['usage_seconds'] as int?)} · Foco ${analyticsDuration(hour['focus_effective_seconds'] as int?)}',
                ),
            ]),
          _section('Pausas e intervenciones', [
            _value('Pausas completadas', _count(data['pauses_completed'])),
            _value('Pausas abandonadas', _count(data['pauses_abandoned'])),
            _value(
              'Tiempo efectivo de pausas atribuible',
              analyticsDuration(data['pause_effective_seconds'] as int?),
            ),
            _value(
              'Intervenciones generadas',
              _count(data['interventions_generated']),
            ),
            _value('Respuestas aceptadas', _count(responses['accepted'] ?? 0)),
            _value(
              'Uso intencional declarado',
              _count(responses['intentional_use'] ?? 0),
            ),
            const Text(
              'Aceptar una intervención y completar una pausa son registros distintos.',
            ),
          ]),
          _section('Progreso registrado', [
            _value(
              'Hábitos cumplidos por fecha registrada',
              _count(data['habits_completed']),
            ),
            _value(
              'Finalizaciones de objetivos',
              _count(data['goals_completed_events']),
            ),
            _value(
              'Reaperturas de objetivos',
              _count(data['goals_reopened_events']),
            ),
            _value(
              'Finalizaciones de tareas',
              _count(data['tasks_completed_events']),
            ),
            _value(
              'Reaperturas de tareas',
              _count(data['tasks_reopened_events']),
            ),
            const Text(
              'Historia de cambios registrada desde P-13. No se reconstruyen cambios anteriores ni programación histórica de hábitos.',
            ),
          ]),
          _section('Periodo anterior de igual duración', [
            Text('${report.comparison['start']} a ${report.comparison['end']}'),
            _value(
              'Cambio de foco efectivo',
              report.data['focus_change_percent'] == null
                  ? 'Sin evidencia comparable'
                  : '${report.data['focus_change_percent']}%',
            ),
            _value(
              'Cambio de uso observado',
              report.data['usage_change_percent'] == null
                  ? 'Sin cobertura comparable'
                  : '${report.data['usage_change_percent']}%',
            ),
          ]),
        ],
      ],
    );
  }
}
