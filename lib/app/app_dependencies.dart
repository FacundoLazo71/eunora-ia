import '../core/api/api_pause_executions.dart';
import '../core/api/api_analytics.dart';
import '../core/config/app_config.dart';
import '../core/api/api_client.dart';
import '../core/api/api_agenda_store.dart';
import '../core/api/api_focus_preparation.dart';
import '../core/api/api_focus_sessions.dart';
import '../core/api/api_repositories.dart';
import '../core/api/local_content.dart';
import '../core/api/secure_credential_store.dart';
import '../core/api/api_settings.dart';
import '../core/api/api_context_support.dart';
import '../features/messages_interventions/domain/context_support.dart';
import '../core/usage/usage_capture_controller.dart';
import '../core/usage/usage_metric_uploader.dart';
import '../features/agenda/agenda.dart';
import '../features/analytics/analytics.dart';
import '../features/auth/auth.dart';
import '../features/focus/data/demo_focus_preparation_repository.dart';
import '../features/focus/data/home_backed_focus_repository.dart';
import '../features/focus/data/in_memory_focus_task_completion_store.dart';
import '../features/focus/domain/focus_preparation_repository.dart';
import '../features/focus/domain/focus_repository.dart';
import '../features/focus/domain/focus_task_completion_store.dart';
import '../features/goals/goals.dart';
import '../features/habits/habits.dart';
import '../features/home/home.dart';
import '../features/intentions/data/in_memory_intention_repository.dart';
import '../features/intentions/domain/intention_repository.dart';
import '../core/demo/demo_story.dart';
import '../core/demo/demo_personas.dart';
import '../features/messages_interventions/messages_interventions.dart';
import '../features/wellbeing/wellbeing.dart';

/// Dependencias creadas una sola vez por ejecución.
class AppDependencies {
  AppDependencies({
    this.api,
    this.focusSessions,
    this.usageCapture,
    this.contextSupport,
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
    AgendaSessionStore? agendaStore,
    MoodEnergyStore? moodEnergyStore,
    WellbeingRepository? wellbeingRepository,
  }) : pauseExecutions = api == null ? null : ApiPauseExecutions(api),
       userStore = userStore ?? EunoraUserStore.shared,
       agendaStore = agendaStore ?? AgendaSessionStore(),
       moodEnergyStore = moodEnergyStore ?? MoodEnergyStore.shared,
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

