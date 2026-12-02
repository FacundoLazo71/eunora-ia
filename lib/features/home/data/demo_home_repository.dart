import '../../goals/domain/goals_data.dart';
import '../../../core/demo/demo_story.dart';
import '../../../core/demo/demo_personas.dart';
import '../../agenda/domain/agenda_item.dart';
import '../../habits/domain/habit.dart';
import '../../habits/domain/habit_repository.dart';
import '../domain/home_dashboard.dart';
import '../domain/home_repository.dart';

/// Demostración de Inicio. "Trabajo proyecto" comparte objetivo con Enfoque.
/// Los hábitos consultan el mismo repositorio que usa la pantalla Mis hábitos.
class DemoHomeRepository implements HomeRepository {
  DemoHomeRepository({
    DateTime? date,
    DateTime Function()? clock,
    this.goalsRepository,
    this.habitRepository,
    this.persona,
  }) : _dateOverride = date == null ? null : habitDay(date),
       _clock = clock ?? DateTime.now {
    _resetActivities(_today);
  }

  final DateTime? _dateOverride;
  final DateTime Function() _clock;
  final GoalsRepository? goalsRepository;
  final HabitRepository? habitRepository;
  final DemoPersona? persona;
  String? _linkedGoal(String activityId) {
    if (persona != null) {
      for (final item in persona!.schedule) {
        if (item.id == activityId) return item.goalId;
      }
      return null;
    }
    return activityId == 'demo-proyecto' ? 'demo-proyecto' : null;
  }

  late DateTime _activitiesDay;
  late List<AgendaActivity> _activities;

  DateTime get _today => habitDay(_dateOverride ?? _clock());

  DateTime _at(DateTime day, int hour, int minute) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  void _resetActivities(DateTime day) {
    _activitiesDay = day;
    if (persona != null) {
      _activities = [
        for (final item in persona!.schedule)
          AgendaActivity(
            id: item.id,
            startsAt: _at(day, item.hour ?? 23,
                item.hour == null ? 59 : item.minute),
            title: item.title,
            category: switch (item.kind) {
              AgendaActivityKind.personal => AgendaCategory.personal,
              AgendaActivityKind.study => AgendaCategory.study,
              AgendaActivityKind.wellbeing => AgendaCategory.wellbeing,
              AgendaActivityKind.work => AgendaCategory.other,
            },
            completed: item.completed,
            hasFixedTime: item.hour != null,
          ),
      ];
      return;
    }
    _activities = [
      AgendaActivity(
        id: 'demo-rutina',
        startsAt: _at(day, 8, 0),
        title: 'Rutina de mañana',
        category: AgendaCategory.personal,
        completed: true,
      ),
      AgendaActivity(
        id: 'demo-proyecto',
        startsAt: _at(day, 9, 0),
        title: 'Trabajo proyecto',
        category: AgendaCategory.study,
        completed: false,
      ),
      AgendaActivity(
        id: 'demo-reunion',
        startsAt: _at(day, 11, 30),
        title: 'Reunión de equipo',
        category: AgendaCategory.study,
        completed: false,
      ),
      AgendaActivity(
        id: 'demo-almuerzo',
        startsAt: _at(day, 13, 0),
        title: 'Almuerzo consciente',
        category: AgendaCategory.wellbeing,
        completed: false,
      ),
    ];
  }

  void _ensureActivitiesFor(DateTime day) {
    if (_activitiesDay != day) {
      _resetActivities(day);
    }
  }

  @override
  Future<HomeDashboard> loadToday() async {
    final day = _today;
    _ensureActivitiesFor(day);

    final habits = await habitRepository?.loadHabits();
    final dueHabits = habits
        ?.where((habit) => habit.active &&
          (_isScheduledToday(habit, day) ||
              habit.frequency == HabitFrequency.timesPerWeek))
        .toList();

    final activities = <AgendaActivity>[];
    for (final activity in _activities) {
      final goalId = _linkedGoal(activity.id);
      final goal = goalId == null ? null :
          await goalsRepository?.loadGoal(goalId);
      if (goalId != null && goalsRepository != null && goal == null) continue;
      activities.add(goal == null ? activity : AgendaActivity(
        id: activity.id,
        startsAt: activity.startsAt,
        title: goal.title,
        category: activity.category,
        completed: goal.isCompleted,
        hasFixedTime: activity.hasFixedTime,
      ));
    }
    activities.addAll(_agendaActivities(habits, day));

    return HomeDashboard(
      date: day,
      displayName: 'Alex',
      currentIntention: ActiveIntention(
        id: 'demo-intencion',
        title: persona?.intentionTitle ?? DemoStory.intentionTitle,
        supportingMessage: persona?.intentionMessage ?? DemoStory.intentionMessage,
      ),
      metrics: HomeMetrics(
        completedHabits: dueHabits == null || dueHabits.isEmpty
            ? null
            : dueHabits.where((habit) => habit.isCompletedOn(day)).length,
        totalHabits: dueHabits == null || dueHabits.isEmpty
            ? null
            : dueHabits.length,
        focusDuration: Duration(
            minutes: persona?.todayMinutes ?? DemoStory.minutesFocusedToday),
        energyLabel: persona?.energyLabel ?? 'Bien',
        consciousUseLabel: persona?.consciousUseLabel ?? 'En equilibrio',
      ),
      activities: activities,
    );
  }

