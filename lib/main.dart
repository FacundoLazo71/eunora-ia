import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app_dependencies.dart';
import 'core/config/app_config.dart';
import 'core/api/api_agenda_store.dart';
import 'core/api/local_content.dart';
import 'core/theme/eunora_tokens.dart';
import 'features/agenda/agenda_models.dart';
import 'features/agenda/agenda_page.dart';
import 'features/analytics/analytics_page.dart';
import 'features/analytics/analytics_interventions_page.dart';
import 'features/analytics/analytics_progress_page.dart';
import 'features/analytics/analytics_times_page.dart';
import 'features/analytics/analytics_wellbeing_page.dart';
import 'features/analytics/data/demo_wellbeing_repository.dart';
import 'features/analytics/domain/wellbeing_data.dart';
import 'features/focus/focus_page.dart';
import 'features/home/home_page.dart';
import 'features/home/mi_intencion_page.dart';
import 'features/home/data/mood_energy_store.dart';
import 'features/home/registrar_animo_energia_page.dart';
import 'features/analytics/mis_habitos_page.dart';
import 'features/onboarding/onboarding_account_choice_page.dart';
import 'features/onboarding/onboarding_account_models.dart';
import 'features/onboarding/onboarding_accompaniment_page.dart';
import 'features/onboarding/onboarding_anonymous_profile_page.dart';
import 'features/onboarding/onboarding_create_account_page.dart';
import 'features/onboarding/onboarding_features_page.dart';
import 'features/onboarding/onboarding_permissions_page.dart';
import 'features/onboarding/onboarding_sign_in_page.dart';
import 'features/onboarding/onboarding_transition.dart';
import 'features/onboarding/onboarding_welcome_page.dart';
import 'features/pause/pause_catalog_page.dart';
import 'features/profile/profile_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFFF0F6F8),
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFF7FAF9),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  final dependencies = AppDependencies.forEnvironment();
  var showOnboarding = true;
  final api = dependencies.api;
  if (api != null) {
    try {
      showOnboarding = !await api.sessions.restore();
    } catch (_) {
      // Preserve the credential and allow an explicit retry from onboarding.
      showOnboarding = true;
    }
  }
  runApp(EunoraApp(dependencies: dependencies, showOnboarding: showOnboarding));
}

class EunoraApp extends StatelessWidget {
  const EunoraApp({
    super.key,
    required this.dependencies,
    this.showOnboarding = false,
  });

  final AppDependencies dependencies;
  final bool showOnboarding;

