import 'package:flutter/material.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'domain/goals_data.dart';
import 'habits/domain/habit.dart';
import 'habits/domain/habit_repository.dart';

/// Figma 03.11 · Estadísticas · Agregar hábito.
/// Guarda el nuevo hábito en el mismo repositorio que utiliza 03.10 · Mis hábitos.
class EunoraAgregarHabitoPage extends StatefulWidget {
  const EunoraAgregarHabitoPage({
    super.key,
    required this.habitRepository,
    required this.onTabSelected,
    this.goalsRepository,
  });

  final HabitRepository habitRepository;
  final GoalsRepository? goalsRepository;
  final ValueChanged<int> onTabSelected;

  @override
  State<EunoraAgregarHabitoPage> createState() =>
      _EunoraAgregarHabitoPageState();
}

class _EunoraAgregarHabitoPageState extends State<EunoraAgregarHabitoPage> {
  static const _background = Color(0xFFFBFCFA);
  static const _ink = Color(0xFF26385A);
  static const _muted = Color(0xFF7C879A);
  static const _teal = Color(0xFF176B66);
  static const _tealSoft = Color(0xFFF0FBF8);
  static const _tealBorder = Color(0xFF9ADAC8);
  static const _purple = Color(0xFF8A78C7);
  static const _purpleSoft = Color(0xFFEEE9FF);
  static const _border = Color(0xFFE4E9F0);
  static const _amber = Color(0xFF7E581F);
  static const _amberSoft = Color(0xFFFFF9F0);

  final _titleController = TextEditingController();
  final _titleFocus = FocusNode();

  HabitFrequency _frequency = HabitFrequency.daily;
  final Set<int> _days = {DateTime.monday, DateTime.wednesday, DateTime.friday};
  int _targetPerWeek = 3;

  List<EunoraGoal> _goals = const [];
  String? _relatedGoalId;
  String _category = 'Bienestar';
  bool _loadingGoals = false;

  bool _active = true;
  bool _withSchedule = false;
  TimeOfDay? _scheduledTime;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  Future<void> _loadGoals() async {
    final repository = widget.goalsRepository;
    if (repository == null) return;

    setState(() => _loadingGoals = true);
    try {
      final goals = await repository.loadGoals();
      if (!mounted) return;
      setState(() {
        _goals = goals;
        _loadingGoals = false;
        if (_relatedGoalId == null && goals.isNotEmpty) {
          _relatedGoalId = goals.first.id;
          _category = _categoryFor(goals.first.category);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingGoals = false);
    }
  }

  String _categoryFor(GoalCategory category) => switch (category) {
    GoalCategory.wellbeing => 'Bienestar',
    GoalCategory.study => 'Estudio',
    GoalCategory.personal => 'Personal',
    GoalCategory.work => 'Trabajo',
    GoalCategory.other => 'Personal',
  };

  String _goalCategory(GoalCategory category) => switch (category) {
    GoalCategory.wellbeing => 'Bienestar',
    GoalCategory.study => 'Estudio',
    GoalCategory.personal => 'Personal',
    GoalCategory.work => 'Trabajo',
    GoalCategory.other => 'Otro',
  };

  int get _target => switch (_frequency) {
    HabitFrequency.daily => 7,
    HabitFrequency.specificDays => _days.length,
    HabitFrequency.timesPerWeek => _targetPerWeek,
  };

  bool get _canSave =>
      _titleController.text.trim().isNotEmpty &&
      (_frequency != HabitFrequency.specificDays || _days.isNotEmpty) &&
      (!_withSchedule || _scheduledTime != null) &&
      !_saving;

  String _timeLabel(TimeOfDay value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  Future<void> _chooseTime() async {
    final value = await showTimePicker(
      context: context,
      initialTime: _scheduledTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _teal,
            onPrimary: Colors.white,
            surface: _background,
            onSurface: _ink,
          ),
        ),
        child: child!,
      ),
    );
    if (value != null && mounted) {
      setState(() => _scheduledTime = value);
    }
  }

  Future<void> _save() async {
    if (!_canSave) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final habit = Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        category: _category,
        frequency: _frequency,
        targetPerWeek: _target,
        completedDates: const <DateTime>{},
        scheduledDays: _frequency == HabitFrequency.specificDays
            ? (_days.toList()..sort())
            : const <int>[],
        scheduledTime: _withSchedule && _scheduledTime != null
            ? _timeLabel(_scheduledTime!)
            : null,
        relatedGoalId: _relatedGoalId,
        // Ambas opciones de Figma pertenecen a la agenda:
        // "Sin horario" queda como pendiente y "Elegir horario" lleva una hora.
        agendaLinked: true,
        active: _active,
      );

