import '../../analytics/domain/goals_data.dart';
import '../../home/domain/home_dashboard.dart';
import '../../home/domain/home_repository.dart';
import '../domain/focus_overview.dart';
import '../domain/focus_repository.dart';

/// La agenda de Inicio es la fuente de actividades elegibles. El total de
/// OBJETIVOS se obtiene del mismo repositorio que Analítica cuando existe.
class HomeBackedFocusRepository implements FocusRepository {
  const HomeBackedFocusRepository({
    required this.homeRepository,
    this.goalsRepository,
    this.previewCompletedGoals,
    this.previewTotalGoals,
  });

  final HomeRepository homeRepository;
  final GoalsRepository? goalsRepository;
  // Solo compatibilidad con demos anteriores sin repositorio de objetivos.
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
    final goals = await goalsRepository?.loadGoals();
    final countable = goals?.where((goal) => !goal.isContinuous).toList();
    return FocusOverview(
      eligibleActivities: eligible,
      completedGoals: countable == null
          ? previewCompletedGoals
          : countable.where((goal) => goal.isCompleted).length,
      totalGoals: countable?.length ?? previewTotalGoals,
    );
  }
}
