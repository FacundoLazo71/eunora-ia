import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import 'agenda_models.dart';
import 'agenda_widgets.dart';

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

class EunoraAgendaPreviewPage extends StatelessWidget {
  const EunoraAgendaPreviewPage({
    super.key,
    required this.newItem,
    required this.items,
    required this.projectTime,
  });
  final AgendaItem newItem;
  final List<AgendaItem> items;
  final TimeOfDay projectTime;

  List<AgendaItem> get _itemsForSelectedDate {
    final selectedDate = DateUtils.dateOnly(
      newItem.scheduledDate ?? DateTime.now(),
    );
    return items.where((item) {
      final itemDate = DateUtils.dateOnly(item.scheduledDate ?? DateTime.now());
      return DateUtils.isSameDay(itemDate, selectedDate);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final selectedDayItems = _itemsForSelectedDate;
    final existingProject = selectedDayItems.where(
      (item) => item.id == 'project',
    );
    final project = existingProject.isEmpty ? null : existingProject.first;

    final preview =
        <AgendaItem>[
          newItem.copyWith(time: const TimeOfDay(hour: 9, minute: 0)),
          ...selectedDayItems.where((item) => item.title != 'Trabajo proyecto'),
          AgendaItem(
            id: 'replanned-project',
            title: 'Trabajo proyecto',
            subtitle: 'Estudio',
            kind: AgendaActivityKind.study,
            time: projectTime,
            scheduledDate: newItem.scheduledDate,
          ),
        ]..sort((a, b) {
          final at = a.time == null ? 9999 : a.time!.hour * 60 + a.time!.minute;
          final bt = b.time == null ? 9999 : b.time!.hour * 60 + b.time!.minute;
          return at.compareTo(bt);
        });

    return Scaffold(
      body: SafeArea(
        child: AgendaBackground(
          child: Column(
            children: [
              const AgendaHeader(
                title: 'Así quedaría tu día',
                subtitle: 'Revisa los cambios antes de aplicarlos.',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  child: Column(
                    children: [
                      ...preview.map((item) => _PreviewRow(item: item)),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: EunoraTokens.purple100,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: EunoraTokens.purple700,
                            ),
                            SizedBox(width: 12),
                            Text(
                              '1 actividad nueva · 1 actividad reorganizada',
                              style: TextStyle(
                                color: EunoraTokens.ink,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 38),
                      AgendaPrimaryButton(
                        label: 'Aplicar cambios',
                        onPressed: () {
                          if (project != null) {
                            final projectIndex = items.indexWhere(
                              (item) => item.id == project.id,
                            );
                            if (projectIndex >= 0) {
                              items[projectIndex] = items[projectIndex]
                                  .copyWith(time: projectTime);
                            }
                          }
                          Navigator.pop(context);
                          Navigator.pop(context, newItem);
                        },
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Editar propuesta'),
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
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.item});
  final AgendaItem item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(
            item.time?.format(context) ?? '',
            style: const TextStyle(
              color: EunoraTokens.textSecondary,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: EunoraTokens.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Color(0xFF102A31),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: EunoraTokens.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({
    required this.color,
    required this.border,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final Color color;
  final Color border;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(icon, color: EunoraTokens.coral600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: EunoraTokens.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: EunoraTokens.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ReplanOption extends StatelessWidget {
  const _ReplanOption({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? EunoraTokens.purple50 : Colors.white,
        border: Border.all(
          color: selected ? EunoraTokens.purple300 : EunoraTokens.border,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: selected
                ? EunoraTokens.purple200
                : EunoraTokens.neutral200,
            child: Icon(
              icon,
              color: selected ? EunoraTokens.purple700 : EunoraTokens.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: EunoraTokens.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: EunoraTokens.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: selected ? EunoraTokens.purple500 : EunoraTokens.neutral400,
          ),
        ],
      ),
    ),
  );
}
