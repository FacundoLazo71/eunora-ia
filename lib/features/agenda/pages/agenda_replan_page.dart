import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../domain/agenda_item.dart';
import '../widgets/agenda_shared_widgets.dart';
import 'agenda_preview_page.dart';

part '../widgets/agenda_replan_page_widgets.dart';

class EunoraAgendaReplanPage extends StatefulWidget {
  const EunoraAgendaReplanPage({
    super.key,
    required this.newItem,
    required this.items,
  });

  final AgendaItem newItem;
  final List<AgendaItem> items;

  @override
  State<EunoraAgendaReplanPage> createState() => _EunoraAgendaReplanPageState();
}

class _EunoraAgendaReplanPageState extends State<EunoraAgendaReplanPage> {
  bool automatic = true;
  TimeOfDay manualTime = const TimeOfDay(hour: 14, minute: 0);

  void _preview() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => EunoraAgendaPreviewPage(
          newItem: widget.newItem,
          items: widget.items,
          projectTime: automatic
              ? const TimeOfDay(hour: 14, minute: 0)
              : manualTime,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AgendaBackground(
        child: Column(
          children: [
            const AgendaHeader(
              title: 'Ajustemos tu agenda',
              subtitle: 'Elige cómo acomodar tu día para darle espacio.',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ConflictCard(
                      color: EunoraTokens.coral50,
                      border: EunoraTokens.coral300,
                      icon: Icons.calendar_month_outlined,
                      title: widget.newItem.title,
                      subtitle:
                          '${widget.newItem.time?.format(context) ?? '09:00'} · Actividad nueva',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Se cruza con:',
                        style: TextStyle(
                          color: EunoraTokens.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const _ConflictCard(
                      color: EunoraTokens.amber50,
                      border: EunoraTokens.amber300,
                      icon: Icons.list_alt_outlined,
                      title: 'Trabajo proyecto',
                      subtitle: '09:00–10:00',
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '¿Cómo quieres reorganizar tu día?',
                      style: TextStyle(
                        color: EunoraTokens.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ReplanOption(
                      selected: automatic,
                      icon: Icons.auto_awesome,
                      title: 'Organizar automáticamente',
                      subtitle: 'Eunora moverá Estudiar al siguiente horario disponible.',
                      onTap: () => setState(() => automatic = true),
                    ),
                    const SizedBox(height: 12),
                    _ReplanOption(
                      selected: !automatic,
                      icon: Icons.calendar_month_outlined,
                      title: 'Elegir otro horario',
                      subtitle:
                          'Selecciona cuándo continuar con “Trabajo proyecto”.',
                      onTap: _chooseManualTime,
                    ),
                    if (!automatic)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Nuevo horario: ${manualTime.format(context)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: EunoraTokens.purple700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 70),
                    AgendaPrimaryButton(
                      label: 'Continuar',
                      onPressed: _preview,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _chooseManualTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: manualTime,
      helpText: 'Nuevo horario para Trabajo proyecto',
    );
    if (selected != null && mounted) {
      setState(() {
        automatic = false;
        manualTime = selected;
      });
    }
  }
}
