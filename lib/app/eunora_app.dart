import 'package:flutter/material.dart';

import '../core/theme/eunora_tokens.dart';
import '../core/api/api_client.dart';
import '../core/api/api_settings.dart';
import '../core/config/app_config.dart';
import '../core/usage/usage_capture_widgets.dart';
import '../features/auth/auth.dart';
import '../features/onboarding/onboarding.dart';
import 'app_dependencies.dart';
import 'eunora_shell.dart';
import 'api_onboarding_gate.dart';
import '../core/theme/eunora_typography.dart';

class EunoraApp extends StatefulWidget {
  const EunoraApp({
    super.key,
    required this.dependencies,
    this.showOnboarding = false,
  });

  final AppDependencies dependencies;
  final bool showOnboarding;

  @override
  State<EunoraApp> createState() => _EunoraAppState();
}

class _EunoraAppState extends State<EunoraApp> {
  AppDependencies get dependencies => widget.dependencies;
  Future<bool>? _restoration;
  int _sessionRevision = 0;
  EunoraAccompanimentPreferences? _accompaniment;
  AppDependencies? _localDataDependencies;
  late final Future<void> _localRestoration;
  bool _localAuthenticated = false;
  String? _localIdentity;
  bool _signedOutInThisLaunch = false;

  Widget _product() {
    final active = _localDataDependencies ?? dependencies;
    final base = EunoraShell(dependencies: active);
    final capture = active.usageCapture;
    final shell = capture == null
        ? base
        : UsageCaptureGate(controller: capture, child: base);
    return active.api == null
        ? shell
        : ApiOnboardingGate(
            settings: ApiSettings(dependencies.api!),
            usageCapture: capture,
            child: shell,
          );
  }

  @override
  void initState() {
    super.initState();
    _localRestoration = dependencies.api == null && widget.showOnboarding
        ? _restoreLocalAccount()
        : Future<void>.value();
    if (dependencies.api == null && widget.showOnboarding) {
      dependencies.userStore.addListener(_onLocalAccountChanged);
    }
    _restoration = dependencies.api == null ? null : _restoreSession();
    dependencies.api?.sessions.addListener(_sessionChanged);
  }

  @override
  void dispose() {
    dependencies.api?.sessions.removeListener(_sessionChanged);
    dependencies.userStore.removeListener(_onLocalAccountChanged);
    super.dispose();
  }

  Future<void> _restoreLocalAccount() async {
    await dependencies.userStore.ready;
    final account = await LocalAccountStore.shared.restore();
    if (account != null) {
      _localAuthenticated = true;
      _localIdentity = account.email;
      _localDataDependencies = AppDependencies.forEnvironment();
      dependencies.userStore.setDisplayName(account.displayName);
      dependencies.userStore.setHasAccount(true);
      return;
    }
    // La sesión anónima se recupera solo si realmente se eligió entrar
    // sin cuenta. Un nombre suelto de una sesión anterior no autentica.
    final anonymousName = await LocalAnonymousSessionStore.restore();
    if (anonymousName != null) {
      _localAuthenticated = true;
      _localIdentity = 'anonymous';
      _localDataDependencies = AppDependencies.forEnvironment();
      dependencies.userStore.setDisplayName(anonymousName);
    } else {
      _localAuthenticated = false;
      _localIdentity = null;
    }
    dependencies.userStore.setHasAccount(false);
  }

  void _onLocalAccountChanged() {
    if (!mounted || !_localAuthenticated) return;
    final current = LocalAccountStore.shared.activeAccount;
    if (current != null) {
      // Pasar de acceso anónimo a cuenta desde Perfil: recargar repositorios
      // de la nueva identidad sin mezclar agenda, hábitos ni estadísticas.
      if (_localIdentity != current.email) {
        setState(() {
          _localIdentity = current.email;
          _localDataDependencies = AppDependencies.forEnvironment();
          _sessionRevision++;
        });
      }
      return;
    }
    if (dependencies.userStore.sessionEnded ||
        (_localIdentity != 'anonymous' && !dependencies.userStore.hasAccount)) {
      setState(() {
        _localAuthenticated = false;
        _localIdentity = null;
        _localDataDependencies = null;
        _signedOutInThisLaunch = true;
        _sessionRevision++;
      });
    }
  }

