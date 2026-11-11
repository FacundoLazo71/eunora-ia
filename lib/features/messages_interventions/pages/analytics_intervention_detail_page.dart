import 'package:flutter/material.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../domain/messages_interventions.dart';

/// Figma 03.15 · Estadísticas · Detalle de intervención.
class EunoraAnalyticsInterventionDetailPage extends StatefulWidget {
  const EunoraAnalyticsInterventionDetailPage({
    super.key,
    required this.intervention,
    required this.repository,
    required this.onTabSelected,
  });
  final EunoraIntervention intervention;
  final MessagesInterventionsRepository repository;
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
  TextStyle _text(
    double fontSize, {
    FontWeight weight = FontWeight.w400,
    Color color = ink,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: fontSize,
    fontWeight: weight,
    color: color,
    height: 1.3,
  );

  bool busy = false;
  EunoraIntervention get item => widget.intervention;
  String get status => switch (item.status) {
    EunoraInterventionStatus.pending => 'Pendiente',
    EunoraInterventionStatus.completed => 'Realizada',
    EunoraInterventionStatus.accepted => 'Aceptada',
    EunoraInterventionStatus.postponed => 'Pospuesta',
    EunoraInterventionStatus.rejected => 'Descartada',
  };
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
      backgroundColor: const Color(0xFFF7FAF9),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Información utilizada',
                style: _text(20, weight: FontWeight.w600, color: ink),
              ),
              const SizedBox(height: 8),
              Text(
                'Información considerada para contextualizar esta sugerencia:',
                style: _text(14, color: muted),
              ),
              const SizedBox(height: 10),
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
                        child: Text(value, style: _text(14, color: ink)),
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
    const bg = Color(0xFFF7FAF9);
    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.20,
                child: Image.asset(
                  'assets/images/backgrounds/02_botanical_background_analytic.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.55, 0.85, 1.0],
                    colors: [
                      Color(0x1AF7FAF9),
                      Color(0x00F7FAF9),
                      Color(0xD9F7FAF9),
                      Color(0xFFF7FAF9),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Column(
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
                                  const SizedBox(height: 10),

                                  _section(
                                    '¿Por qué apareció?',
                                    Text(
                                      item.reason,
                                      style: _text(14, color: muted),
                                    ),
                                    iconAsset:
                                        'assets/icons/features/compass.png',
                                  ),
                                  const SizedBox(height: 10),
                                  _section(
                                    'Tu respuesta',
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
                                        Image.asset(
                                          'assets/icons/decorative/leaves.png',
                                          width: 22,
                                          height: 22,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.spa_outlined,
                                            color: teal,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Resultado',
                                                style: _text(14, color: teal),
                                              ),
                                              Text(
                                                item.result,
                                                style: _text(
                                                  16,
                                                  weight: FontWeight.w600,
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
                                          Expanded(
                                            child: Text(
                                              'Ver qué información utilizó '
                                              'Eunora',
                                              style: _text(14, color: ink),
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
                                          : Text('Repetir actividad'),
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
                                      child: Text('Ver otra pausa'),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tus respuestas ayudan a personalizar '
                                    'futuras sugerencias.',
                                    textAlign: TextAlign.center,
                                    style: _text(12, color: muted),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
        ],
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
              Text(
                'Detalle de intervención',
                style: _text(20, weight: FontWeight.w600, color: ink),
              ),
              const SizedBox(height: 3),
              Text(
                'Lo que ocurrió y cómo te ayudó.',
                style: _text(14, color: muted),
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
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFEEE9FF),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              item.iconAsset,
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
                  style: _text(16, weight: FontWeight.w600, color: ink),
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
                      child: Text(status, style: _text(12, color: teal)),
                    ),
                    if (item.durationMinutes > 0)
                      Text(
                        '· ${item.durationMinutes} min',
                        style: _text(12, color: muted),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${occurredAt.day}/${occurredAt.month} · $time',
                  style: _text(12, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, Widget child, {String? iconAsset}) => Container(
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
            if (iconAsset != null) ...[
              Image.asset(
                iconAsset,
                width: 20,
                height: 20,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.explore_outlined, size: 20, color: teal),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title,
                style: _text(16, weight: FontWeight.w600, color: ink),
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
          child: Text(text, style: _text(14, color: ink)),
        ),
      ],
    ),
  );
}
