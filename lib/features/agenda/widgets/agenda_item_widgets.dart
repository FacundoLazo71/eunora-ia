part of '../pages/agenda_page.dart';

class _AgendaItemCard extends StatelessWidget {
  const _AgendaItemCard({
    super.key,
    required this.item,
    required this.scheduled,
    required this.onToggle,
    required this.onEdit,
  });

  final AgendaItem item;
  final bool scheduled;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  static Color _categoryColor(AgendaActivityKind kind) => switch (kind) {
    AgendaActivityKind.personal => EunoraTokens.pink400,
    AgendaActivityKind.study => EunoraTokens.blue400,
    AgendaActivityKind.wellbeing => EunoraTokens.purple500,
    AgendaActivityKind.work => EunoraTokens.amber400,
  };

  String _formattedTime(TimeOfDay? value) {
    if (value == null) return '';
    final hours = value.hour.toString().padLeft(2, '0');
    final minutes = value.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _agendaScreenWidth(context) < 340 ? 56 : 48,
    child: Row(
      children: [
        if (scheduled)
          SizedBox(
            width: 46,
            child: Text(
              _formattedTime(item.time),
              style: const TextStyle(
                color: _EunoraAgendaPageState._subtle,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: EunoraTokens.border),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                Container(
                  key: ValueKey('agenda_category_${item.id}'),
                  width: 4,
                  height: _agendaScreenWidth(context) < 340 ? 56 : 48,
                  color: _categoryColor(item.kind),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF102A31),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _EunoraAgendaPageState._subtle,
                          fontSize: 10,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 32,
                  child: IconButton(
                    key: ValueKey('agenda_toggle_${item.id}'),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 44,
                    ),
                    tooltip: item.completed
                        ? 'Marcar pendiente'
                        : 'Completar actividad',
                    onPressed: onToggle,
                    icon: Icon(
                      item.completed
                          ? Icons.check_circle_outline_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: EunoraTokens.teal700,
                      size: 21,
                    ),
                  ),
                ),
                if (scheduled)
                  SizedBox(
                    width: 32,
                    child: IconButton(
                      key: ValueKey('agenda_edit_${item.id}'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 30,
                        minHeight: 44,
                      ),
                      tooltip: 'Editar actividad',
                      onPressed: onEdit,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: EunoraTokens.muted,
                      ),
                    ),
                  )
                else
                  TextButton(
                    onPressed: onEdit,
                    style: TextButton.styleFrom(
                      foregroundColor: EunoraTokens.purple600,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(64, 40),
                    ),
                    child: const Text(
                      'Planificar',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                const SizedBox(width: 3),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// 05.2: tarjeta de actividades flexibles basada en el frame Figma 120:356.
/// Se diferencia de la tarjeta con horario porque presenta dos acciones
/// independientes y el icono identificador a la izquierda.
class _AgendaFlexibleCard extends StatelessWidget {
  const _AgendaFlexibleCard({
    super.key,
    required this.item,
    required this.onComplete,
    required this.onPlan,
  });

  final AgendaItem item;
  final VoidCallback onComplete;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final isHabit = item.subtitle.toLowerCase().contains('hábito');
    final accent = isHabit ? const Color(0xFF176B66) : const Color(0xFFAC6285);
    final background = isHabit
        ? const Color(0xFFDCF4ED)
        : const Color(0xFFFCEAF5);
    final narrow = _agendaScreenWidth(context) < 340;
    return Container(
      key: ValueKey('agenda_flexible_${item.id}'),
      constraints: BoxConstraints(minHeight: narrow ? 90 : 82),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: EunoraTokens.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            key: ValueKey('agenda_flexible_icon_${item.id}'),
            width: narrow ? 39 : 44,
            height: narrow ? 39 : 44,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: isHabit
                ? Image.asset(
                    'assets/images/inicio/indicador_habitos.png',
                    width: 34,
                    height: 34,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Icon(Icons.autorenew, color: accent),
                  )
                : Icon(
                    Icons.assignment_turned_in_outlined,
                    color: accent,
                    size: 28,
                  ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF26385A),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF7C879A),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: narrow ? 82 : 92,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 28,
                  width: double.infinity,
                  child: TextButton(
                    key: ValueKey('agenda_plan_${item.id}'),
                    onPressed: onPlan,
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFE7F0FC),
                      foregroundColor: const Color(0xFF2E446B),
                      padding: EdgeInsets.zero,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Planificar',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 28,
                  width: double.infinity,
                  child: OutlinedButton(
                    key: ValueKey('agenda_complete_${item.id}'),
                    onPressed: onComplete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF8A78C7),
                      side: const BorderSide(color: Color(0xFFD5C9F6)),
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      shape: const StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.completed
                              ? Icons.check_circle
                              : Icons.check_circle_outline,
                          size: 17,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            item.completed ? 'Deshacer' : 'Completar',
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Aviso informativo debajo de las actividades sin horario (Figma 05.2).
class _AgendaFlexibleNotice extends StatelessWidget {
  const _AgendaFlexibleNotice();

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('agenda_flexible_notice'),
    height: 80,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xFFD6EAFB),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Stack(
      children: [
        Positioned(
          left: -48,
          bottom: -50,
          width: 170,
          height: 150,
          child: Opacity(
            opacity: .24,
            child: Image.asset(
              'assets/images/onboarding/profile_background.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          right: -35,
          top: -45,
          width: 150,
          height: 155,
          child: Opacity(
            opacity: .30,
            child: Image.asset(
              'assets/images/onboarding/profile_background.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const Align(
          alignment: Alignment.center,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No todo necesita un horario',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF26385A),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Hazlo cuando tengas un momento',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF26385A), fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
