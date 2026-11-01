import 'package:flutter/material.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'habits/domain/habit.dart';
import 'habits/domain/habit_repository.dart';
import 'domain/goals_data.dart';
import 'agregar_habito_page.dart';

/// Figma 03.10 · Estadísticas · Mis hábitos (360 × 800 de referencia).
/// La pantalla recibe los datos mediante HabitRepository; no contiene métricas fijas.
class EunoraMisHabitosPage extends StatefulWidget {
  const EunoraMisHabitosPage({
    super.key,
    required this.repository,
    required this.onTabSelected,
    this.goalsRepository,
    this.onBack,
  });

  final HabitRepository repository;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onBack;
  final GoalsRepository? goalsRepository;

  @override
  State<EunoraMisHabitosPage> createState() => _EunoraMisHabitosPageState();
}

class _EunoraMisHabitosPageState extends State<EunoraMisHabitosPage> {
  static const _bg = Color(0xFFFBFCFA);
  static const _ink = Color(0xFF26385A);
  static const _muted = Color(0xFF7C879A);
  static const _teal = Color(0xFF176B66);
  static const _border = Color(0xFFE4E9F0);
  static const _purple = Color(0xFF7C63C2);
  static const _pink = Color(0xFFD66EAB);
  static const _blue = Color(0xFF5F92DA);

