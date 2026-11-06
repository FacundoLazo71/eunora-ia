import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import '../analytics/domain/goals_data.dart';
import '../../shared/widgets/eunora_bottom_nav.dart';
import 'agenda_editor_page.dart';
import 'agenda_edit_page.dart';
import 'agenda_models.dart';
import 'agenda_replan_page.dart';
import 'agenda_widgets.dart';

// Recupera el ancho del viewport cuando los tests proporcionan un
// MediaQuery sin tamaño explícito.
double _agendaScreenWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width > 0) return width;
  final view = View.of(context);
  return view.physicalSize.width / view.devicePixelRatio;
}

/// 05.1 · Agenda · Mi día. Distribución basada en el frame Figma 82:10.
/// Los datos siguen viviendo en AgendaSessionStore: no se inventa persistencia.
class EunoraAgendaPage extends StatefulWidget {
  const EunoraAgendaPage({
    super.key,
    this.onTabSelected,
    this.store,
    this.goalsRepository,
  });

  final ValueChanged<int>? onTabSelected;
  final AgendaSessionStore? store;
  final GoalsRepository? goalsRepository;

  @override
  State<EunoraAgendaPage> createState() => _EunoraAgendaPageState();
}

class _EunoraAgendaPageState extends State<EunoraAgendaPage> {
  static const _ink = Color(0xFF26385A);
  static const _subtle = Color(0xFF667980);

  bool scheduled = true;
  late final List<AgendaItem> _items;
  late final AgendaSessionStore _store;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();