  void _sessionChanged() {
    if (!mounted) return;
    setState(() {
      _sessionRevision++;
      _restoration = _restoreSession();
    });
  }

  void _retry() => setState(() {
    _restoration = _restoreSession();
  });

  Future<bool> _restoreSession() {
    final result = _restoreWithLocalFocus();
    // Notifications may precede the FutureBuilder frame; its error still propagates.
    result.ignore();
    return result;
  }

  Future<bool> _restoreWithLocalFocus() async {
    try {
      return await dependencies.api!.sessions.restore();
    } on ApiException catch (e) {
      // A saved focus may be used locally while the network is unavailable.
      // Authentication failures still use the existing recovery screen.
      if (e is! SessionRecoveryException &&
          (e.status == null || e.status! >= 500 || e.status == 429) &&
          dependencies.focusSessions != null) {
        await dependencies.focusSessions!.restore();
        if (dependencies.focusSessions!.recoverable) return true;
      }
      rethrow;
    }
  }

  Future<void> _startNew(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Comenzar con otro perfil?'),
        content: const Text(
          'Se descartará la credencial de este dispositivo. Los datos del perfil anterior no se borrarán del servidor y no podrás recuperarlos sin otra credencial. Los títulos y notas locales no se transfieren al nuevo perfil.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Comenzar otro perfil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await dependencies.api!.sessions.startNew();
      await ApiSettings(dependencies.api!).completeOnboarding();
      if (mounted) _sessionChanged();
    } catch (_) {
      if (mounted) _retry();
    }
  }

  Widget _sessionHome() => FutureBuilder<bool>(
    future: _restoration,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError) {
        final error = snapshot.error;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'No pudimos recuperar tu sesión',
                      style: TextStyle(fontSize: 22),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      error is ApiException ? error.message : 'No pudimos acceder a la sesión guardada. Conservamos la credencial para que puedas reintentar.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _retry,
                      child: const Text('Reintentar'),
                    ),
                    if (dependencies.api!.sessions.canStartNew)
                      TextButton(
                        onPressed: () => _startNew(context),
                        child: const Text('Comenzar otro perfil'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
      return snapshot.data == true
          ? _product()
          : EunoraOnboardingWelcomePage(onFinished: _openFeatures);
    },
  );

  Future<void> _finishOnboarding(
    BuildContext context,
    EunoraOnboardingAccountResult result,
  ) async {
    if (dependencies.api == null) {
      if (result.mode == EunoraAccountMode.anonymous) {
        await LocalAccountStore.shared.signOut();
        await LocalAnonymousSessionStore.save(result.displayName!);
        _localIdentity = 'anonymous';
      } else {
        await LocalAnonymousSessionStore.clear();
        _localIdentity = LocalAccountStore.shared.activeEmail;
      }
      _localAuthenticated = true;
      _localDataDependencies = AppDependencies.forEnvironment();
    }
    if (!mounted || !context.mounted) return;
    final name = result.displayName?.trim();
    dependencies.userStore.setHasAccount(
      dependencies.api == null && result.mode != EunoraAccountMode.anonymous,
    );
    if (name != null && name.isNotEmpty) {
      dependencies.userStore.setDisplayName(name);
    }
    Navigator.of(context).pushAndRemoveUntil(
      eunoraOnboardingRoute(builder: (_) => _product()),
      (route) => false,
    );
  }

