import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import '../../shared/widgets/eunora_bottom_nav.dart';
import 'agenda_editor_page.dart';
import 'agenda_models.dart';
import 'agenda_replan_page.dart';
import 'agenda_widgets.dart';

class EunoraAgendaPage extends StatefulWidget {
  const EunoraAgendaPage({super.key, this.onTabSelected, this.store});
  final ValueChanged<int>? onTabSelected;
  final AgendaSessionStore? store;

  @override
  State<EunoraAgendaPage> createState() => _EunoraAgendaPageState();
}

class _EunoraAgendaPageState extends State<EunoraAgendaPage> {
  bool scheduled = true;
  late final List<AgendaItem> _items;

  @override
  void initState() {
    super.initState();
    _items = (widget.store ?? AgendaSessionStore()).items;
  }

  List<AgendaItem> get _visible => _items
      .where((item) => scheduled ? item.time != null : item.time == null)
      .toList();

  void _selectTab(int index) {
    Navigator.pop(context);
    widget.onTabSelected?.call(index);
  }

  Future<void> _add({bool unexpected = false}) async {
    final item = await Navigator.push<AgendaItem>(
      context,
      MaterialPageRoute(
        builder: (_) => EunoraAgendaEditorPage(unexpected: unexpected),
      ),
    );
    if (!mounted || item == null) return;
    if (unexpected) {
      final replanned = await Navigator.push<AgendaItem>(
        context,
        MaterialPageRoute(
          builder: (_) => EunoraAgendaReplanPage(newItem: item, items: _items),
        ),
      );
      if (!mounted || replanned == null) return;
      setState(() => _items.add(replanned));
    } else {
      setState(() => _items.add(item));
    }
  }

  Future<void> _edit(AgendaItem item) async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(builder: (_) => EunoraAgendaEditorPage(initial: item)),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (result == 'delete') {
        _items.removeWhere((candidate) => candidate.id == item.id);
      } else if (result is AgendaItem) {
        final index = _items.indexWhere((candidate) => candidate.id == item.id);
        if (index >= 0) _items[index] = result;
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AgendaBackground(
        child: Column(
          children: [
            const AgendaHeader(
              title: 'Mi día',
              subtitle: 'Lunes, 19 de octubre',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (final day in const [
                          'Ayer\n18',
                          'Hoy\n19',
                          'Mañana\n20',
                        ])
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: day.startsWith('Hoy')
                                    ? EunoraTokens.purple600
                                    : Colors.white,
                                border: Border.all(color: EunoraTokens.border),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                day,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: day.startsWith('Hoy')
                                      ? Colors.white
                                      : EunoraTokens.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: EunoraTokens.border),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          _ViewTab(
                            label: 'Agenda',
                            selected: scheduled,
                            onTap: () => setState(() => scheduled = true),
                          ),
                          _ViewTab(
                            label: 'Sin horario',
                            selected: !scheduled,
                            onTap: () => setState(() => scheduled = false),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (scheduled) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: EunoraTokens.teal50,
                          border: Border.all(color: EunoraTokens.teal300),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lunes 19 de octubre',
                                    style: TextStyle(
                                      color: EunoraTokens.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    '4 actividades planificadas',
                                    style: TextStyle(
                                      color: EunoraTokens.muted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '25%',
                              style: TextStyle(
                                color: EunoraTokens.teal700,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Agenda de hoy',
                              style: TextStyle(
                                color: EunoraTokens.ink,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _add(),
                            icon: const Icon(Icons.add),
                            label: const Text('Agregar'),
                          ),
                        ],
                      ),
                    ] else ...[
                      const Text(
                        'Actividades sin horario',
                        style: TextStyle(
                          color: EunoraTokens.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Elige cuándo hacerlas o complétalas cuando tengas un momento.',
                        style: TextStyle(
                          color: EunoraTokens.muted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    ..._visible.map(
                      (item) => _AgendaItemCard(
                        item: item,
                        scheduled: scheduled,
                        onToggle: () {
                          final index = _items.indexWhere(
                            (candidate) => candidate.id == item.id,
                          );
                          setState(
                            () => _items[index] = item.copyWith(
                              completed: !item.completed,
                            ),
                          );
                        },
                        onEdit: () => _edit(item),
                      ),
                    ),
                    if (scheduled) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: EunoraTokens.blue100,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              '¿Se cruzó algo con tu agenda?',
                              style: TextStyle(
                                color: EunoraTokens.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Usa esta opción si una actividad nueva ocupa el horario de otra.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: EunoraTokens.muted,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 10),
                            AgendaPrimaryButton(
                              label: 'Reorganizar mi día',
                              onPressed: () => _add(unexpected: true),
                              color: EunoraTokens.blue500,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            EunoraBottomNav(
              selectedIndex: 0,
              onDestinationSelected: _selectTab,
            ),
          ],
        ),
      ),
    ),
  );
}

class _ViewTab extends StatelessWidget {
  const _ViewTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? EunoraTokens.purple600 : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : EunoraTokens.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class _AgendaItemCard extends StatelessWidget {
  const _AgendaItemCard({
    required this.item,
    required this.scheduled,
    required this.onToggle,
    required this.onEdit,
  });
  final AgendaItem item;
  final bool scheduled;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        if (scheduled)
          SizedBox(
            width: 46,
            child: Text(
              item.time?.format(context) ?? '',
              style: const TextStyle(
                color: EunoraTokens.textSecondary,
                fontSize: 10,
              ),
            ),
          ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: EunoraTokens.border),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Expanded(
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
                IconButton(
                  onPressed: onToggle,
                  icon: Icon(
                    item.completed
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: EunoraTokens.teal600,
                  ),
                ),
                if (scheduled)
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: EunoraTokens.muted,
                    ),
                  )
                else
                  OutlinedButton(
                    onPressed: onEdit,
                    child: const Text('Planificar'),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
