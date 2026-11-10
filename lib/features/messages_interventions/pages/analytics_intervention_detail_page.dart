import '../../pause/pages/pause_catalog_page.dart';
import '../../../core/api/api_pause_executions.dart';

import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart' show ApiException;

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../domain/messages_interventions.dart';
import '../widgets/context_support_card.dart';

/// Figma 03.15 · Estadísticas · Detalle de intervención.
class EunoraAnalyticsInterventionDetailPage extends StatefulWidget {
  const EunoraAnalyticsInterventionDetailPage({
    super.key,
    this.pauseExecutions,
    required this.intervention,
    required this.repository,
    required this.onTabSelected,
  });
  final EunoraIntervention intervention;
  final MessagesInterventionsRepository repository;
  final ApiPauseExecutions? pauseExecutions;
  final ValueChanged<int> onTabSelected;
  @override
  State<EunoraAnalyticsInterventionDetailPage> createState() =>
      _EunoraAnalyticsInterventionDetailPageState();
}

class _EunoraAnalyticsInterventionDetailPageState
    extends State<EunoraAnalyticsInterventionDetailPage> {
  static const ink = Color(0xFF2E446B),
      muted = Color(0xFF5F708F),
      purple = Color(0xFF8A78C7),
      teal = Color(0xFF176B66);
  bool busy = false;
  bool loading = false, pending = false, failed = false;
  bool canDiscard = false;
  String? error;
  EunoraIntervention? _current;
  EunoraIntervention get item => _current ?? widget.intervention;
  String get status => item.status.label;

  @override
  void initState() {
    super.initState();
    if (widget.repository.usesServerInterventions) {
      loading = true;
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final waiting = await widget.repository.hasPendingInterventionAction(
        item.id,
      );
      if (!mounted) return;
      setState(() => pending = waiting);
      final discardable = await widget.repository.canDiscardRejectedResponse(
        item.id,
      );
      if (!mounted) return;
      setState(() => canDiscard = discardable);
      final fresh = await widget.repository.loadIntervention(item.id);
      if (mounted) {
        setState(() {
          _current = fresh;
          failed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          error ??= 'No pudimos actualizar la sugerencia. Reintenta.';
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _act(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } catch (failure) {
      if (mounted) {
        setState(
          () => error = failure is ApiException ? failure.message : 'No pudimos confirmar la operación. Conservamos cualquier pendiente para reintentar.',
        );
      }
    } finally {
      if (mounted) {
        await _load();
        if (mounted) setState(() => busy = false);
      }
    }
  }

  Widget _serverActions() {
    final enabled =
        !busy &&
        !loading &&
        !failed &&
        !pending &&
        item.canRespondAt(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.status == EunoraInterventionStatus.accepted &&
            widget.pauseExecutions != null)
          FilledButton(
            onPressed: busy || loading || pending
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => EunoraPauseCatalogPage(
                        api: widget.pauseExecutions,
                        interventionId: item.id,
                      ),
                    ),
                  ),
            child: const Text('Realizar una pausa'),
          ),
        if (loading || busy) const LinearProgressIndicator(),
        if (error != null) Text(error!, key: const Key('intervention-error')),
        TextButton(
          onPressed: busy ? null : () => _act(() async {}),
          child: const Text('Actualizar estado'),
        ),
        if (pending) ...[
          const Text(
            'Hay una operación pendiente de confirmación. Reintentar conserva la misma respuesta.',
          ),
          FilledButton(
            key: const Key('intervention-retry'),
            onPressed: busy
                ? null
                : () => _act(
                    () => widget.repository.retryInterventionAction(item.id),
                  ),
            child: const Text('Reintentar sincronización'),
          ),
          if (canDiscard)
            TextButton(
              key: const Key('intervention-discard-rejected'),
              onPressed: busy || loading
                  ? null
                  : () => _act(
                      () => widget.repository.discardRejectedResponse(item.id),
                    ),
              child: const Text('Descartar respuesta rechazada sin aplicar'),
            ),
        ],
        if (item.status == EunoraInterventionStatus.postponed &&
            item.postponedUntil != null)
          Text(
            'Pospuesta hasta ${item.postponedUntil!.toLocal()}. Después podrás responder.',
          ),
        for (final action in [
          EunoraInterventionStatus.accepted,
          EunoraInterventionStatus.postponed,
          EunoraInterventionStatus.dismissed,
          EunoraInterventionStatus.rejected,
          EunoraInterventionStatus.intentionalUse,
        ])
          OutlinedButton(
            key: Key('intervention-action-${action.name}'),
            onPressed: !enabled
                ? null
                : () => _act(
                    () => widget.repository.updateIntervention(
                      item.copyWith(
                        status: action,
                        postponedUntil:
                            action == EunoraInterventionStatus.postponed
                            ? DateTime.now().add(const Duration(minutes: 10))
                            : null,
                      ),
                    ),
                  ),
            child: Text(switch (action) {
              EunoraInterventionStatus.accepted => 'Aceptar sugerencia',
              EunoraInterventionStatus.postponed => 'Posponer 10 minutos',
              EunoraInterventionStatus.dismissed => 'Descartar',
              EunoraInterventionStatus.rejected => 'Rechazar sugerencia',
              _ => 'Continuar con uso intencional',
            }),
          ),
        const SizedBox(height: 12),
        const Text('Tu valoración'),
        Text(switch (item.feedbackRating) {
          'useful' => 'Guardada: fue útil',
          'not_useful' => 'Guardada: no fue útil',
          'incorrect' => 'Guardada: no correspondía',
          _ => 'Sin valoración guardada',
        }, key: const Key('intervention-feedback-state')),
        if (item.falsePositive)
          const Text('Marcada como detección incorrecta.'),
        for (final rating in ['useful', 'not_useful', 'incorrect'])
          TextButton(
            key: Key('intervention-feedback-$rating'),
            onPressed: busy || loading || pending || failed
                ? null
                : () => _act(
                    () => widget.repository.saveInterventionFeedback(
                      item.id,
                      rating,
                      rating == 'incorrect',
                    ),
                  ),
            child: Text(switch (rating) {
              'useful' => 'Me ayudó',
              'not_useful' => 'No me ayudó',
              _ => 'Esta detección no correspondía',
            }),
          ),
        if (item.history.isNotEmpty) ...[
          const Text('Historial de respuestas'),
          for (final event in item.history)
            Text(
              '${event.action.label} · ${event.at.toLocal()}${event.postponedUntil == null ? '' : ' · hasta ${event.postponedUntil!.toLocal()}'}',
            ),
        ],
      ],
    );
  }

  Future<void> _repeat() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.repository.updateIntervention(
        item.copyWith(status: EunoraInterventionStatus.accepted),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos actualizar la sugerencia.')),
        );
      }
    }
  }

  Future<void> _information() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFBFCFA),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Información utilizada',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Información considerada para contextualizar esta sugerencia:',
                style: TextStyle(fontSize: 11, color: muted),
              ),
              const SizedBox(height: 10),
              if (widget.repository.usesServerInterventions) ...[
                Text(item.reason),
                Text(
                  'Estrategia: ${item.strategyName} · versión ${item.strategyVersion}',
                ),
              ],
              for (final value in item.usedInformation)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: teal,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          value,
                          style: const TextStyle(fontSize: 12, color: ink),
                        ),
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
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _summary(),
                                  if (!loading &&
                                      !failed &&
                                      item.canRespondAt(DateTime.now()) &&
                                      widget.repository.contextSupport != null)
                                    ContextSupportCard(
                                      repository:
                                          widget.repository.contextSupport!,
                                      trigger: 'intervention',
                                      interventionId: item.id,
                                    ),
                                  const SizedBox(height: 10),
                                  _section(
                                    '¿Por qué apareció?',
                                    Icons.explore_outlined,
                                    Text(
                                      item.reason,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  _section(
                                    'Tu respuesta',
                                    Icons.chat_bubble_outline,
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _bullet(item.response),
                                        if (item.durationMinutes > 0)
                                          _bullet(
                                            'Completaste los '
                                            '${item.durationMinutes} minutos',
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0FBF8),
                                      border: Border.all(
                                        color: const Color(0xFFBFEBDD),
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.spa_outlined,
                                          color: teal,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Resultado',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: teal,
                                                ),
                                              ),
                                              Text(
                                                item.result,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: ink,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  InkWell(
                                    key: const ValueKey(
                                      'intervention_used_information',
                                    ),
                                    onTap: _information,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF7F5FF),
                                        border: Border.all(
                                          color: const Color(0xFFC8BFFF),
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.info_outline,
                                            color: purple,
                                          ),
                                          const SizedBox(width: 8),
                                          const Expanded(
                                            child: Text(
                                              'Ver qué información utilizó '
                                              'Eunora',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: ink,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right,
                                            color: purple,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  if (widget.repository.usesServerInterventions)
                                    _serverActions()
                                  else
                                    SizedBox(
                                      height: 48,
                                      child: FilledButton(
                                        key: const ValueKey(
                                          'intervention_repeat',
                                        ),
                                        onPressed: busy ? null : _repeat,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: purple,
                                          shape: const StadiumBorder(),
                                        ),
                                        child: busy
                                            ? const CircularProgressIndicator(
                                                color: Colors.white,
                                              )
                                            : const Text('Repetir actividad'),
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 48,
                                    child: OutlinedButton(
                                      key: const ValueKey(
                                        'intervention_back_to_list',
                                      ),
                                      onPressed: () => Navigator.pop(context),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFF574B96,
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFF574B96),
                                        ),
                                        shape: const StadiumBorder(),
                                      ),
                                      child: Text(
                                        widget
                                                .repository
                                                .usesServerInterventions
                                            ? 'Volver al historial'
                                            : 'Ver otra pausa',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tu valoración se guarda. El detector no cambia automáticamente por una respuesta.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: muted,
                                    ),
                                  ),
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
          key: const ValueKey('intervention_detail_back'),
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
                'Detalle de intervención',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Lo que ocurrió y cómo te ayudó.',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget _summary() {
    final occurredAt = item.occurredAt.toLocal();
    final time =
        '${occurredAt.hour.toString().padLeft(2, '0')}:'
        '${occurredAt.minute.toString().padLeft(2, '0')}';
    return Container(
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5FF),
        border: Border.all(color: const Color(0xFFC8BFFF)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: Color(0xFFEEE9FF),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/analitica/progress_intervention.png',
              width: 30,
              height: 30,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.spa_outlined, size: 29, color: purple),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: item.status == EunoraInterventionStatus.completed
                            ? const Color(0xFFDDF4EC)
                            : const Color(0xFFFFF0D4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(fontSize: 10, color: teal),
                      ),
                    ),
                    if (item.durationMinutes > 0)
                      Text(
                        '· ${item.durationMinutes} min',
                        style: TextStyle(fontSize: 10, color: muted),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${occurredAt.day}/${occurredAt.month} · $time',
                  style: TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, IconData icon, Widget child) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE4E9F0)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: teal),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
  Widget _bullet(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      children: [
        const Icon(Icons.check_circle_outline, size: 17, color: teal),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 11, color: ink)),
        ),
      ],
    ),
  );
}
