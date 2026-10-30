import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app_dependencies.dart';
import 'core/theme/eunora_tokens.dart';
import 'features/focus/focus_page.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/onboarding_account_choice_page.dart';
import 'features/onboarding/onboarding_account_models.dart';
import 'features/onboarding/onboarding_accompaniment_page.dart';
import 'features/onboarding/onboarding_anonymous_profile_page.dart';
import 'features/onboarding/onboarding_create_account_page.dart';
import 'features/onboarding/onboarding_features_page.dart';
import 'features/onboarding/onboarding_permissions_page.dart';
import 'features/onboarding/onboarding_sign_in_page.dart';
import 'features/onboarding/onboarding_welcome_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFFF0F6F8),
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFF7FAF9),
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(EunoraApp(
    dependencies: AppDependencies.forEnvironment(),
    showOnboarding: true,
  ));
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
      MaterialPageRoute(
        builder: (_) => EunoraShell(dependencies: dependencies),
      ),
      (route) => false,
    );
  }

  void _openSignIn(BuildContext context, {bool replace = false}) {
    final route = MaterialPageRoute<void>(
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
    final route = MaterialPageRoute<void>(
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
      MaterialPageRoute<void>(
        builder: (pageContext) => EunoraOnboardingCreateAccountPage(
          onBack: () => Navigator.of(pageContext).pop(),
          onFinished: (result) => _finishOnboarding(pageContext, result),
          onSignIn: () => _openSignIn(pageContext, replace: true),
          onAnonymous: () =>
              _openAnonymousProfile(pageContext, replace: true),
        ),
      ),
    );
  }

  void _openAccountChoice(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pageContext) => EunoraOnboardingAccountChoicePage(
          onBack: () => Navigator.of(pageContext).pop(),
          onCreateAccount: () => _openCreateAccount(pageContext),
          onSignIn: () => _openSignIn(pageContext),
          onContinueWithoutAccount: () =>
              _openAnonymousProfile(pageContext),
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
          ? EunoraOnboardingWelcomePage(
              onFinished: (context) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EunoraOnboardingFeaturesPage(
                      onBack: () => Navigator.of(context).pop(),
                      onFinished: (context) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EunoraOnboardingPermissionsPage(
                              onBack: () => Navigator.of(context).pop(),
                              onFinished: (context) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EunoraOnboardingAccompanimentPage(
                                      onBack: () =>
                                          Navigator.of(context).pop(),
                                      onFinished: (context, _) {
                                        _openAccountChoice(context);
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            )
          : EunoraShell(dependencies: dependencies),
    );
  }
}

/// El controlador de navegación no pertenece a ninguna pantalla.
/// Las futuras pestañas se agregan aquí sin alterar los widgets de Inicio.
class EunoraShell extends StatefulWidget {
  const EunoraShell({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<EunoraShell> createState() => _EunoraShellState();
}

class _EunoraShellState extends State<EunoraShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    if (index == 0 || index == 1) {
      setState(() => _selectedIndex = index);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
            '${['Inicio', 'Enfoque', 'Analítica', 'Perfil'][index]}: '
            'pantalla pendiente.',
          ),
          duration: const Duration(seconds: 2),
        ));
    }
  }

  @override
  Widget build(BuildContext context) => switch (_selectedIndex) {
    1 => EunoraFocusPage(
        repository: widget.dependencies.focusRepository,
        preparationRepository:
            widget.dependencies.focusPreparationRepository,
        onTabSelected: _selectTab,
        onGoHome: () => _selectTab(0),
      ),
    _ => EunoraHomePage(
        repository: widget.dependencies.homeRepository,
        onTabSelected: _selectTab,
      ),
  };
}
