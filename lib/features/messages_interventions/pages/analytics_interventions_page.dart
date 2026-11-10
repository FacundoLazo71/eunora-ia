import '../../../core/api/api_pause_executions.dart';

import 'package:flutter/material.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import 'analytics_intervention_detail_page.dart';
import '../domain/messages_interventions.dart';

/// Figma 03.14 · Estadísticas · Intervenciones.
class EunoraAnalyticsInterventionsPage extends StatefulWidget {
  const EunoraAnalyticsInterventionsPage({
    super.key,
    this.pauseExecutions,
    required this.repository,
    required this.onTabSelected,
  });
  final MessagesInterventionsRepository repository;
  final ApiPauseExecutions? pauseExecutions;
  final ValueChanged<int> onTabSelected;
  @override
  State<EunoraAnalyticsInterventionsPage> createState() =>
      _EunoraAnalyticsInterventionsPageState();
}

class _EunoraAnalyticsInterventionsPageState
    extends State<EunoraAnalyticsInterventionsPage> {
  static const ink = Color(0xFF102A31),
      muted = Color(0xFF5F708F),
      purple = Color(0xFF8B7ED8),
      border = Color(0xFFE4E9F0);
  List<EunoraIntervention> items = [];
  int filter = 0;
  bool loading = true, failed = false;
  @override
  void initState() {
    super.initState();
    widget.repository.addListener(_reload);
    _load();
  }

  @override
  void dispose() {
    widget.repository.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    try {
      final v = await widget.repository.loadInterventions();
      if (mounted) {
        setState(() {
          items = v;
          loading = false;
          failed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          failed = true;
        });
      }
    }
  }

  List<EunoraIntervention> get visible {
    if (filter == 0) return items;
    final status = switch (filter) {
      1 => EunoraInterventionStatus.accepted,
      2 => EunoraInterventionStatus.postponed,
      3 => EunoraInterventionStatus.rejected,
      4 => EunoraInterventionStatus.dismissed,
      5 => EunoraInterventionStatus.intentionalUse,
      _ => EunoraInterventionStatus.pending,
    };
    return items.where((i) => i.status == status).toList();
  }

  Future<void> _detail(EunoraIntervention item) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => EunoraAnalyticsInterventionDetailPage(
          intervention: item,
          repository: widget.repository,
          pauseExecutions: widget.pauseExecutions,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFCFA),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xFFFBFCFA)),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: .2,
                        child: Image.asset(
                          'assets/images/analitica/resumen_fondo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      _header(),
                      Expanded(
                        child: loading
                            ? const Center(child: CircularProgressIndicator())
                            : failed
                            ? _empty(
                                'No pudimos cargar tus intervenciones.',
                                _load,
                              )
                            : SingleChildScrollView(
                                key: const ValueKey('interventions_scroll'),
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  0,
                                  18,
                                  18,
                                ),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 440,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _summary(),
                                        const SizedBox(height: 16),
                                        _filters(),
                                        const SizedBox(height: 12),
                                        if (visible.isEmpty)
                                          _empty(
                                            'No hay intervenciones para '
                                            'este filtro.',
                                          )
                                        else
                                          for (final intervention
                                              in visible) ...[
                                            _card(intervention),
                                            const SizedBox(height: 12),
                                          ],
                                        _hint(),
                                      ],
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

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
    child: Row(
      children: [
        InkWell(
          key: const ValueKey('interventions_back'),
          onTap: () => Navigator.maybePop(context),
          child: const SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.arrow_back, size: 22, color: ink),
          ),
        ),
        const SizedBox(width: 17),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Intervenciones',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Pausas que Eunora te ha sugerido.',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _summary() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - DateTime.monday),
    );
    final weekItems = items.where((item) {
      final occurredAt = item.occurredAt.toLocal();
      final day = DateTime(occurredAt.year, occurredAt.month, occurredAt.day);
      return !day.isBefore(weekStart) && !day.isAfter(today);
    }).toList();

    final done = weekItems
            .where((i) => i.status == EunoraInterventionStatus.completed)
            .length,
        post = weekItems
            .where((i) => i.status == EunoraInterventionStatus.postponed)
            .length,
        rej = weekItems
            .where((i) => i.status == EunoraInterventionStatus.rejected)
            .length,
        help = weekItems.where((i) => i.helped).length;
    final accepted = weekItems
        .where((i) => i.status == EunoraInterventionStatus.accepted)
        .length;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5FF),
        border: Border.all(color: const Color(0xFFC8BFFF)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.spa_outlined, size: 35, color: purple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weekItems.length} sugerencias esta semana',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.repository.usesServerInterventions
                      ? '$accepted aceptadas · $post pospuestas · $rej rechazadas'
                      : '$accepted aceptadas · $done realizadas · $post pospuestas · $rej rechazadas',
                  style: TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
          if (!widget.repository.usesServerInterventions)
            Column(
              children: [
                Text(
                  '$help',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: purple,
                  ),
                ),
                Text(
                  'te ayudaron',
                  style: TextStyle(fontSize: 9, color: muted),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _filters() {
    const labels = [
      'Todas',
      'Aceptadas',
      'Pospuestas',
      'Rechazadas',
      'Descartadas',
      'Uso intencional',
      'Pendientes',
    ];
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          SizedBox(
            width: 96,
            child: InkWell(
              key: ValueKey('interventions_filter_$i'),
              onTap: () => setState(() => filter = i),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: filter == i ? purple : Colors.white,
                  border: Border.all(color: filter == i ? purple : border),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  labels[i],
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: filter == i ? Colors.white : muted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _dayLabel(DateTime value) {
    final local = value.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    if (day.isAtSameMomentAs(today)) return 'Hoy';
    if (day.isAtSameMomentAs(yesterday)) return 'Ayer';

    return '${day.day.toString().padLeft(2, '0')}/'
        '${day.month.toString().padLeft(2, '0')}/'
        '${day.year}';
  }

  Widget _card(EunoraIntervention item) {
    final status = _status(item.status);
    final occurredAt = item.occurredAt.toLocal();
    final time =
        '${occurredAt.hour.toString().padLeft(2, '0')}:'
        '${occurredAt.minute.toString().padLeft(2, '0')}';
    final day = _dayLabel(occurredAt);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: border),
      ),
      child: InkWell(
        key: ValueKey('intervention_card_${item.id}'),
        onTap: () => _detail(item),
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 87,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 9, 10, 8),
            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0FBF8),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/images/analitica/progress_intervention.png',
                    width: 25,
                    height: 25,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      _icon(item.title),
                      size: 24,
                      color: const Color(0xFF237E78),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 5,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: status.$2,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status.$1,
                              style: TextStyle(fontSize: 9, color: status.$3),
                            ),
                          ),
                          if (item.durationMinutes > 0)
                            Text(
                              '· ${item.durationMinutes} min',
                              style: TextStyle(fontSize: 9, color: muted),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        '$day, $time',
                        style: TextStyle(fontSize: 9, color: muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 24, color: purple),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (String, Color, Color) _status(EunoraInterventionStatus s) => switch (s) {
    EunoraInterventionStatus.pending => (
      'Pendiente',
      const Color(0xFF5F708F),
      const Color(0xFFF0F3F5),
    ),
    EunoraInterventionStatus.completed => (
      'Realizada',
      const Color(0xFFDDF4EC),
      const Color(0xFF237E78),
    ),
    EunoraInterventionStatus.accepted => (
      'Aceptada',
      const Color(0xFFE7F0FC),
      const Color(0xFF426B9A),
    ),
    EunoraInterventionStatus.postponed => (
      'Pospuesta',
      const Color(0xFFFFF0D4),
      const Color(0xFFA8792F),
    ),
    EunoraInterventionStatus.rejected => (
      'Rechazada',
      const Color(0xFFFCEAF0),
      const Color(0xFF8F4655),
    ),
    EunoraInterventionStatus.dismissed => (
      'Descartada',
      const Color(0xFFF0F3F5),
      const Color(0xFF5F708F),
    ),
    EunoraInterventionStatus.intentionalUse => (
      'Uso intencional',
      const Color(0xFFE7F0FC),
      const Color(0xFF426B9A),
    ),
  };

  IconData _icon(String t) => t.contains('emoción')
      ? Icons.favorite_border
      : t.contains('intención')
      ? Icons.explore_outlined
      : t.contains('pantalla')
      ? Icons.phone_android_outlined
      : Icons.air_outlined;

  Widget _hint() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F5FF),
      border: Border.all(color: const Color(0xFFC8BFFF)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Icons.tune, color: purple, size: 21),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Cada pausa es opcional. Tú decides cuáles aceptar y cuándo.',
            style: TextStyle(fontSize: 10, color: muted),
          ),
        ),
      ],
    ),
  );

  Widget _empty(String t, [VoidCallback? retry]) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        Text(
          t,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: muted),
        ),
        if (retry != null)
          TextButton(onPressed: retry, child: const Text('Reintentar')),
      ],
    ),
  );
}
