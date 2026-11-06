import '../core/config/app_config.dart';
import '../core/api/api_client.dart';
import '../core/api/api_repositories.dart';
import '../core/api/local_content.dart';
import '../core/api/secure_credential_store.dart';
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
import '../features/home/data/intention_backed_home_repository.dart';
import '../features/home/data/in_memory_intention_repository.dart';
import '../features/home/domain/intention_repository.dart';
import '../features/home/domain/home_repository.dart';
import '../shared/state/eunora_user_store.dart';

/// Dependencias creadas una sola vez por ejecución.
class AppDependencies {
  AppDependencies({
    this.api,
    required HomeRepository homeRepository,
    FocusRepository? focusRepository,
    FocusPreparationRepository? focusPreparationRepository,
    FocusTaskCompletionStore? taskCompletionStore,
    AnalyticsRepository? analyticsRepository,
    GoalsRepository? goalsRepository,
    ProgressRepository? progressRepository,
    HabitRepository? habitRepository,
    MessagesInterventionsRepository? messagesInterventionsRepository,
    EunoraUserStore? userStore,
    IntentionRepository? intentionRepository,
  }) : userStore = userStore ?? EunoraUserStore.shared,
       taskCompletionStore =
           taskCompletionStore ?? InMemoryFocusTaskCompletionStore(),
       analyticsRepository = analyticsRepository ?? EmptyAnalyticsRepository(),
       habitRepository = habitRepository ?? EmptyHabitRepository(),
       messagesInterventionsRepository =
           messagesInterventionsRepository ??
           EmptyMessagesInterventionsRepository() {
    this.intentionRepository =
        intentionRepository ??
        (homeRepository is IntentionBackedHomeRepository
            ? homeRepository.intentionRepository
            : InMemoryIntentionRepository());
    this.homeRepository = homeRepository is IntentionBackedHomeRepository
        ? homeRepository
        : IntentionBackedHomeRepository(
            baseRepository: homeRepository,
            intentionRepository: this.intentionRepository,
          );
    this.goalsRepository =
        goalsRepository ??
        SharedGoalsRepository(taskCompletionStore: this.taskCompletionStore);
    this.focusRepository =
        focusRepository ??
        HomeBackedFocusRepository(
          homeRepository: this.homeRepository,
          goalsRepository: this.goalsRepository,
        );
    this.focusPreparationRepository =
        focusPreparationRepository ?? EmptyFocusPreparationRepository();
    this.progressRepository =
        progressRepository ??
        GoalsBackedProgressRepository(
          goalsRepository: this.goalsRepository,
          homeRepository: this.homeRepository,
          baseRepository: EmptyProgressRepository(),
          messagesRepository: this.messagesInterventionsRepository,
        );
  }

  late final HomeRepository homeRepository;
  final ApiClient? api;
  late final IntentionRepository intentionRepository;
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
      case 'api':
        final transport = ApiTransport(baseUrl: AppConfig.apiBaseUrl);
        final sessions = AnonymousSessions(
          transport,
          SecureCredentialStore(apiBaseUrl: AppConfig.apiBaseUrl),
          noticeVersion: AppConfig.privacyNoticeVersion,
        );
        final api = ApiClient(transport, sessions);
        final local = LocalContent(api);
        final intentions = ApiIntentionRepository(api, local);
        final home = ApiHomeRepository(api, local, intentions);
        return AppDependencies(
          api: api,
          homeRepository: home,
          intentionRepository: intentions,
          goalsRepository: ApiGoalsRepository(api, local),
          habitRepository: ApiHabitRepository(api, local),
          messagesInterventionsRepository: ApiMessagesRepository(api, local),
        );
      case 'demo':
        final store = InMemoryFocusTaskCompletionStore();
        final goals = SharedGoalsRepository(
          taskCompletionStore: store,
          seedDemo: true,
        );
        final habits = DemoHabitRepository();
        final intentions = InMemoryIntentionRepository();
        final home = IntentionBackedHomeRepository(
          baseRepository: DemoHomeRepository(
            goalsRepository: goals,
            habitRepository: habits,
          ),
          intentionRepository: intentions,
        );
        final messages = DemoMessagesInterventionsRepository();
        return AppDependencies(
          homeRepository: home,
          intentionRepository: intentions,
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
        final intentions = InMemoryIntentionRepository();
        final home = IntentionBackedHomeRepository(
          baseRepository: EmptyHomeRepository(habitRepository: habits),
          intentionRepository: intentions,
        );
        final messages = EmptyMessagesInterventionsRepository();
        return AppDependencies(
          homeRepository: home,
          intentionRepository: intentions,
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
