import '../core/config/app_config.dart';
import '../features/analytics/data/demo_analytics_repository.dart';
import '../features/analytics/data/demo_messages_interventions_repository.dart';
import '../features/analytics/data/demo_progress_repository.dart';
import '../features/analytics/data/empty_messages_interventions_repository.dart';
import '../features/analytics/data/goals_backed_progress_repository.dart';
import '../features/analytics/data/shared_goals_repository.dart';
import '../features/analytics/domain/analytics_repository.dart';
import '../features/analytics/domain/goals_data.dart';
import '../features/analytics/domain/messages_interventions.dart';
import '../features/analytics/domain/progress_data.dart';
import '../features/analytics/habits/data/demo_habit_repository.dart';
import '../features/analytics/habits/domain/habit_repository.dart';
import '../features/focus/data/demo_focus_preparation_repository.dart';
import '../features/focus/data/home_backed_focus_repository.dart';
import '../features/focus/data/in_memory_focus_task_completion_store.dart';
import '../features/focus/domain/focus_preparation_repository.dart';
import '../features/focus/domain/focus_repository.dart';
import '../features/focus/domain/focus_task_completion_store.dart';
import '../features/home/data/demo_home_repository.dart';
import '../features/home/domain/home_repository.dart';
import '../shared/state/eunora_user_store.dart';

/// Dependencias creadas una sola vez por ejecución.
class AppDependencies {
  AppDependencies({
    required this.homeRepository,
    FocusRepository? focusRepository,
    FocusPreparationRepository? focusPreparationRepository,
    FocusTaskCompletionStore? taskCompletionStore,
    AnalyticsRepository? analyticsRepository,
    GoalsRepository? goalsRepository,
    ProgressRepository? progressRepository,
    HabitRepository? habitRepository,
    MessagesInterventionsRepository? messagesInterventionsRepository,
    EunoraUserStore? userStore,
  }) : userStore = userStore ?? EunoraUserStore.shared,
       taskCompletionStore =
           taskCompletionStore ?? InMemoryFocusTaskCompletionStore(),
       analyticsRepository = analyticsRepository ?? EmptyAnalyticsRepository(),
       habitRepository = habitRepository ?? EmptyHabitRepository(),
       messagesInterventionsRepository =
           messagesInterventionsRepository ??
           EmptyMessagesInterventionsRepository() {
    this.goalsRepository =
        goalsRepository ??
        SharedGoalsRepository(taskCompletionStore: this.taskCompletionStore);
    this.focusRepository =
        focusRepository ??
        HomeBackedFocusRepository(
          homeRepository: homeRepository,
          goalsRepository: this.goalsRepository,
        );
    this.focusPreparationRepository =
        focusPreparationRepository ?? EmptyFocusPreparationRepository();
    this.progressRepository =
        progressRepository ??
        GoalsBackedProgressRepository(
          goalsRepository: this.goalsRepository,
          homeRepository: homeRepository,
          baseRepository: EmptyProgressRepository(),
          messagesRepository: this.messagesInterventionsRepository,
        );
  }

  final HomeRepository homeRepository;
  late final FocusRepository focusRepository;
  late final FocusPreparationRepository focusPreparationRepository;
  final FocusTaskCompletionStore taskCompletionStore;
  final AnalyticsRepository analyticsRepository;
  late final GoalsRepository goalsRepository;
  late final ProgressRepository progressRepository;
  final HabitRepository habitRepository;
  final MessagesInterventionsRepository messagesInterventionsRepository;
  final EunoraUserStore userStore;

  factory AppDependencies.forEnvironment() {
    switch (AppConfig.dataMode) {
      case 'demo':
        final store = InMemoryFocusTaskCompletionStore();
        final goals = SharedGoalsRepository(
          taskCompletionStore: store,
          seedDemo: true,
        );
        final habits = DemoHabitRepository();
        final home = DemoHomeRepository(
          goalsRepository: goals,
          habitRepository: habits,
        );
        final messages = DemoMessagesInterventionsRepository();
        return AppDependencies(
          homeRepository: home,
          goalsRepository: goals,
          habitRepository: habits,
          taskCompletionStore: store,
          focusRepository: HomeBackedFocusRepository(
            homeRepository: home,
            goalsRepository: goals,
          ),
          focusPreparationRepository: DemoFocusPreparationRepository(
            goalsRepository: goals,
          ),
          analyticsRepository: DemoAnalyticsRepository(),
          progressRepository: GoalsBackedProgressRepository(
            goalsRepository: goals,
            homeRepository: home,
            baseRepository: DemoProgressRepository(),
            messagesRepository: messages,
          ),
          messagesInterventionsRepository: messages,
        );
      case 'empty':
        final store = InMemoryFocusTaskCompletionStore();
        final goals = SharedGoalsRepository(taskCompletionStore: store);
        final habits = EmptyHabitRepository();
        final home = EmptyHomeRepository(habitRepository: habits);
        final messages = EmptyMessagesInterventionsRepository();
        return AppDependencies(
          homeRepository: home,
          goalsRepository: goals,
          habitRepository: habits,
          taskCompletionStore: store,
          focusRepository: HomeBackedFocusRepository(
            homeRepository: home,
            goalsRepository: goals,
          ),
          focusPreparationRepository: EmptyFocusPreparationRepository(),
          analyticsRepository: EmptyAnalyticsRepository(),
          progressRepository: GoalsBackedProgressRepository(
            goalsRepository: goals,
            homeRepository: home,
            baseRepository: EmptyProgressRepository(),
            messagesRepository: messages,
          ),
          messagesInterventionsRepository: messages,
        );
      default:
        throw StateError(
          'EUNORA_DATA_MODE no soportado: ${AppConfig.dataMode}',
        );
    }
  }
}