    _store = widget.store ?? AgendaSessionStore();
    _items = _store.items;
    _selectedDate = DateUtils.dateOnly(DateTime.now());
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
    });
  }

  Future<void> _chooseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 5),
      helpText: 'Selecciona un día',
      cancelText: 'Cancelar',
      confirmText: 'Ver día',
    );

    if (selected != null && mounted) {
      _selectDate(selected);
    }
  }

  static const _weekdays = <String>[
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static const _months = <String>[
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String _formatSelectedDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    final capitalizedWeekday =
        '${weekday[0].toUpperCase()}${weekday.substring(1)}';
    return '$capitalizedWeekday, ${date.day} de $month';
  }

  String get _agendaListTitle =>
      DateUtils.isSameDay(_selectedDate, DateTime.now())
      ? 'Agenda de hoy'
      : 'Agenda del día';

  DateTime _dateOf(AgendaItem item) =>
      DateUtils.dateOnly(item.scheduledDate ?? DateTime.now());

  List<AgendaItem> get _dayItems => _items
      .where((item) => DateUtils.isSameDay(_dateOf(item), _selectedDate))
      .toList();

  List<AgendaItem> get _visible =>
      _dayItems
          .where((item) => scheduled ? item.time != null : item.time == null)
          .toList()
        ..sort((a, b) {
          final aMinutes = a.time == null
              ? 24 * 60
              : a.time!.hour * 60 + a.time!.minute;
          final bMinutes = b.time == null
              ? 24 * 60
              : b.time!.hour * 60 + b.time!.minute;
          return aMinutes.compareTo(bMinutes);
        });

  int get _planned => _dayItems.where((item) => item.time != null).length;

  int get _done =>
      _dayItems.where((item) => item.time != null && item.completed).length;

  double get _progress => _planned == 0 ? 0 : _done / _planned;

  // El diseño de referencia es de 360 px. A 320 px evitamos que el
  // contenido de las tarjetas se comprima verticalmente: la lista ya es
  // desplazable, por lo que puede crecer sin desbordar los RenderFlex.
  bool get _narrowScreen => _agendaScreenWidth(context) < 340;

  void _selectTab(int index) {
    Navigator.pop(context);
    widget.onTabSelected?.call(index);
  }

  Future<void> _add({bool unexpected = false}) async {
    final item = await Navigator.push<AgendaItem>(
      context,
      MaterialPageRoute(
        builder: (_) => EunoraAgendaEditorPage(
          unexpected: unexpected,
          goalsRepository: widget.goalsRepository,
          selectedDate: _selectedDate,
        ),
      ),
    );
    if (!mounted || item == null) return;
    if (unexpected && _store.supportsLocalReplanning) {
      final replanned = await Navigator.push<AgendaItem>(
        context,
        MaterialPageRoute(
          builder: (_) => EunoraAgendaReplanPage(newItem: item, items: _items),
        ),
      );
      if (!mounted || replanned == null) return;
      await _save(() => _store.add(replanned));
    } else {
      await _save(() => _store.add(item));
    }
  }

  Future<void> _edit(AgendaItem item) async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(
        builder: (_) => EunoraAgendaEditPage(
          initial: item,
          goalsRepository: widget.goalsRepository,
        ),
      ),
    );
    if (!mounted || result == null) return;
    await _save(() async {
      if (result == 'delete') {
        await _store.remove(item.id);
      } else if (result is AgendaItem) {
        await _store.update(result);
      }
    });
  }

  Future<void> _toggle(AgendaItem item) =>
      _save(() => _store.toggleCompleted(item.id));

  Future<void> _save(Future<void> Function() operation) async {
    try {
      await operation();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No pudimos guardar el cambio. Intenta nuevamente.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AgendaBackground(
        flipHorizontally: true, // 05.1: ramas arriba a la derecha como Figma.
        child: Column(
          children: [
            AgendaHeader(
              title: 'Mi día',
              subtitle: _formatSelectedDate(_selectedDate),
              trailing: IconButton(
                key: const ValueKey('agenda_header_calendar'),
                tooltip: 'Seleccionar fecha',
                onPressed: _chooseDate,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: Image.asset(
                  'assets/images/enfoque/opcion_agenda.png',
                  width: 23,
                  height: 23,
                  color: EunoraTokens.purple600,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // En móviles compactos comprimimos solamente las separaciones,
                  // no las tarjetas ni la barra de navegación.
                  final compact = constraints.maxHeight < 650;
                  final shortGap = compact ? 5.0 : 12.0;
                  return SingleChildScrollView(
                    key: const ValueKey('agenda_scroll'),
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: _days(),
                        ),
                        SizedBox(height: compact ? 8 : 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: _tabs(),
                        ),
                        SizedBox(height: compact ? 6 : 14),
                        if (scheduled) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _summary(),
                          ),
                          SizedBox(height: shortGap),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _listHeader(),
                          ),
                        ] else ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Actividades sin horario',
                                  style: TextStyle(
                                    color: _ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Elige cuándo hacerlas o complétalas cuando tengas un momento.',
                                  style: TextStyle(
                                    color: _subtle,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: compact ? 3 : 6),
                        if (_visible.isEmpty)
                          _emptyState()
                        else
                          for (final item in _visible)
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                scheduled ? 19 : 18,
                                0,
                                18,
                                scheduled ? 5 : 8,
                              ),
                              child: scheduled
                                  ? _AgendaItemCard(
                                      key: ValueKey(
                                        'agenda_activity_${item.id}',
                                      ),
                                      item: item,
                                      scheduled: scheduled,
                                      onToggle: () => _toggle(item),
                                      onEdit: () => _edit(item),
                                    )
                                  : _AgendaFlexibleCard(
                                      key: ValueKey(
                                        'agenda_activity_${item.id}',
                                      ),
                                      item: item,
                                      onComplete: () => _toggle(item),
                                      onPlan: () => _edit(item),
                                    ),
                            ),
                        if (!scheduled && _visible.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 18),
                            child: _AgendaFlexibleNotice(),
                          ),
                          const SizedBox(height: 18),
                        ],
                        if (scheduled && _visible.isNotEmpty) ...[
                          SizedBox(height: compact ? 3 : 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: _replanNotice(
                              compact: compact && !_narrowScreen,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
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

  Widget _days() {
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    return SizedBox(
      height: _narrowScreen ? 56 : 48,
      child: Row(
        children: [
          _DayChip(
            label: 'Ayer',
            number: yesterday.day.toString(),
            selected: DateUtils.isSameDay(_selectedDate, yesterday),
            onTap: () => _selectDate(yesterday),
          ),
          const SizedBox(width: 8),
          _DayChip(
            label: 'Hoy',
            number: today.day.toString(),
            selected: DateUtils.isSameDay(_selectedDate, today),
            onTap: () => _selectDate(today),
          ),
          const SizedBox(width: 8),
          _DayChip(
            label: 'Mañana',
            number: tomorrow.day.toString(),
            selected: DateUtils.isSameDay(_selectedDate, tomorrow),
            onTap: () => _selectDate(tomorrow),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 76,
            child: TextButton(
              key: const ValueKey('agenda_week_picker'),
              onPressed: _chooseDate,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(76, 48),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              child: const Text(
                'Ver semana',
                textAlign: TextAlign.end,
                maxLines: 1,
                style: TextStyle(
                  color: EunoraTokens.purple600,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() => Container(
    height: _narrowScreen ? 54 : 48,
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
  );

  Widget _summary() => Container(
    key: const ValueKey('agenda_progress_card'),
    height: _narrowScreen ? 100 : 90,
    padding: const EdgeInsets.fromLTRB(15, 10, 15, 12),
    decoration: BoxDecoration(
      color: EunoraTokens.teal50,
      border: Border.all(color: EunoraTokens.teal300),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatSelectedDate(_selectedDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_planned actividades planificadas',
                      maxLines: 1,
                      style: const TextStyle(
                        color: EunoraTokens.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(_progress * 100).round()}%',
                    key: const ValueKey('agenda_progress_percentage'),
                    style: const TextStyle(
                      color: EunoraTokens.teal700,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),
                  const Text(
                    'completadas',
                    style: TextStyle(color: EunoraTokens.muted, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            key: const ValueKey('agenda_progress_bar'),
            value: _progress,
            minHeight: 6,
            backgroundColor: EunoraTokens.teal200,
            valueColor: const AlwaysStoppedAnimation<Color>(
              EunoraTokens.teal500,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _listHeader() => SizedBox(
    height: _narrowScreen ? 40 : 34,
    child: Row(
      children: [
        Expanded(
          child: Text(
            _agendaListTitle,
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          width: 90,
          height: 30,
          child: OutlinedButton.icon(
            key: const ValueKey('agenda_add'),
            onPressed: () => _add(),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Agregar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: EunoraTokens.purple500,
              backgroundColor: Colors.white,
              side: const BorderSide(color: EunoraTokens.border),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 7),
              minimumSize: const Size(90, 30),
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _emptyState() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
    child: Column(
      children: [
        Icon(
          scheduled ? Icons.event_available_outlined : Icons.spa_outlined,
          size: 34,
          color: EunoraTokens.purple400,
        ),
        const SizedBox(height: 10),
        Text(
          scheduled
              ? 'No tienes actividades con horario para este día'
              : 'No tienes actividades sin horario para este día',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Cuando agregues una actividad, aparecerá aquí.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _subtle, fontSize: 11),
        ),
        if (!scheduled) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('agenda_empty_add'),
            onPressed: () => _add(),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Agregar actividad'),
            style: OutlinedButton.styleFrom(
              foregroundColor: EunoraTokens.purple600,
              side: const BorderSide(color: EunoraTokens.border),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _replanNotice({bool compact = false}) => Container(
    key: const ValueKey('agenda_replan_notice'),
    height: compact ? 100 : 120,
    decoration: BoxDecoration(
      color: EunoraTokens.blue100,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Stack(
      children: [
        Positioned(
          top: compact ? 7 : 12,
          left: 8,
          right: 8,
          child: Text(
            '¿Se cruzó algo con tu agenda?',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              color: Color(0xFF102A31),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Positioned(
          top: compact ? 26 : 35,
          left: 10,
          child: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFD8E8FF),
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/enfoque/sugerencia_agenda.png',
                  width: 39,
                  height: 39,
                  color: EunoraTokens.blue700,
                  fit: BoxFit.contain,
                ),
                const Positioned(
                  right: 2,
                  bottom: 1,
                  child: Icon(
                    Icons.autorenew_rounded,
                    size: 18,
                    color: EunoraTokens.blue700,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: compact ? 30 : 38,
          left: 79,
          right: 12,
          child: Text(
            'Usa esta opción cuando una actividad nueva ocupe el horario de otra. Se ajustará solo lo necesario.',
            maxLines: compact ? 2 : 3,
            style: const TextStyle(color: _subtle, fontSize: 10, height: 1.15),
          ),
        ),
        Positioned(
          bottom: compact ? 7 : 9,
          left: 79,
          right: 20,
          height: 33,
          child: FilledButton(
            key: const ValueKey('agenda_replan'),
            onPressed: () => _add(unexpected: true),
            style: FilledButton.styleFrom(
              backgroundColor: EunoraTokens.blue500,
              padding: EdgeInsets.zero,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Reorganizar mi día',
              maxLines: 1,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    ),
  );
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.number,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final String number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: selected ? const Color(0xFF8A78C7) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: selected
            ? BorderSide.none
            : BorderSide(color: EunoraTokens.border),
      ),
      child: InkWell(
        key: ValueKey('agenda_day_$label'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: _agendaScreenWidth(context) < 340 ? 56 : 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? Colors.white : EunoraTokens.muted,
                ),
              ),
              Text(
                number,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : _EunoraAgendaPageState._ink,
                ),
              ),
            ],
          ),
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
      key: ValueKey('agenda_tab_${selected ? 'selected_$label' : label}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF7D63C2) : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : _EunoraAgendaPageState._subtle,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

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