  List<Habit> _habits = const [];
  bool _loading = true;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant EunoraMisHabitosPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final habits = await widget.repository.loadHabits();
      if (!mounted || request != _request) return;
      setState(() {
        _habits = habits;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  DateTime get _today => habitDay(DateTime.now());
  List<Habit> get _active => _habits.where((h) => h.active).toList();
  List<Habit> get _todayHabits => _active.where((habit) {
    if (habit.frequency == HabitFrequency.daily) return true;
    if (habit.frequency == HabitFrequency.specificDays) {
      return habit.scheduledDays.contains(_today.weekday);
    }
    return false;
  }).toList();

  List<Habit> get _flexibleHabits => _active
      .where((habit) => habit.frequency == HabitFrequency.timesPerWeek)
      .toList();

  Future<void> _toggle(Habit habit) async {
    final next = !habit.isCompletedOn(_today);
    await widget.repository.setCompleted(
      habitId: habit.id,
      date: _today,
      completed: next,
    );
    await _load();
  }

  Future<void> _openCreateHabit() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EunoraAgregarHabitoPage(
          habitRepository: widget.repository,
          goalsRepository: widget.goalsRepository,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );

    if (!mounted || result != true) return;

    await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: _bg),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: .20,
                        child: Image.asset(
                          'assets/images/analitica/hojas.png',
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
                        child: _loading
                            ? const Center(
                                child: CircularProgressIndicator(color: _teal),
                              )
                            : _failed
                            ? _state(
                                'No pudimos cargar tus hábitos.',
                                'Reintentar',
                                _load,
                              )
                            : _habits.isEmpty
                            ? _emptyState()
                            : SingleChildScrollView(
                                key: const ValueKey('habits_scroll'),
                                physics: const ClampingScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(
                                  18,
                                  0,
                                  18,
                                  constraints.maxHeight < 740 ? 8 : 14,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _weeklyCard(),
                                    const SizedBox(height: 22),
                                    _sectionTitle(
                                      'Hábitos de hoy',
                                      action: 'Ver todos',
                                      onAction: () => _showAll(),
                                    ),
                                    const SizedBox(height: 10),
                                    if (_todayHabits.isEmpty)
                                      _inlineEmpty(
                                        'No tienes hábitos programados para hoy.',
                                      )
                                    else
                                      for (final habit in _todayHabits) ...[
                                        _habitCard(habit),
                                        const SizedBox(height: 8),
                                      ],
                                    if (_flexibleHabits.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      _sectionTitle('Flexibles'),
                                      const SizedBox(height: 10),
                                      for (final habit in _flexibleHabits) ...[
                                        _habitCard(habit),
                                        const SizedBox(height: 8),
                                      ],
                                    ],
                                    const SizedBox(height: 8),
                                    _addButton(),
                                    const SizedBox(height: 8),
                                    _encouragement(),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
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

  Widget _header() => SizedBox(
    height: 88,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const ValueKey('habits_back'),
            onTap: widget.onBack ?? () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(20),
            child: const SizedBox(
              width: 28,
              height: 28,
              child: Icon(Icons.arrow_back, size: 22, color: _ink),
            ),
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mis hábitos',
                  style: _text(
                    16,
                    FontWeight.w600,
                    color: const Color(0xFF102A31),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Pequeñas acciones que te ayudan a avanzar.',
                  style: _text(12, FontWeight.w400, color: _muted),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _weeklyCard() {
    final planned = _todayHabits;
    final total = planned.length;
    final done = planned.where((habit) => habit.isCompletedOn(_today)).length;
    final fraction = total == 0 ? 0.0 : done / total;
    return Container(
      constraints: const BoxConstraints(minHeight: 121),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFDDF8EF).withValues(alpha: .92),
        border: Border.all(color: const Color(0xFF9ADAC8)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: fraction,
                    strokeWidth: 9,
                    backgroundColor: const Color(0xFFEAFBF5),
                    color: const Color(0xFF3B9B8F),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '${(fraction * 100).round()}%',
                  style: _text(21, FontWeight.w600, color: _teal),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$done de $total',
                  style: _text(24, FontWeight.w600, color: _teal),
                ),
                Text(
                  total == 0
                      ? 'sin hábitos\nprogramados hoy'
                      : 'hábitos\ncompletados hoy',
                  style: _text(16, FontWeight.w400, color: _muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.spa_outlined, size: 48, color: Color(0xFF75BDB0)),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    String title, {
    String? action,
    VoidCallback? onAction,
  }) => Row(
    children: [
      Expanded(child: Text(title, style: _text(18, FontWeight.w600))),
      if (action != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF5CC2AA),
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 30),
          ),
          child: Text(
            action,
            style: _text(12, FontWeight.w600, color: const Color(0xFF5CC2AA)),
          ),
        ),
    ],
  );

  Widget _habitCard(Habit habit) {
    final completed = habit.isCompletedOn(_today);
    final tone = _tone(habit.category);
    final progress = habit
        .completedInWeek(_today)
        .clamp(0, habit.targetPerWeek);
    final schedule = switch (habit.frequency) {
      HabitFrequency.daily =>
        habit.scheduledTime == null
            ? 'Diario'
            : '${habit.scheduledTime} · Diario',
      HabitFrequency.specificDays =>
        '${_daysLabel(habit.scheduledDays)}'
            '${habit.scheduledTime == null ? '' : ' · ${habit.scheduledTime}'}',
      HabitFrequency.timesPerWeek =>
        '${habit.targetPerWeek} veces por semana'
            '${habit.scheduledTime == null ? ' · Sin horario' : ' · ${habit.scheduledTime}'}',
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.fromLTRB(11, 10, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: .14),
              shape: BoxShape.circle,
            ),
            child: Icon(_iconFor(habit.category), color: tone, size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  habit.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(11, FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  schedule,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(9, FontWeight.w400, color: _muted),
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (
                        var i = 0;
                        i < habit.targetPerWeek.clamp(1, 7);
                        i++
                      ) ...[
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < progress
                                ? tone
                                : const Color(0xFFDEE5E9),
                          ),
                        ),
                        if (i < habit.targetPerWeek.clamp(1, 7) - 1)
                          const SizedBox(width: 7),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$progress de ${habit.targetPerWeek} ${habit.frequency == HabitFrequency.daily ? 'días' : 'veces'}',
                  style: _text(8, FontWeight.w400, color: _muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _statusButton(habit, completed),
        ],
      ),
    );
  }

  Widget _statusButton(Habit habit, bool completed) => Material(
    color: completed ? const Color(0xFFE4F7F0) : const Color(0xFFEDE8FF),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      key: ValueKey('habit_toggle_${habit.id}'),
      onTap: () => _toggle(habit),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (completed)
              const Icon(Icons.check, size: 15, color: Color(0xFF1F806E)),
            if (completed) const SizedBox(width: 3),
            Text(
              completed ? 'Completado' : 'Marcar realizado',
              style: _text(
                8,
                FontWeight.w600,
                color: completed ? const Color(0xFF1F806E) : _purple,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _addButton() => SizedBox(
    height: 48,
    child: Material(
      color: const Color(0xFFEDE8FF),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        key: const ValueKey('habit_add'),
        onTap: _openCreateHabit,
        borderRadius: BorderRadius.circular(24),
        child: Center(
          child: Text(
            '＋  Agregar hábito',
            style: _text(14, FontWeight.w600, color: _purple),
          ),
        ),
      ),
    ),
  );

  Widget _encouragement() => Container(
    height: 91,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: const Color(0xFFE6F4FC),
      border: Border.all(color: const Color(0xFFC7E0F2)),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const Icon(Icons.spa_outlined, size: 45, color: Color(0xFF75B5C6)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Avanza a tu propio ritmo',
                style: _text(13, FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'La constancia también cuenta.',
                style: _text(11, FontWeight.w400, color: _muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _emptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.spa_outlined, size: 42, color: Color(0xFF75BDB0)),
          const SizedBox(height: 12),
          Text(
            'Todavía no tienes hábitos',
            style: _text(16, FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Puedes crear uno pequeño y adaptado a tu rutina.',
            style: _text(12, FontWeight.w400, color: _muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _openCreateHabit,
            child: const Text('Agregar hábito'),
          ),
        ],
      ),
    ),
  );

  Widget _state(String message, String action, VoidCallback callback) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, style: _text(13, FontWeight.w500)),
        const SizedBox(height: 10),
        TextButton(onPressed: callback, child: Text(action)),
      ],
    ),
  );
  Widget _inlineEmpty(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Text(
      message,
      style: _text(12, FontWeight.w400, color: _muted),
      textAlign: TextAlign.center,
    ),
  );

  // Muestra todos los hábitos, incluidos los inactivos, para que ninguno
  // quede inaccesible después de guardarlo con «Hábito activo» desactivado.
  void _showAll() {
    final updating = <String>{};
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, refreshSheet) => SafeArea(
          child: FractionallySizedBox(
            heightFactor: .65,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Todos mis hábitos', style: _text(17, FontWeight.w600)),
                const SizedBox(height: 8),
                Text(
                  'Puedes activar o pausar cualquier hábito cuando quieras.',
                  style: _text(11, FontWeight.w400, color: _muted),
                ),
                const SizedBox(height: 12),
                for (final habit in _habits)
                  ListTile(
                    key: ValueKey('habit_all_${habit.id}'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: Text(
                      habit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${habit.category} · ${habit.active ? 'Activo' : 'Inactivo'}',
                      style: _text(11, FontWeight.w400, color: _muted),
                    ),
                    trailing: Switch.adaptive(
                      key: ValueKey('habit_active_toggle_${habit.id}'),
                      value: habit.active,
                      onChanged: updating.contains(habit.id)
                          ? null
                          : (enabled) async {
                              refreshSheet(() {
                                updating.add(habit.id);
                              });
                              try {
                                await widget.repository.setActive(
                                  habitId: habit.id,
                                  active: enabled,
                                );
                                await _load();
                              } catch (_) {
                                if (sheetContext.mounted) {
                                  ScaffoldMessenger.of(sheetContext)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'No pudimos actualizar este hábito.',
                                        ),
                                      ),
                                    );
                                }
                              } finally {
                                if (sheetContext.mounted) {
                                  refreshSheet(() {
                                    updating.remove(habit.id);
                                  });
                                }
                              }
                            },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Color _tone(String category) => switch (category) {
    'Estudio' => _blue,
    'Bienestar' => _pink,
    'Personal' => _purple,
    _ => const Color(0xFF3B9B8F),
  };
  static IconData _iconFor(String category) => switch (category) {
    'Estudio' => Icons.menu_book_outlined,
    'Bienestar' => Icons.favorite_border,
    'Personal' => Icons.self_improvement_outlined,
    _ => Icons.directions_walk_outlined,
  };
  static String _daysLabel(List<int> days) {
    const names = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    return days.map((d) => names[d - 1]).join(', ');
  }

  static TextStyle _text(
    double size,
    FontWeight weight, {
    Color color = _ink,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.2,
  );
}

class _NewHabitData {
  const _NewHabitData({
    required this.title,
    required this.category,
    required this.frequency,
    required this.targetPerWeek,
    required this.days,
    required this.agendaLinked,
  });
  final String title, category;
  final HabitFrequency frequency;
  final int targetPerWeek;
  final List<int> days;
  final bool agendaLinked;
}

class _CreateHabitSheet extends StatefulWidget {
  const _CreateHabitSheet();
  @override
  State<_CreateHabitSheet> createState() => _CreateHabitSheetState();
}

class _CreateHabitSheetState extends State<_CreateHabitSheet> {
  final _controller = TextEditingController();
  HabitFrequency _frequency = HabitFrequency.daily;
  String _category = 'Bienestar';
  bool _agenda = false;
  int _target = 3;
  final Set<int> _days = {DateTime.monday, DateTime.wednesday, DateTime.friday};
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      12,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Crear hábito', style: _style(18, FontWeight.w600)),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: '¿Qué quieres hacer?',
              hintText: 'Ej. Salir a caminar',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          Text('Categoría', style: _style(13, FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: ['Bienestar', 'Estudio', 'Personal', 'Trabajo']
                .map(
                  (v) => ChoiceChip(
                    label: Text(v),
                    selected: _category == v,
                    onSelected: (_) => setState(() => _category = v),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          Text('¿Con qué frecuencia?', style: _style(13, FontWeight.w600)),
          const SizedBox(height: 6),
          SegmentedButton<HabitFrequency>(
            segments: const [
              ButtonSegment(value: HabitFrequency.daily, label: Text('Diario')),
              ButtonSegment(
                value: HabitFrequency.specificDays,
                label: Text('Días'),
              ),
              ButtonSegment(
                value: HabitFrequency.timesPerWeek,
                label: Text('Por semana'),
              ),
            ],
            selected: {_frequency},
            onSelectionChanged: (v) => setState(() => _frequency = v.first),
          ),
          if (_frequency == HabitFrequency.specificDays) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 5,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(['L', 'M', 'X', 'J', 'V', 'S', 'D'][d - 1]),
                    selected: _days.contains(d),
                    onSelected: (v) =>
                        setState(() => v ? _days.add(d) : _days.remove(d)),
                  ),
              ],
            ),
          ],
          if (_frequency == HabitFrequency.timesPerWeek) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Veces por semana'),
                Expanded(
                  child: Slider(
                    value: _target.toDouble(),
                    min: 1,
                    max: 7,
                    divisions: 6,
                    label: '$_target',
                    onChanged: (v) => setState(() => _target = v.round()),
                  ),
                ),
                Text('$_target'),
              ],
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Añadir a mi agenda'),
            value: _agenda,
            onChanged: (v) => setState(() => _agenda = v),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed:
                _controller.text.trim().isEmpty ||
                    (_frequency == HabitFrequency.specificDays && _days.isEmpty)
                ? null
                : () => Navigator.of(context).pop(
                    _NewHabitData(
                      title: _controller.text.trim(),
                      category: _category,
                      frequency: _frequency,
                      targetPerWeek: _frequency == HabitFrequency.daily
                          ? 7
                          : _frequency == HabitFrequency.specificDays
                          ? _days.length
                          : _target,
                      days: _frequency == HabitFrequency.specificDays
                          ? (_days.toList()..sort())
                          : const <int>[],
                      agendaLinked: _agenda,
                    ),
                  ),
            child: const Text('Guardar hábito'),
          ),
        ],
      ),
    ),
  );
  static TextStyle _style(double size, FontWeight weight) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: const Color(0xFF26385A),
  );
}