  void _finishOnboarding(
    BuildContext context,
    EunoraOnboardingAccountResult result,
  ) {
    final name = result.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      dependencies.userStore.setDisplayName(name);
    }
    dependencies.userStore.setHasAccount(
      result.mode != EunoraAccountMode.anonymous,
    );
    Navigator.of(context).pushAndRemoveUntil(
      eunoraOnboardingRoute(
        builder: (_) => EunoraShell(dependencies: dependencies),
      ),
      (route) => false,
    );
  }

  void _openSignIn(BuildContext context, {bool replace = false}) {
    final route = eunoraOnboardingRoute<void>(
      builder: (pageContext) => EunoraOnboardingSignInPage(
        onBack: () => Navigator.of(pageContext).pop(),
        onFinished: (result) => _finishOnboarding(pageContext, result),
      ),
    );
    if (replace) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  void _openAnonymousProfile(BuildContext context, {bool replace = false}) {
    final route = eunoraOnboardingRoute<void>(
      builder: (pageContext) => EunoraOnboardingAnonymousProfilePage(
        onConnect: dependencies.api == null
            ? null
            : () async {
                await dependencies.api!.sessions.connect();
              },
        onBack: () => Navigator.of(pageContext).pop(),
        onFinished: (result) => _finishOnboarding(pageContext, result),
      ),
    );
    if (replace) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  void _openCreateAccount(BuildContext context) {
    Navigator.of(context).push(
      eunoraOnboardingRoute<void>(
        builder: (pageContext) => EunoraOnboardingCreateAccountPage(
          onBack: () => Navigator.of(pageContext).pop(),
          onFinished: (result) => _finishOnboarding(pageContext, result),
          onSignIn: () => _openSignIn(pageContext, replace: true),
          onAnonymous: () => _openAnonymousProfile(pageContext, replace: true),
        ),
      ),
    );
  }

  void _openAccountChoice(BuildContext context) {
    if (dependencies.api != null) {
      _openAnonymousProfile(context);
      return;
    }
    Navigator.of(context).push(
      eunoraOnboardingRoute<void>(
        builder: (pageContext) => EunoraOnboardingAccountChoicePage(
          onBack: () => Navigator.of(pageContext).pop(),
          onCreateAccount: () => _openCreateAccount(pageContext),
          onSignIn: () => _openSignIn(pageContext),
          onContinueWithoutAccount: () => _openAnonymousProfile(pageContext),
        ),
      ),
    );
  }

  void _openAccompaniment(BuildContext context) {
    Navigator.of(context).push(
      eunoraOnboardingRoute<void>(
        builder: (pageContext) => EunoraOnboardingAccompanimentPage(
          onBack: () => Navigator.of(pageContext).pop(),
          onFinished: (pageContext, _) => _openAccountChoice(pageContext),
        ),
      ),
    );
  }

  void _openPermissions(BuildContext context) {
    Navigator.of(context).push(
      eunoraOnboardingRoute<void>(
        builder: (pageContext) => EunoraOnboardingPermissionsPage(
          onBack: () => Navigator.of(pageContext).pop(),
          onFinished: _openAccompaniment,
        ),
      ),
    );
  }

  void _openFeatures(BuildContext context) {
    Navigator.of(context).push(
      eunoraOnboardingRoute<void>(
        builder: (pageContext) => EunoraOnboardingFeaturesPage(
          onBack: () => Navigator.of(pageContext).pop(),
          onFinished: _openPermissions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eunora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: EunoraTokens.brandTeal,
          surface: EunoraTokens.surface,
        ),
      ),
      home: showOnboarding
          ? EunoraOnboardingWelcomePage(onFinished: _openFeatures)
          : EunoraShell(dependencies: dependencies),
    );
  }
}

/// Controlador de navegación entre Inicio, Enfoque y Analítica.
/// Las rutas secundarias se cierran antes de cambiar de pestaña para evitar
/// que una pantalla hija permanezca encima de la sección seleccionada.
class EunoraShell extends StatefulWidget {
  const EunoraShell({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<EunoraShell> createState() => _EunoraShellState();
}

class _EunoraShellState extends State<EunoraShell> {
  int _selectedIndex = 0;
  final MoodEnergyStore _moodEnergyStore = MoodEnergyStore.shared;
  late final AgendaSessionStore _agendaStore = widget.dependencies.api == null
      ? AgendaSessionStore(seedDemo: AppConfig.dataMode == 'demo')
      : ApiAgendaStore(
          widget.dependencies.api!,
          LocalContent(widget.dependencies.api!),
        );

  void _selectTab(int index) {
    if (index == 0 || index == 1 || index == 2 || index == 3) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      if (index == _selectedIndex) return;
      setState(() => _selectedIndex = index);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${['Inicio', 'Enfoque', 'Analítica', 'Perfil'][index]}: '
              'pantalla pendiente.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<bool> _isAnalyticsDemo() async {
    try {
      return (await widget.dependencies.analyticsRepository.loadSummary())
          .isDemo;
    } catch (_) {
      return false;
    }
  }

  WellbeingRepository _wellbeingRepository(bool demo) =>
      MoodEnergyWellbeingRepository(
        base: demo ? DemoWellbeingRepository() : EmptyWellbeingRepository(),
        store: _moodEnergyStore,
      );

  void _openAnalyticsSection(String section) {
    if (!mounted) return;
    if (section == 'Resumen') {
      _selectTab(2);
    } else if (section == 'Tiempos') {
      _openFocusTimes();
    } else if (section == 'Bienestar') {
      _openConsciousUse();
    } else if (section == 'Progreso') {
      _openProgressFromShortcut();
    }
  }

  // Mantiene las dependencias compartidas al navegar desde Inicio hacia 03.6.
  // La ruta se apila sobre Tiempos/Bienestar para conservar la flecha Volver.
  Future<void> _openProgressFromShortcut() async {
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsProgressPage(
          repository: widget.dependencies.progressRepository,
          goalsRepository: widget.dependencies.goalsRepository,
          homeRepository: widget.dependencies.homeRepository,
          habitRepository: widget.dependencies.habitRepository,
          messagesInterventionsRepository:
              widget.dependencies.messagesInterventionsRepository,
          onTabSelected: _selectTab,
          onSelectSection: _openAnalyticsSection,
        ),
      ),
    );
  }

  Future<void> _openFocusTimes() async {
    final demo = await _isAnalyticsDemo();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsTimesPage(
          isDemo: demo,
          onTabSelected: _selectTab,
          onSelectSection: _openAnalyticsSection,
        ),
      ),
    );
  }

  Future<void> _openConsciousUse() async {
    final demo = await _isAnalyticsDemo();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsWellbeingPage(
          repository: _wellbeingRepository(demo),
          moodEnergyStore: _moodEnergyStore,
          onTabSelected: _selectTab,
          onSelectSection: _openAnalyticsSection,
        ),
      ),
    );
  }

  Future<void> _openMoodEnergy() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EunoraRegistrarAnimoEnergiaPage(
          store: _moodEnergyStore,
          onTabSelected: _selectTab,
        ),
      ),
    );
  }

  Future<void> _openIntention() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EunoraMiIntencionPage(
          repository: widget.dependencies.intentionRepository,
        ),
      ),
    );
  }

  Future<void> _openAgenda() async {
    try {
      await _agendaStore.load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No pudimos cargar tu agenda. Intenta nuevamente.'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAgendaPage(
          onTabSelected: _selectTab,
          store: _agendaStore,
          goalsRepository: widget.dependencies.goalsRepository,
        ),
      ),
    );
  }

  Future<void> _openPause() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const EunoraPauseCatalogPage()),
    );
  }

  Future<void> _openInterventionsHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsInterventionsPage(
          repository: widget.dependencies.messagesInterventionsRepository,
          onTabSelected: _selectTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => switch (_selectedIndex) {
    1 => EunoraFocusPage(
      repository: widget.dependencies.focusRepository,
      preparationRepository: widget.dependencies.focusPreparationRepository,
      taskCompletionStore: widget.dependencies.taskCompletionStore,
      onTabSelected: _selectTab,
      onGoHome: () => _selectTab(0),
    ),
    2 => EunoraAnalyticsPage(
      repository: widget.dependencies.analyticsRepository,
      goalsRepository: widget.dependencies.goalsRepository,
      progressRepository: widget.dependencies.progressRepository,
      homeRepository: widget.dependencies.homeRepository,
      habitRepository: widget.dependencies.habitRepository,
      messagesInterventionsRepository:
          widget.dependencies.messagesInterventionsRepository,
      wellbeingRepository: _wellbeingRepository(AppConfig.dataMode == 'demo'),
      moodEnergyStore: _moodEnergyStore,
      onTabSelected: _selectTab,
    ),
    3 => EunoraProfilePage(
      onTabSelected: _selectTab,
      userStore: widget.dependencies.userStore,
      onOpenInterventionsHistory: _openInterventionsHistory,
    ),
    _ => EunoraHomePage(
      repository: widget.dependencies.homeRepository,
      agendaStore: widget.dependencies.api == null ? _agendaStore : null,
      onTabSelected: _selectTab,
      onOpenFocusTimes: _openFocusTimes,
      onOpenMoodEnergy: _openMoodEnergy,
      moodEnergyStore: _moodEnergyStore,
      userStore: widget.dependencies.userStore,
      onOpenConsciousUse: _openConsciousUse,
      onOpenAgenda: _openAgenda,
      onOpenPause: _openPause,
      onOpenIntention: _openIntention,
      onOpenHabits: () async {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (pageContext) => EunoraMisHabitosPage(
              repository: widget.dependencies.habitRepository,
              goalsRepository: widget.dependencies.goalsRepository,
              onTabSelected: _selectTab,
              onBack: () => Navigator.of(pageContext).pop(),
            ),
          ),
        );
      },
    ),
  };
}
