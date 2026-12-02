part of '../profile.dart';

class EunoraAccountPage extends StatefulWidget {
  const EunoraAccountPage({
    super.key,
    this.onTabSelected,
    this.userStore,
    this.sessions,
  });

  final ValueChanged<int>? onTabSelected;
  final EunoraUserStore? userStore;
  final AnonymousSessions? sessions;

  @override
  State<EunoraAccountPage> createState() => _EunoraAccountPageState();
}

class _EunoraAccountPageState extends State<EunoraAccountPage> {
  // Estado y datos derivados.
  late final EunoraUserStore _userStore;

  String get displayName => _userStore.displayName;
  bool get hasAccount => _userStore.hasAccount;

  // Ciclo de vida.
  @override
  void initState() {
    super.initState();
    _userStore = widget.userStore ?? EunoraUserStore.shared;
    _userStore.addListener(_handleUserChanged);
  }

  @override
  void dispose() {
    _userStore.removeListener(_handleUserChanged);
    super.dispose();
  }

  void _handleUserChanged() {
    if (mounted) setState(() {});
  }

  // Navegación y acciones del usuario.
  Route<EunoraOnboardingAccountResult> _signInRoute() =>
      MaterialPageRoute<EunoraOnboardingAccountResult>(
        builder: (pageContext) => EunoraOnboardingSignInPage(
          allowGoogleSignIn: widget.sessions != null,
          onBack: () => Navigator.pop(pageContext),
          onFinished: (result) => Navigator.pop(pageContext, result),
        ),
      );

  Future<void> _openSignIn() async {
    final result = await Navigator.push(context, _signInRoute());
    if (!mounted || result == null) return;
    // El flujo de acceso puede convertir una sesión anónima en registrada.
    _userStore.setHasAccount(true);
    final name = result.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      _userStore.setDisplayName(name);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Has iniciado sesión correctamente.')),
    );
  }

  Future<void> _openCreateAccount() async {
    final result = await Navigator.push<EunoraOnboardingAccountResult>(
      context,
      MaterialPageRoute<EunoraOnboardingAccountResult>(
        builder: (pageContext) => EunoraOnboardingCreateAccountPage(
          allowGoogleSignIn: widget.sessions != null,
          allowAnonymous: widget.sessions != null,
          onBack: () => Navigator.pop(pageContext),
          onFinished: (account) => Navigator.pop(pageContext, account),
          onSignIn: () =>
              Navigator.pushReplacement(pageContext, _signInRoute()),
          onAnonymous: () => Navigator.pop(pageContext),
        ),
      ),
    );
    if (!mounted || result == null) return;
    _userStore.setHasAccount(true);
    final name = result.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      _userStore.setDisplayName(name);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tu cuenta se creó correctamente.')),
    );
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: displayName);

    final nextName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar nombre'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (nextName != null && nextName.isNotEmpty && mounted) {
      _userStore.setDisplayName(nextName);
      if (hasAccount) {
        await LocalAccountStore.shared.updateDisplayName(_userStore.displayName);
      } else {
        await LocalAnonymousSessionStore.save(_userStore.displayName);
      }
    }
  }

  Future<void> _signOut() async {
    await LocalAccountStore.shared.signOut();
    await LocalAnonymousSessionStore.clear();
    if (!mounted) return;
    _userStore.endLocalSession();
  }

  void _showAccountInfo() {
    _showMessage(
      context,
      'Tu cuenta',
      'Tu perfil y tus preferencias están disponibles en este dispositivo.',
    );
  }

  // Composición visual de la página.
  @override
  Widget build(BuildContext context) => widget.sessions != null
      ? _AnonymousSessionPage(
          sessions: widget.sessions!,
          onTabSelected: widget.onTabSelected,
        )
      : _ProfileSubpage(
          title: 'Cuenta y acceso',
          subtitle: 'Administra tus datos de acceso.',
          onTabSelected: widget.onTabSelected,
          child: _AccountContent(
            displayName: displayName,
            email: LocalAccountStore.shared.activeEmail,
            hasAccount: hasAccount,
            onEditName: _editName,
            onCreateAccount: _openCreateAccount,
            onSignIn: _openSignIn,
            onSignOut: _signOut,
            onShowAccountInfo: _showAccountInfo,
          ),
        );
}
