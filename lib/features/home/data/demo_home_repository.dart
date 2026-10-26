import '../domain/home_dashboard.dart';
import '../domain/home_repository.dart';

/// Datos EXCLUSIVAMENTE de demostración; no pertenecen al usuario.
/// Se guardan en memoria durante la ejecución, no en PostgreSQL ni en el móvil.
class DemoHomeRepository implements HomeRepository {
  DemoHomeRepository({DateTime? date}) : _day = date ?? DateTime.now() {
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
  late List<AgendaActivity> _activities;

  DateTime _at(int hour, int minute) =>
      DateTime(_day.year, _day.month, _day.day, hour, minute);

  @override
  Future<HomeDashboard> loadToday() async => HomeDashboard(
        date: _day,
        displayName: 'Alex',
        currentIntention: const ActiveIntention(
          id: 'demo-intencion',
          title: 'Reducir mi tiempo en redes',
          supportingMessage:
              'No necesitas responder cada notificación inmediatamente',
        ),
        metrics: const HomeMetrics(
          completedHabits: 3,
          totalHabits: 3,
          focusDuration: Duration(minutes: 270),
          energyLabel: 'Bien',
          consciousUseLabel: 'En equilibrio',
        ),
        activities: List.of(_activities),
      );

  @override
  Future<void> setActivityCompleted({
    required String activityId,
    required bool completed,
  }) async {
    final index = _activities.indexWhere((activity) => activity.id == activityId);
    if (index < 0) throw StateError('Actividad no encontrada');
    _activities[index] = _activities[index].copyWith(completed: completed);
  }
}

/// Sirve para comprobar los estados reales sin datos antes de conectar FastAPI.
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