      await widget.habitRepository.saveHabit(habit);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'No pudimos guardar el hábito. Inténtalo nuevamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = MediaQuery.sizeOf(context).width < 360 ? 14.0 : 18.0;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: _background),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: .20,
                          child: Image.asset(
                            'assets/images/analitica/hojas.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.topRight,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        12,
                        horizontal,
                        18 + MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _header(),
                              const SizedBox(height: 24),
                              _fieldLabel('¿Qué quieres hacer?'),
                              const SizedBox(height: 8),
                              _activityField(),
                              const SizedBox(height: 15),
                              _relatedGoal(),
                              const SizedBox(height: 15),
                              _frequencySection(),
                              const SizedBox(height: 18),
                              _agendaSection(),
                              const SizedBox(height: 15),
                              _information(),
                              const SizedBox(height: 11),
                              _activeSwitch(),
                              if (_error != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  _error!,
                                  style: _text(11, color: Colors.red.shade700),
                                ),
                              ],
                              const SizedBox(height: 26),
                              _saveButton(),
                            ],
                          ),
                        ),
                      ),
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
  }

  Widget _header() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InkWell(
        key: const ValueKey('add_habit_back'),
        onTap: () => Navigator.of(context).maybePop(),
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
            Text('Crear hábito', style: _text(16, weight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(
              'Una acción que quieras repetir',
              style: _text(12, color: _muted),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _fieldLabel(String value) =>
      Text(value, style: _text(13, weight: FontWeight.w600));

  Widget _activityField() => Container(
    height: 52,
    padding: const EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('add_habit_title'),
            controller: _titleController,
            focusNode: _titleFocus,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Ej. Salir a caminar',
              hintStyle: _text(14, color: _ink),
              border: InputBorder.none,
              isCollapsed: true,
            ),
            style: _text(14),
          ),
        ),
        const Icon(Icons.edit_outlined, size: 20, color: _purple),
      ],
    ),
  );

  Widget _relatedGoal() {
    final selected = _goals.where((goal) => goal.id == _relatedGoalId);
    final goal = selected.isEmpty ? null : selected.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _fieldLabel('Objetivo relacionado')),
            Text('Opcional', style: _text(10, color: _muted)),
          ],
        ),
        const SizedBox(height: 7),
        Material(
          color: _amberSoft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFEBC879)),
          ),
          child: InkWell(
            key: const ValueKey('add_habit_related_goal'),
            borderRadius: BorderRadius.circular(16),
            onTap: _goals.isEmpty ? null : _selectGoal,
            child: SizedBox(
              height: 53,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.track_changes_outlined,
                      size: 29,
                      color: Color(0xFF9B8548),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        _loadingGoals
                            ? 'Cargando objetivos…'
                            : goal?.title ??
                                  (_goals.isEmpty
                                      ? 'Sin objetivos disponibles'
                                      : 'Sin objetivo relacionado'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _text(
                          12,
                          weight: FontWeight.w600,
                          color: _amber,
                        ),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, color: _amber),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectGoal() async {
    final result = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      backgroundColor: _background,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
          children: [
            Text(
              'Elige un objetivo',
              style: _text(17, weight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sin objetivo'),
              trailing: _relatedGoalId == null
                  ? const Icon(Icons.check_circle, color: _teal)
                  : null,
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final goal in _goals)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(goal.title),
                subtitle: Text(_goalCategory(goal.category)),
                trailing: goal.id == _relatedGoalId
                    ? const Icon(Icons.check_circle, color: _teal)
                    : null,
                onTap: () => Navigator.pop(context, goal.id),
              ),
          ],
        ),
      ),
    );

    if (!mounted || result == null) return;
    setState(() {
      _relatedGoalId = result.isEmpty ? null : result;
      final selected = _goals.where((goal) => goal.id == _relatedGoalId);
      if (selected.isNotEmpty) {
        _category = _categoryFor(selected.first.category);
      }
    });
  }

  Widget _frequencySection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _fieldLabel('¿Con qué frecuencia?'),
      const SizedBox(height: 9),
      Row(
        children: [
          _frequencyChoice('Todos los días', HabitFrequency.daily),
          const SizedBox(width: 8),
          _frequencyChoice('Días específicos', HabitFrequency.specificDays),
          const SizedBox(width: 8),
          _frequencyChoice('Veces por semana', HabitFrequency.timesPerWeek),
        ],
      ),
      if (_frequency == HabitFrequency.specificDays) ...[
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [for (var day = 1; day <= 7; day++) _dayChoice(day)],
        ),
      ],
      if (_frequency == HabitFrequency.timesPerWeek) ...[
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Text('$_targetPerWeek veces por semana', style: _text(11)),
              Expanded(
                child: Slider(
                  key: const ValueKey('add_habit_weekly_target'),
                  value: _targetPerWeek.toDouble(),
                  min: 1,
                  max: 7,
                  divisions: 6,
                  activeColor: _teal,
                  onChanged: (value) =>
                      setState(() => _targetPerWeek = value.round()),
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _frequencyChoice(String label, HabitFrequency value) {
    final selected = _frequency == value;
    return Expanded(
      child: Material(
        color: selected ? _tealSoft : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? _tealBorder : _border),
        ),
        child: InkWell(
          key: ValueKey('add_habit_frequency_${value.name}'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _frequency = value),
          child: SizedBox(
            height: 40,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: _text(
                    9,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: _ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dayChoice(int day) {
    const labels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    final selected = _days.contains(day);

    return InkWell(
      key: ValueKey('add_habit_day_$day'),
      customBorder: const CircleBorder(),
      onTap: () =>
          setState(() => selected ? _days.remove(day) : _days.add(day)),
      child: Container(
        width: 39,
        height: 39,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _teal : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: selected ? _teal : _border),
        ),
        child: Text(
          labels[day - 1],
          style: _text(
            10,
            weight: FontWeight.w500,
            color: selected ? Colors.white : _muted,
          ),
        ),
      ),
    );
  }

  Widget _agendaSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _fieldLabel('¿Quieres añadirlo a tu agenda?'),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: _agendaChoice(
              title: 'Sin horario',
              detail: 'Aparecerá entre tus actividades pendientes.',
              selected: !_withSchedule,
              icon: Icons.pending_actions_outlined,
              onTap: () => setState(() {
                _withSchedule = false;
                _scheduledTime = null;
              }),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _agendaChoice(
              title: 'Elegir horario',
              detail: 'Se reflejará en tu agenda.',
              selected: _withSchedule,
              icon: Icons.access_time,
              onTap: () async {
                setState(() => _withSchedule = true);
                await _chooseTime();
              },
            ),
          ),
        ],
      ),
      if (_withSchedule) ...[
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('add_habit_pick_time'),
          onPressed: _chooseTime,
          icon: const Icon(Icons.schedule, size: 17),
          label: Text(
            _scheduledTime == null
                ? 'Seleccionar hora'
                : 'Hora: ${_timeLabel(_scheduledTime!)}',
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: _teal,
            side: const BorderSide(color: _tealBorder),
          ),
        ),
      ],
    ],
  );

  Widget _agendaChoice({
    required String title,
    required String detail,
    required bool selected,
    required IconData icon,
    required VoidCallback onTap,
  }) => Material(
    color: selected ? _tealSoft : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: selected ? _tealBorder : _border),
    ),
    child: InkWell(
      key: ValueKey(
        'add_habit_agenda_${title == 'Sin horario' ? 'none' : 'time'}',
      ),
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: SizedBox(
        height: 79,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 9, 7, 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFDDF4EC),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 17, color: _teal),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _text(10, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      detail,
                      maxLines: 3,
                      style: _text(8, color: _muted).copyWith(height: 1.25),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 3),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 19,
                color: selected ? _teal : _border,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _information() => Container(
    constraints: const BoxConstraints(minHeight: 34),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: _purpleSoft,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, size: 22, color: Color(0xFF8876B8)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            switch (_frequency) {
              HabitFrequency.daily =>
                'Podrás marcarlo como realizado cada día.',
              HabitFrequency.specificDays =>
                'Podrás marcarlo como realizado los días que elijas.',
              HabitFrequency.timesPerWeek =>
                'Podrás completar tu objetivo semanal a tu ritmo.',
            },
            maxLines: 2,
            style: _text(10),
          ),
        ),
      ],
    ),
  );

  Widget _activeSwitch() => Container(
    height: 48,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: _tealSoft,
      border: Border.all(color: _tealBorder),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 14,
          backgroundColor: Color(0xFFDDF4EC),
          child: Icon(Icons.eco_outlined, size: 17, color: _teal),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text('Hábito activo', style: _text(12))),
        Switch(
          key: const ValueKey('add_habit_active'),
          value: _active,
          activeTrackColor: _teal,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    ),
  );

  Widget _saveButton() => SizedBox(
    height: 48,
    child: FilledButton(
      key: const ValueKey('add_habit_save'),
      onPressed: _canSave ? _save : null,
      style: FilledButton.styleFrom(
        backgroundColor: _purple,
        disabledBackgroundColor: _purple.withValues(alpha: .45),
        shape: const StadiumBorder(),
      ),
      child: _saving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(
              'Guardar hábito',
              style: _text(15, weight: FontWeight.w600, color: Colors.white),
            ),
    ),
  );

  TextStyle _text(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = _ink,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.2,
  );
}
