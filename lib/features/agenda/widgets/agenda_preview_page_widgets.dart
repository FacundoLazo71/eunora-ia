part of '../pages/agenda_preview_page.dart';

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.item, this.before, this.reason});
  final AgendaItem item;
  final AgendaItem? before;
  final String? reason;

  static Color _categoryColor(AgendaActivityKind kind) => switch (kind) {
    AgendaActivityKind.personal => EunoraTokens.pink400,
    AgendaActivityKind.study => EunoraTokens.blue400,
    AgendaActivityKind.wellbeing => EunoraTokens.teal500,
    AgendaActivityKind.work => EunoraTokens.amber400,
  };
  String _time(TimeOfDay? time) => time == null ? 'Sin horario' :
    '${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}';

  @override
  Widget build(BuildContext context) {
    final changed = before != null && (before!.time != item.time || before!.durationMinutes != item.durationMinutes);
    final pause = item.id.startsWith('pause-replan-');
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Container(
      decoration: BoxDecoration(color: pause ? EunoraTokens.teal50 : Colors.white,
        border: Border.all(color: reason != null ? EunoraTokens.purple300 : EunoraTokens.border),
        borderRadius: BorderRadius.circular(12)),
      child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(width: 4, decoration: BoxDecoration(color: _categoryColor(item.kind),
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)))),
        Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(item.title, style: EunoraTypography.cardTitleStyle.copyWith(color: EunoraTokens.ink))),
            if (item.completed) const Icon(Icons.check_circle_outline, color: EunoraTokens.teal600, size: 18)]),
          const SizedBox(height: 4),
          if (changed) Text('Antes: ${_time(before!.time)} · ${ContextualAgendaPlanner.duration(before!)} min',
            style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.muted)),
          Text('${changed ? 'Ahora: ' : ''}${_time(item.time)} · ${ContextualAgendaPlanner.duration(item)} min',
            style: EunoraTypography.bodyStyle.copyWith(color: EunoraTokens.ink)),
          if (reason != null) Padding(padding: const EdgeInsets.only(top: 5), child: Text(reason!,
            style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.teal700))),
        ]))),
      ])),
    ));
  }
}
