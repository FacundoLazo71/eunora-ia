import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app_dependencies.dart';
import 'core/theme/eunora_tokens.dart';
import 'features/analytics/analytics_page.dart';
import 'features/focus/focus_page.dart';
import 'features/home/home_page.dart';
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

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFFF0F6F8),
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFF7FAF9),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(
    EunoraApp(
      dependencies: AppDependencies.forEnvironment(),
      showOnboarding: true,
    ),
  );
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
    EunoraOnboardingAccountResult _,
  ) {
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

  void _selectTab(int index) {
    if (index == 0 || index == 1 || index == 2) {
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
      onTabSelected: _selectTab,
    ),
    _ => EunoraHomePage(
      repository: widget.dependencies.homeRepository,
      onTabSelected: _selectTab,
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
