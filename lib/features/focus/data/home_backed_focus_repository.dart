import '../../home/domain/home_dashboard.dart';
import '../../home/domain/home_repository.dart';
import '../domain/focus_overview.dart';
import '../domain/focus_repository.dart';

/// Adaptador de desarrollo: usa el MISMO repositorio de Inicio.
/// La selección de actividades aptas para enfoque es provisional: solo
/// actividades de estudio no completadas. Más adelante la API indicará
/// explícitamente cuáles permiten iniciar sesiones de enfoque.
class HomeBackedFocusRepository implements FocusRepository {
  const HomeBackedFocusRepository({
    required this.homeRepository,
    this.previewCompletedGoals,
    this.previewTotalGoals,
  });

  final HomeRepository homeRepository;
  // Solo modo de demostración: NO son métricas calculadas de la agenda.
  final int? previewCompletedGoals;
  final int? previewTotalGoals;

  @override
  Future<FocusOverview> loadOverview() async {
    final home = await homeRepository.loadToday();
    final eligible =
        home.activities
            .where(
              (activity) =>
                  !activity.completed &&
                  activity.category == AgendaCategory.study,
            )
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return FocusOverview(
      eligibleActivities: eligible,
      completedGoals: previewCompletedGoals,
      totalGoals: previewTotalGoals,
    );
  }
}
