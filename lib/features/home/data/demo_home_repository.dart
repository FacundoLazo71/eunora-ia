import '../../analytics/domain/goals_data.dart';
import '../../analytics/habits/domain/habit.dart';
import '../../analytics/habits/domain/habit_repository.dart';
import '../domain/home_dashboard.dart';
import '../domain/home_repository.dart';

/// Demo de Inicio. "Trabajo proyecto" usa el mismo objetivo que Enfoque.
/// Los indicadores de hábitos se calculan desde el mismo repositorio usado por
/// la pantalla Mis hábitos; no hay contadores de hábitos duplicados aquí.
class DemoHomeRepository implements HomeRepository {
  DemoHomeRepository({
    DateTime? date,
    this.goalsRepository,
    this.habitRepository,
  }) : _day = date ?? DateTime.now() {
    _activities = [
      AgendaActivity(
        id: 'demo-rutina',
        startsAt: _at(8, 0),
        title: 'Rutina de mañana',
        category: AgendaCategory.personal,
        completed: true,
      ),
      AgendaActivity(
        id: 'demo-proyecto',
        startsAt: _at(9, 0),
        title: 'Trabajo proyecto',
        category: AgendaCategory.study,
        completed: false,
      ),
      AgendaActivity(
        id: 'demo-reunion',
        startsAt: _at(11, 30),
        title: 'Reunión de equipo',
        category: AgendaCategory.study,
        completed: false,
      ),
      AgendaActivity(
        id: 'demo-almuerzo',
        startsAt: _at(13, 0),
        title: 'Almuerzo consciente',
        category: AgendaCategory.wellbeing,
        completed: false,
      ),
    ];
  }

  final DateTime _day;
  final GoalsRepository? goalsRepository;
  final HabitRepository? habitRepository;
  late List<AgendaActivity> _activities;

  DateTime _at(int hour, int minute) =>
      DateTime(_day.year, _day.month, _day.day, hour, minute);

  bool _isScheduledToday(Habit habit) => switch (habit.frequency) {
    HabitFrequency.daily => true,
    HabitFrequency.specificDays => habit.scheduledDays.contains(_day.weekday),
    // Los hábitos por veces/semana son flexibles y no cuentan como una tarea
    // programada para hoy. Se muestran en la sección Flexibles de Mis hábitos.
    HabitFrequency.timesPerWeek => false,
  };

  @override
  Future<HomeDashboard> loadToday() async {
    final project = await goalsRepository?.loadGoal('demo-proyecto');
    final habits = await habitRepository?.loadHabits();
    final dueHabits = habits
        ?.where((habit) => habit.active && _isScheduledToday(habit))
        .toList();
    final activities = [
      for (final activity in _activities)
        if (activity.id == 'demo-proyecto' && project != null)
          AgendaActivity(
            id: activity.id,
            startsAt: activity.startsAt,
            title: project.title,
            category: activity.category,
            completed: project.isCompleted,
          )
        else
          activity,
    ];

    return HomeDashboard(
      date: _day,
      displayName: 'Alex',
      currentIntention: const ActiveIntention(
        id: 'demo-intencion',
        title: 'Reducir mi tiempo en redes',
        supportingMessage:
            'No necesitas responder cada notificación inmediatamente',
      ),
      metrics: HomeMetrics(
        completedHabits: dueHabits == null || dueHabits.isEmpty
            ? null
            : dueHabits.where((habit) => habit.isCompletedOn(_day)).length,
        totalHabits: dueHabits == null || dueHabits.isEmpty
            ? null
            : dueHabits.length,
        focusDuration: const Duration(minutes: 270),
        energyLabel: 'Bien',
        consciousUseLabel: 'En equilibrio',
      ),
      activities: activities,
    );
  }

  @override
  Future<void> setActivityCompleted({
    required String activityId,
    required bool completed,
  }) async {
    final index = _activities.indexWhere(
      (activity) => activity.id == activityId,
    );
    if (index < 0) throw StateError('Actividad no encontrada');
    final linked = activityId == 'demo-proyecto'
        ? await goalsRepository?.loadGoal(activityId)
        : null;
    if (linked != null && linked.steps.isNotEmpty) {
      for (final step in linked.steps) {
        await goalsRepository!.setTaskCompleted(activityId, step.id, completed);
      }
    }
    _activities[index] = _activities[index].copyWith(completed: completed);
  }
}

class EmptyHomeRepository implements HomeRepository {
  EmptyHomeRepository({DateTime? date}) : _day = date ?? DateTime.now();
  final DateTime _day;

  @override
  Future<HomeDashboard> loadToday() async => HomeDashboard(
    date: _day,
    metrics: const HomeMetrics(),
    activities: const [],
  );

  @override
  Future<void> setActivityCompleted({
    required String activityId,
    required bool completed,
  }) async => throw StateError('No hay actividades para modificar');
}