  void _openSignIn(BuildContext context, {bool replace = false}) {
    final route = eunoraOnboardingRoute<void>(
      builder: (pageContext) => EunoraOnboardingSignInPage(
        allowGoogleSignIn: dependencies.api != null,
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
                final choice = _accompaniment;
                await ApiSettings(dependencies.api!).prepareOnboarding({
                  'frequency': choice?.frequency.name ?? 'balanced',
                  'improvement_areas': [
                    switch (choice?.intention) {
                      EunoraCareIntention.appTime =>
                        'social_media_relationship',
                      EunoraCareIntention.sleep => 'rest',
                      EunoraCareIntention.emotions => 'wellbeing',
                      _ => 'focus',
                    },
                  ],
                  'time_zone': AppConfig.timeZone,
                });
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
          allowGoogleSignIn: dependencies.api != null,
          allowAnonymous: true,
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
          allowAnonymous: true,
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
          showEmotionLogging: dependencies.api == null,
          onBack: () => Navigator.of(pageContext).pop(),
          onFinished: (pageContext, preferences) {
            _accompaniment = preferences;
            _openAccountChoice(pageContext);
          },
        ),
      ),
    );
  }

  void _openPermissions(BuildContext context) {
    Navigator.of(context).push(
      eunoraOnboardingRoute<void>(
        builder: (pageContext) => dependencies.api != null
            ? Scaffold(
                appBar: AppBar(title: const Text('Permisos del dispositivo')),
                body: SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const UsageAccessTile(),
                      const ListTile(
                        title: Text('Notificaciones'),
                        subtitle: Text(
                          'Los recordatorios estarán disponibles más adelante. La captura de uso muestra su propio aviso de servicio en Android.',
                        ),
                      ),
                      const ListTile(
                        title: Text('Calendario externo'),
                        subtitle: Text(
                          'Fuera de esta versión. Puedes usar la agenda propia.',
                        ),
                      ),
                      const Text(
                        'Los consentimientos de procesamiento y entrenamiento se eligen por separado después de crear tu sesión anónima.',
                      ),
                      FilledButton(
                        key: const Key('permissions-continue-button'),
                        onPressed: () => _openAccompaniment(pageContext),
                        child: const Text('Continuar'),
                      ),
                    ],
                  ),
                ),
              )
            : EunoraOnboardingPermissionsPage(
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
      key: ValueKey(_sessionRevision),
      title: 'Eunora',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: EunoraTypography.fontFamily,
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),

        colorScheme: ColorScheme.fromSeed(
          seedColor: EunoraTokens.brandTeal,
          surface: EunoraTokens.surface,
        ),

        textTheme: const TextTheme(
          headlineSmall: EunoraTypography.pageTitleStyle,
          titleLarge: EunoraTypography.sectionTitleStyle,
          titleMedium: EunoraTypography.cardTitleStyle,
          bodyLarge: EunoraTypography.bodyStyle,
          bodyMedium: EunoraTypography.secondaryStyle,
          bodySmall: EunoraTypography.captionStyle,
          labelLarge: EunoraTypography.cardTitleStyle,
          labelMedium: EunoraTypography.secondaryStyle,
          labelSmall: EunoraTypography.captionStyle,
        ),
      ),

      home: dependencies.api != null
          ? _sessionHome()
          : widget.showOnboarding
          ? FutureBuilder<void>(
              future: _localRestoration,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return const Scaffold(
                    body: Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No pudimos abrir tus cuentas guardadas.'),
                      ),
                    ),
                  );
                }
                if (_localAuthenticated) return _product();
                if (_signedOutInThisLaunch) {
                  return EunoraOnboardingAccountChoicePage(
                    allowAnonymous: true,
                    onBack: () => setState(() => _signedOutInThisLaunch = false),
                    onCreateAccount: () => _openCreateAccount(context),
                    onSignIn: () => _openSignIn(context),
                    onContinueWithoutAccount: () => _openAnonymousProfile(context),
                  );
                }
                return EunoraOnboardingWelcomePage(onFinished: _openFeatures);
              },
            )
          : EunoraShell(dependencies: dependencies),
    );
  }
}
