import '../core/config/app_config.dart';
import '../features/analytics/data/demo_analytics_repository.dart';
import '../features/analytics/domain/analytics_repository.dart';
import '../features/focus/data/home_backed_focus_repository.dart';
import '../features/focus/domain/focus_repository.dart';
import '../features/focus/data/demo_focus_preparation_repository.dart';
import '../features/focus/domain/focus_preparation_repository.dart';
import '../features/focus/data/in_memory_focus_task_completion_store.dart';
import '../features/focus/domain/focus_task_completion_store.dart';
import '../features/home/data/demo_home_repository.dart';
import '../features/home/domain/home_repository.dart';

/// Dependencias compartidas por todas las pantallas de una ejecución.
class AppDependencies {
  AppDependencies({
    required this.homeRepository,
    FocusRepository? focusRepository,
    FocusPreparationRepository? focusPreparationRepository,
    FocusTaskCompletionStore? taskCompletionStore,
    AnalyticsRepository? analyticsRepository,
  }) : focusRepository =
           focusRepository ??
           HomeBackedFocusRepository(homeRepository: homeRepository),
       focusPreparationRepository =
           focusPreparationRepository ?? EmptyFocusPreparationRepository(),
       taskCompletionStore =
           taskCompletionStore ?? InMemoryFocusTaskCompletionStore(),
       analyticsRepository = analyticsRepository ?? EmptyAnalyticsRepository();

  final HomeRepository homeRepository;
  final FocusRepository focusRepository;
  final FocusPreparationRepository focusPreparationRepository;
  final FocusTaskCompletionStore taskCompletionStore;
  final AnalyticsRepository analyticsRepository;

  factory AppDependencies.forEnvironment() {
    switch (AppConfig.dataMode) {
      case 'demo':
        final home = DemoHomeRepository();
        return AppDependencies(
          homeRepository: home,
          focusRepository: HomeBackedFocusRepository(
            homeRepository: home,
            previewCompletedGoals: 2,
            previewTotalGoals: 3,
          ),
          focusPreparationRepository: DemoFocusPreparationRepository(),
          analyticsRepository: DemoAnalyticsRepository(),
        );
      case 'empty':
        final home = EmptyHomeRepository();
        return AppDependencies(
          homeRepository: home,
          focusRepository: HomeBackedFocusRepository(homeRepository: home),
          focusPreparationRepository: EmptyFocusPreparationRepository(),
          analyticsRepository: EmptyAnalyticsRepository(),
        );
      default:
        throw StateError(
          'EUNORA_DATA_MODE no soportado: ${AppConfig.dataMode}',
        );
    }
  }
}
