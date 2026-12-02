import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../../../core/theme/eunora_typography.dart';
import '../domain/agenda_item.dart';
import '../domain/agenda_overload.dart';
import '../domain/contextual_agenda_plan.dart';
import '../widgets/agenda_shared_widgets.dart';
import 'agenda_preview_page.dart';

part '../widgets/agenda_replan_page_widgets.dart';

class EunoraAgendaReplanPage extends StatefulWidget {
  const EunoraAgendaReplanPage({super.key, this.newItem, required this.items,
    required this.day, required this.planContext, this.overload});
  final AgendaItem? newItem;
  final List<AgendaItem> items;
  final DateTime day;
  final AgendaPlanContext planContext;
  final AgendaOverload? overload;

  @override
  State<EunoraAgendaReplanPage> createState() => _EunoraAgendaReplanPageState();
}

class _EunoraAgendaReplanPageState extends State<EunoraAgendaReplanPage> {
  AgendaItem? _unexpected;
  @override
  void initState() { super.initState(); _unexpected = widget.newItem; }

  Future<void> _chooseTime() async {
    final item = _unexpected;
    if (item == null) return;
    final chosen = await showTimePicker(context: context,
      initialTime: item.time ?? const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Horario del imprevisto');
    if (chosen != null && mounted) setState(() => _unexpected = item.copyWith(time: chosen));
  }

  Future<void> _preview(ContextualAgendaPlan plan) async {
    if (!plan.canApply) return;
    final result = await Navigator.push<ContextualAgendaPlan>(context,
      MaterialPageRoute(builder: (_) => EunoraAgendaPreviewPage(plan: plan)));
    if (result != null && mounted) Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.planContext;
    final plan = ContextualAgendaPlanner.propose(items: widget.items,
      day: widget.day, context: info, unexpected: _unexpected);
    final pending = plan.after.where((i) => i.time == null && plan.reasons.containsKey(i.id)).length;
    return Scaffold(backgroundColor: const Color(0xFFF7FAF9),
      body: AgendaBackground(child: SafeArea(child: Column(children: [
        const AgendaHeader(title: 'Reorganizar mi día', subtitle: 'Un plan que se adapte a ti.'),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 24), children: [
          if (_unexpected != null) ...[
            _ConflictCard(color: EunoraTokens.blue100, border: EunoraTokens.border,
              iconPath: 'assets/icons/navigation/calendar.png', title: _unexpected!.title,
              subtitle: '${_unexpected!.time?.format(context) ?? 'Sin horario'} · ${ContextualAgendaPlanner.duration(_unexpected!)} min'),
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _chooseTime, child: const Text('Cambiar horario'))),
          ],
          if (widget.overload != null) ...[
            _ReplanSection(title: 'Tu carga del día', children: [
              _ContextLine(icon: Icons.event_busy_outlined, text: widget.overload!.reason),
              _ContextLine(icon: Icons.schedule, text: '${AgendaOverload.formatMinutes(widget.overload!.requiredMinutes)} de carga · ${AgendaOverload.formatMinutes(widget.overload!.availableMinutes)} disponibles (08:00–20:00)'),
              for (final item in widget.overload!.affected.take(3))
                _ContextLine(icon: Icons.event_note_outlined, text: '${item.title} · ${AgendaOverload.formatMinutes(ContextualAgendaPlanner.duration(item))}'),
            ]),
            const SizedBox(height: 14),
          ],
          _ReplanSection(title: 'Tu contexto', children: [
            if (info.intention != null) _ContextLine(icon: Icons.flag_outlined, text: info.intention!),
            if (info.energy != null) _ContextLine(icon: Icons.bolt_outlined, text: 'Energía: ${const ['','Muy baja','Baja','Media','Alta','Muy alta'][info.energy!.clamp(1,5).toInt()]}'),
            if (info.sleepMinutes != null) _ContextLine(icon: Icons.bedtime_outlined,
              text: 'Sueño: ${info.sleepMinutes! ~/ 60} h ${info.sleepMinutes! % 60} min'
                '${info.sleepAverageMinutes == null ? '' : ' · Habitual: ${info.sleepAverageMinutes! ~/ 60} h ${info.sleepAverageMinutes! % 60} min'}'),
            if (info.focusHour != null) _ContextLine(icon: Icons.schedule, text: 'Mejor horario de enfoque: ${TimeOfDay(hour: info.focusHour!, minute: 0).format(context)}'),
            _ContextLine(icon: Icons.event_available_outlined, text: '${plan.before.where((i) => i.time != null && !i.completed).length} actividades por realizar'),
          ]),
          const SizedBox(height: 14),
          _ReplanSection(title: 'Propuesta de Eunora', children: [
            if (!plan.canApply) _ContextLine(icon: Icons.info_outline, text: plan.conflict!),
            if (plan.canApply) ...[
              const _ContextLine(icon: Icons.check_circle_outline, text: 'Conservar tus compromisos fijos'),
              if (plan.changedCount > 0) _ContextLine(icon: Icons.auto_awesome, text: 'Ajustar ${plan.changedCount} ${plan.changedCount == 1 ? 'actividad' : 'actividades'} según tus prioridades'),
              if (plan.pauseCount > 0) _ContextLine(icon: Icons.spa_outlined, text: '${plan.pauseCount} ${plan.pauseCount == 1 ? 'pausa' : 'pausas'} de ${info.breakMinutes} min'),
              if (info.needsRest && plan.pauseCount > 0) const _ContextLine(icon: Icons.favorite_border, text: 'Bloques más ligeros cuando sea posible'),
              if (pending > 0) _ContextLine(icon: Icons.event_busy_outlined, text: '$pending sin espacio: pasan a actividades sin horario'),
              if (plan.changedCount == 0 && plan.pauseCount == 0 && _unexpected == null) const _ContextLine(icon: Icons.check, text: 'Tu planificación no necesita cambios'),
            ],
          ]),
          const SizedBox(height: 24),
          if (plan.canApply) AgendaPrimaryButton(label: 'Ver cambios', onPressed: () => _preview(plan)),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Ahora no')),
        ])),
      ]))));
  }
}