    this.wellbeingRepository =
        wellbeingRepository ??
        MoodEnergyWellbeingRepository(
          base: EmptyWellbeingRepository(),
          store: this.moodEnergyStore,
        );
  }

  late final HomeRepository homeRepository;
  final ApiClient? api;
  final ApiPauseExecutions? pauseExecutions;
  final ApiFocusSessions? focusSessions;
  final UsageCaptureController? usageCapture;
  final ContextSupportRepository? contextSupport;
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
  final AgendaSessionStore agendaStore;
  final MoodEnergyStore moodEnergyStore;
  late final WellbeingRepository wellbeingRepository;

  factory AppDependencies.forEnvironment() {
    switch (AppConfig.dataMode) {
      case 'api':
        return AppDependencies.forApi();
      case 'demo':
        // Los usuarios recién inscritos comienzan sin un historial inventado.
        // Las cuentas preparadas permiten explorar el recorrido completo.
        final account = LocalAccountStore.shared.activeAccount;
        // En el onboarding la dependencia inicial conserva el escenario de
        // referencia. Una sesión anónima activa empieza sin historial previo.
        final prepared = account?.isPrepared ?? !LocalAnonymousSessionStore.isActive;
        final persona = prepared ? DemoPersona.forEmail(account?.email) : null;
        final taskStore = InMemoryFocusTaskCompletionStore();
        final agendaStore = AgendaSessionStore(
          seedDemo: prepared && persona == null,
          initialItems: persona?.createAgenda(),
        );
        final moodEnergyStore = MoodEnergyStore(
          persistenceKey: 'eunora.wellbeing.${AppConfig.dataMode}.'
              '${LocalAccountStore.shared.activeEmail ?? 'no-session'}',
        );

        final goals = SharedGoalsRepository(
          taskCompletionStore: taskStore,
          seedDemo: prepared && persona == null,
          initialGoals: persona?.goals,
          initialCompletedStepIds: persona?.completedSteps ?? const [],
        );

        final habits = persona != null
            ? InMemoryHabitRepository(persona.createHabits())
            : prepared ? DemoHabitRepository() : EmptyHabitRepository();
        final intentions = InMemoryIntentionRepository(
          prepared
              ? IntentionSelection(
                  categoryId: persona?.intentionCategory ?? DemoStory.intentionCategory,
                  title: persona?.intentionTitle ?? DemoStory.intentionTitle,
                )
              : null,
        );

        final home = IntentionBackedHomeRepository(
          baseRepository: prepared
              ? DemoHomeRepository(
                  goalsRepository: goals,
                  habitRepository: habits,
                  persona: persona,
                )
              : EmptyHomeRepository(habitRepository: habits),
          intentionRepository: intentions,
        );

        final messages = DemoMessagesInterventionsRepository(persona: persona, seed: prepared,
          accountKey: LocalAccountStore.shared.activeEmail);

        final wellbeing = MoodEnergyWellbeingRepository(
          base: prepared ? DemoWellbeingRepository(persona: persona) : EmptyWellbeingRepository(),
          store: moodEnergyStore,
        );

        return AppDependencies(
          homeRepository: home,
          intentionRepository: intentions,
          goalsRepository: goals,
          habitRepository: habits,
          taskCompletionStore: taskStore,
          agendaStore: agendaStore,
          moodEnergyStore: moodEnergyStore,
          wellbeingRepository: wellbeing,
          focusRepository: HomeBackedFocusRepository(
            homeRepository: home,
            goalsRepository: goals,
          ),
          focusPreparationRepository: prepared
              ? DemoFocusPreparationRepository(
                  goalsRepository: goals, persona: persona, moodEnergyStore: moodEnergyStore)
              : EmptyFocusPreparationRepository(),
          analyticsRepository:
              prepared ? DemoAnalyticsRepository(persona: persona) : EmptyAnalyticsRepository(),
          progressRepository: GoalsBackedProgressRepository(
            goalsRepository: goals,
            homeRepository: home,
            baseRepository:
                prepared ? DemoProgressRepository(persona: persona) : EmptyProgressRepository(),
            messagesRepository: messages,
          ),
          messagesInterventionsRepository: messages,
        );

      case 'empty':
        final taskStore = InMemoryFocusTaskCompletionStore();
        final agendaStore = AgendaSessionStore();
        final moodEnergyStore = MoodEnergyStore(
          persistenceKey: 'eunora.wellbeing.${AppConfig.dataMode}',
        );

        final goals = SharedGoalsRepository(taskCompletionStore: taskStore);

        final habits = EmptyHabitRepository();
        final intentions = InMemoryIntentionRepository();

        final home = IntentionBackedHomeRepository(
          baseRepository: EmptyHomeRepository(habitRepository: habits),
          intentionRepository: intentions,
        );

        final messages = EmptyMessagesInterventionsRepository();

        final wellbeing = MoodEnergyWellbeingRepository(
          base: EmptyWellbeingRepository(),
          store: moodEnergyStore,
        );

        return AppDependencies(
          homeRepository: home,
          intentionRepository: intentions,
          goalsRepository: goals,
          habitRepository: habits,
          taskCompletionStore: taskStore,
          agendaStore: agendaStore,
          moodEnergyStore: moodEnergyStore,
          wellbeingRepository: wellbeing,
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

  factory AppDependencies.forApi({
    ApiTransport? transport,
    CredentialStore? credentials,
  }) {
    final http = transport ?? ApiTransport(baseUrl: AppConfig.apiBaseUrl);
    final sessions = AnonymousSessions(
      http,
      credentials ?? SecureCredentialStore(apiBaseUrl: http.baseUrl),
      noticeVersion: AppConfig.privacyNoticeVersion,
    );
    final api = ApiClient(http, sessions);
    final local = LocalContent(api);
    final intentions = ApiIntentionRepository(api, local);
    final goals = ApiGoalsRepository(api, local);
    final tasks = InMemoryFocusTaskCompletionStore();
    final focus = ApiFocusSessions(api, local, goals, tasks);
    final habits = ApiHabitRepository(api, local);
    final settings = ApiSettings(api);
    final mood = MoodEnergyStore(api: api);
    final analytics = ApiAnalyticsRepository(api, mood);
    final support = ApiContextSupport(api);
    final messages = ApiMessagesRepository(api, local, contextSupport: support);
    final home = ApiHomeRepository(
      api,
      local,
      intentions,
      focusSessions: focus,
    );
    return AppDependencies(
      api: api,
      contextSupport: support,
      moodEnergyStore: mood,
      analyticsRepository: analytics,
      wellbeingRepository: MoodEnergyWellbeingRepository(
        base: ApiWellbeingRepository(analytics, mood),
        store: mood,
      ),
      progressRepository: GoalsBackedProgressRepository(
        goalsRepository: goals,
        homeRepository: home,
        periodCountersFromBase: true,
        baseRepository: ApiProgressRepository(analytics),
        messagesRepository: messages,
      ),
      focusSessions: focus,
      usageCapture: UsageCaptureController(
        settings: settings,
        focus: focus,
        uploader: UsageMetricUploader(settings: settings, focus: focus),
      ),
      focusPreparationRepository: ApiFocusPreparationRepository(
        api,
        local,
        goals,
        tasks,
        support: support,
      ),
      taskCompletionStore: tasks,
      homeRepository: home,
      intentionRepository: intentions,
      goalsRepository: goals,
      habitRepository: habits,
      messagesInterventionsRepository: messages,
      agendaStore: ApiAgendaStore(api, local, goals: goals, habits: habits),
    );
  }
}