  @override
  Future<void> setActivityCompleted({
    required String activityId,
    required bool completed,
  }) async {
    final day = _today;
    _ensureActivitiesFor(day);

    if (activityId.startsWith(_habitPrefix)) {
      await _setHabitAgendaCompleted(
        habitRepository,
        activityId,
        day,
        completed,
      );
      return;
    }

    final index = _activities.indexWhere(
      (activity) => activity.id == activityId,
    );
    if (index < 0) {
      throw StateError('Actividad no encontrada');
    }

    final goalId = _linkedGoal(activityId);
    final linked = goalId == null ? null :
        await goalsRepository?.loadGoal(goalId);
    if (goalId != null && goalsRepository != null && linked == null) {
      throw StateError('Actividad no encontrada');
    }
    // Completar una actividad de agenda no equivale a completar todo
    // el objetivo vinculado (sus pasos siguen siendo independientes).
    if (linked != null && persona == null) {
      await goalsRepository!.setGoalCompleted(goalId!, completed);
    }
    _activities[index] = _activities[index].copyWith(completed: completed);
  }
}

/// Modo vacío: sin datos ficticios, pero permite ver hábitos creados en sesión.
class EmptyHomeRepository implements HomeRepository {
  EmptyHomeRepository({
    DateTime? date,
    DateTime Function()? clock,
    this.habitRepository,
  }) : _dateOverride = date == null ? null : habitDay(date),
       _clock = clock ?? DateTime.now;

  final DateTime? _dateOverride;
  final DateTime Function() _clock;
  final HabitRepository? habitRepository;

  DateTime get _today => habitDay(_dateOverride ?? _clock());

  @override
  Future<HomeDashboard> loadToday() async {
    final day = _today;
    final habits = await habitRepository?.loadHabits();
    final dueHabits = habits
        ?.where(
          (habit) =>
              habit.active &&
              (_isScheduledToday(habit, day) ||
                  habit.frequency == HabitFrequency.timesPerWeek),
        )
        .toList();

    return HomeDashboard(
      date: day,
      metrics: HomeMetrics(
        completedHabits: dueHabits == null || dueHabits.isEmpty
            ? null
            : dueHabits.where((habit) => habit.isCompletedOn(day)).length,
        totalHabits: dueHabits == null || dueHabits.isEmpty
            ? null
            : dueHabits.length,
      ),
      activities: _agendaActivities(habits, day),
    );
  }

  @override
  Future<void> setActivityCompleted({
    required String activityId,
    required bool completed,
  }) async {
    final day = _today;
    if (!activityId.startsWith(_habitPrefix)) {
      throw StateError('Actividad no encontrada');
    }
    await _setHabitAgendaCompleted(habitRepository, activityId, day, completed);
  }
}

const _habitPrefix = 'habit:';

bool _isScheduledToday(Habit habit, DateTime day) => switch (habit.frequency) {
  HabitFrequency.daily => true,
  HabitFrequency.specificDays => habit.scheduledDays.contains(day.weekday),
  // Los hábitos semanales son flexibles, no obligatorios cada día.
  HabitFrequency.timesPerWeek => false,
};

bool _showInAgenda(Habit habit, DateTime day) {
  if (!habit.active || !habit.agendaLinked) return false;
  if (habit.frequency == HabitFrequency.timesPerWeek) {
    // El hábito flexible sin horario aparece como pendiente mientras haya
    // cupo semanal, o si hoy se completó (para permitir deshacerlo).
    return habit.completedInWeek(day) < habit.targetPerWeek ||
        habit.isCompletedOn(day);
  }
  return _isScheduledToday(habit, day);
}

AgendaCategory _categoryOf(Habit habit) =>
    switch (habit.category.toLowerCase()) {
      'estudio' => AgendaCategory.study,
      'bienestar' => AgendaCategory.wellbeing,
      'personal' => AgendaCategory.personal,
      _ => AgendaCategory.habits,
    };

/// Solo una cadena HH:mm es un horario real. "20 min" es una duración,
/// no una hora del día; se representa como "Sin hora".
DateTime? _scheduledAt(Habit habit, DateTime day) {
  final raw = habit.scheduledTime;
  if (raw == null || !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(raw)) {
    return null;
  }
  final values = raw.split(':');
  return DateTime(
    day.year,
    day.month,
    day.day,
    int.parse(values[0]),
    int.parse(values[1]),
  );
}

List<AgendaActivity> _agendaActivities(List<Habit>? habits, DateTime day) {
  if (habits == null) return const [];
  final result = <AgendaActivity>[];
  for (final habit in habits) {
    if (!_showInAgenda(habit, day)) continue;
    final scheduled = _scheduledAt(habit, day);
    result.add(
      AgendaActivity(
        id: '$_habitPrefix${habit.id}',
        startsAt: scheduled ?? DateTime(day.year, day.month, day.day, 23, 59),
        title: habit.title,
        category: _categoryOf(habit),
        completed: habit.isCompletedOn(day),
        hasFixedTime: scheduled != null,
      ),
    );
  }
  return result;
}

Future<void> _setHabitAgendaCompleted(
  HabitRepository? repository,
  String activityId,
  DateTime day,
  bool completed,
) async {
  if (repository == null || !activityId.startsWith(_habitPrefix)) {
    throw StateError('No se puede actualizar el hábito');
  }
  final habitId = activityId.substring(_habitPrefix.length);
  final existing = await repository.loadHabits();
  if (!existing.any((habit) => habit.id == habitId && habit.agendaLinked)) {
    throw StateError('Hábito de agenda no encontrado: $habitId');
  }
  await repository.setCompleted(
    habitId: habitId,
    date: day,
    completed: completed,
  );
}
