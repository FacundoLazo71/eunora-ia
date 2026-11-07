part of '../pages/agregar_habito_page.dart';

extension _AgregarHabitoPageWidgets on _EunoraAgregarHabitoPageState {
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
          child: Icon(
            Icons.arrow_back,
            size: 22,
            color: _EunoraAgregarHabitoPageState._ink,
          ),
        ),
      ),
      const SizedBox(width: 17),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.habit == null ? 'Crear hábito' : 'Editar hábito',
              style: _text(16, weight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              'Una acción que quieras repetir',
              style: _text(12, color: _EunoraAgregarHabitoPageState._muted),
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
      border: Border.all(color: _EunoraAgregarHabitoPageState._border),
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
            onChanged: (_) => _refreshForm(),
            decoration: InputDecoration(
              hintText: 'Ej. Salir a caminar',
              hintStyle: _text(14, color: _EunoraAgregarHabitoPageState._ink),
              border: InputBorder.none,
              isCollapsed: true,
            ),
            style: _text(14),
          ),
        ),
        const Icon(
          Icons.edit_outlined,
          size: 20,
          color: _EunoraAgregarHabitoPageState._purple,
        ),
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
            Text(
              'Opcional',
              style: _text(10, color: _EunoraAgregarHabitoPageState._muted),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Material(
          color: _EunoraAgregarHabitoPageState._amberSoft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFEBC879)),
          ),
          child: InkWell(
            key: const ValueKey('add_habit_related_goal'),
            borderRadius: BorderRadius.circular(16),
            onTap: _loadingGoals ? null : _selectGoal,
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
                            : _relatedGoalId != null && goal == null
                            ? 'Objetivo vinculado no disponible'
                            : goal?.title ??
                                  (_goals.isEmpty
                                      ? 'Sin objetivos disponibles'
                                      : 'Sin objetivo relacionado'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _text(
                          12,
                          weight: FontWeight.w600,
                          color: _EunoraAgregarHabitoPageState._amber,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: _EunoraAgregarHabitoPageState._amber,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_goalsFailed)
          TextButton(
            onPressed: _loadGoals,
            child: const Text('No pudimos cargar los objetivos. Reintentar'),
          ),
      ],
    );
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
            border: Border.all(color: _EunoraAgregarHabitoPageState._border),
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
                  activeColor: _EunoraAgregarHabitoPageState._teal,
                  onChanged: _setTargetPerWeek,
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
        color: selected
            ? _EunoraAgregarHabitoPageState._tealSoft
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected
                ? _EunoraAgregarHabitoPageState._tealBorder
                : _EunoraAgregarHabitoPageState._border,
          ),
        ),
        child: InkWell(
          key: ValueKey('add_habit_frequency_${value.name}'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => _selectFrequency(value),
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
                    color: _EunoraAgregarHabitoPageState._ink,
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
      onTap: () => _toggleDay(day),
      child: Container(
        width: 39,
        height: 39,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _EunoraAgregarHabitoPageState._teal : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? _EunoraAgregarHabitoPageState._teal
                : _EunoraAgregarHabitoPageState._border,
          ),
        ),
        child: Text(
          labels[day - 1],
          style: _text(
            10,
            weight: FontWeight.w500,
            color: selected
                ? Colors.white
                : _EunoraAgregarHabitoPageState._muted,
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
              onTap: _selectWithoutSchedule,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _agendaChoice(
              title: 'Elegir horario',
              detail: 'Se reflejará en tu agenda.',
              selected: _withSchedule,
              icon: Icons.access_time,
              onTap: _selectWithSchedule,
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
            foregroundColor: _EunoraAgregarHabitoPageState._teal,
            side: const BorderSide(
              color: _EunoraAgregarHabitoPageState._tealBorder,
            ),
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
    color: selected ? _EunoraAgregarHabitoPageState._tealSoft : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: selected
            ? _EunoraAgregarHabitoPageState._tealBorder
            : _EunoraAgregarHabitoPageState._border,
      ),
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
                child: Icon(
                  icon,
                  size: 17,
                  color: _EunoraAgregarHabitoPageState._teal,
                ),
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
                      style: _text(
                        8,
                        color: _EunoraAgregarHabitoPageState._muted,
                      ).copyWith(height: 1.25),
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
                color: selected
                    ? _EunoraAgregarHabitoPageState._teal
                    : _EunoraAgregarHabitoPageState._border,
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
      color: _EunoraAgregarHabitoPageState._purpleSoft,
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
      color: _EunoraAgregarHabitoPageState._tealSoft,
      border: Border.all(color: _EunoraAgregarHabitoPageState._tealBorder),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 14,
          backgroundColor: Color(0xFFDDF4EC),
          child: Icon(
            Icons.eco_outlined,
            size: 17,
            color: _EunoraAgregarHabitoPageState._teal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text('Hábito activo', style: _text(12))),
        Switch(
          key: const ValueKey('add_habit_active'),
          value: _active,
          activeTrackColor: _EunoraAgregarHabitoPageState._teal,
          onChanged: _setActive,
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
        backgroundColor: _EunoraAgregarHabitoPageState._purple,
        disabledBackgroundColor: _EunoraAgregarHabitoPageState._purple
            .withValues(alpha: .45),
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
    Color color = _EunoraAgregarHabitoPageState._ink,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.2,
  );
}
