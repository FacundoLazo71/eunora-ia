import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../../../core/theme/eunora_typography.dart';
import '../domain/agenda_item.dart';
import '../domain/contextual_agenda_plan.dart';
import '../widgets/agenda_shared_widgets.dart';

part '../widgets/agenda_preview_page_widgets.dart';

class EunoraAgendaPreviewPage extends StatelessWidget {
  const EunoraAgendaPreviewPage({super.key, required this.plan});
  final ContextualAgendaPlan plan;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF9),
    body: AgendaBackground(child: SafeArea(child: Column(children: [
      const AgendaHeader(title: 'Cambios propuestos', subtitle: 'Tu agenda solo cambia si aceptas.'),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 16), children: [
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
          color: EunoraTokens.purple50, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: EunoraTokens.purple300)),
          child: Row(children: [const Icon(Icons.auto_awesome, color: EunoraTokens.purple600), const SizedBox(width: 10),
            Expanded(child: Text('${plan.changedCount} ajustes · ${plan.pauseCount} pausas',
              style: EunoraTypography.cardTitleStyle.copyWith(color: EunoraTokens.ink))) ])),
        if (plan.before.any((i) => !i.completed && i.id.startsWith('pause-replan-') && !plan.after.any((j) => j.id == i.id)))
          const Padding(padding: EdgeInsets.only(top: 8), child: Text('Se ajustan las pausas anteriores.')),
        const SizedBox(height: 14),
        Text('Tu nueva agenda', style: EunoraTypography.sectionTitleStyle.copyWith(color: EunoraTokens.ink)),
        const SizedBox(height: 8),
        for (final item in plan.after.where((i) => i.time != null || plan.reasons.containsKey(i.id)))
          _PreviewRow(item: item, before: plan.before.where((i) => i.id == item.id).firstOrNull,
            reason: plan.reasons[item.id]),
        if (plan.after.any((i) => i.time == null && !plan.reasons.containsKey(i.id)))
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Tus otras actividades sin horario se mantienen.')),
        const SizedBox(height: 12),
        ExpansionTile(title: Text('Ver agenda anterior', style: EunoraTypography.cardTitleStyle),
          children: [for (final item in plan.before.where((i) => i.time != null)) _PreviewRow(item: item)]),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(18, 6, 18, 12), child: Column(children: [
        if (plan.canApply) AgendaPrimaryButton(label: 'Aplicar cambios', onPressed: () => Navigator.pop(context, plan)),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Volver a la propuesta')),
      ])),
    ]))));
}
