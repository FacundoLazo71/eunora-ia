part of '../profile_pages.dart';

class EunoraAccountPage extends StatefulWidget {
  const EunoraAccountPage({super.key, this.onTabSelected, this.userStore});

  final ValueChanged<int>? onTabSelected;
  final EunoraUserStore? userStore;

  @override
  State<EunoraAccountPage> createState() => _EunoraAccountPageState();
}

class _EunoraAccountPageState extends State<EunoraAccountPage> {
  late final EunoraUserStore _userStore;

  String get displayName => _userStore.displayName;
  bool get hasAccount => _userStore.hasAccount;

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

  Route<EunoraOnboardingAccountResult> _signInRoute() =>
      MaterialPageRoute<EunoraOnboardingAccountResult>(
        builder: (pageContext) => EunoraOnboardingSignInPage(
          onBack: () => Navigator.pop(pageContext),
          onFinished: (result) => Navigator.pop(pageContext, result),
        ),
      );

  Future<void> _openSignIn() async {
    final result = await Navigator.push(context, _signInRoute());
    if (!mounted || result == null) return;
    _userStore.setHasAccount(true);
    final name = result.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      _userStore.setDisplayName(name);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sesión iniciada en modo demostración.')),
    );
  }

  Future<void> _openCreateAccount() async {
    final result = await Navigator.push<EunoraOnboardingAccountResult>(
      context,
      MaterialPageRoute<EunoraOnboardingAccountResult>(
        builder: (pageContext) => EunoraOnboardingCreateAccountPage(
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
      const SnackBar(content: Text('Cuenta creada en modo demostración.')),
    );
  }

  @override
  Widget build(BuildContext context) => _ProfileSubpage(
    title: 'Cuenta y acceso',
    subtitle: 'Tú eliges cómo usar Eunora.',
    onTabSelected: widget.onTabSelected,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Tu nombre en Eunora'),
        const SizedBox(height: 8),

        // Tarjeta del nombre.
        _AccountNameCard(
          name: displayName,
          onEdit: () async {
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
            }
          },
        ),

        const SizedBox(height: 18),

        // Tarjeta verde: estado de la cuenta.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FCF8),
            border: Border.all(color: const Color(0xFF83D9C4)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFC7F0E2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 9, color: Color(0xFF61BE9E)),
                    SizedBox(width: 6),
                    Text(
                      'Activo ahora',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: Color(0xFF19796F),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: Color(0xFFDDF8F1),
                    child: Icon(
                      Icons.person_outline,
                      size: 28,
                      color: Color(0xFF08796F),
                    ),
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasAccount
                              ? 'Tu progreso está respaldado'
                              : 'Estás usando Eunora sin cuenta',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: EunoraTokens.blue700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          hasAccount
                              ? 'La sesión está activa en modo demostración.'
                              : 'Tus datos se guardan en este dispositivo.',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            color: EunoraTokens.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Tarjeta morada: crear cuenta o iniciar sesión.
        if (!hasAccount)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F5FF),
              border: Border.all(color: const Color(0xFFB9A8FF)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 23,
                      backgroundColor: Color(0xFFEEE8FF),
                      child: Icon(
                        Icons.cloud_outlined,
                        size: 27,
                        color: Color(0xFF8C74D5),
                      ),
                    ),
                    SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¿Quieres respaldar tu progreso?',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: EunoraTokens.blue700,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Crea una cuenta para conservar tus datos y acceder desde otros dispositivos.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              height: 1.3,
                              color: EunoraTokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: FilledButton(
                          onPressed: _openCreateAccount,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF8C74D5),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Crear cuenta',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: OutlinedButton(
                          onPressed: _openSignIn,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF7862C5),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            side: const BorderSide(color: Color(0xFF9D87E7)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Iniciar sesión',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

        if (hasAccount) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _userStore.setHasAccount(false),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cerrar sesión de demostración'),
          ),
        ],

        const SizedBox(height: 18),

        // Tarjeta azul: privacidad.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEDF7FC),
            border: Border.all(color: const Color(0xFF75B9DA)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: Color(0xFFCBEAFF),
                child: Icon(
                  Icons.shield_outlined,
                  size: 27,
                  color: Color(0xFF449BC7),
                ),
              ),
              SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Privacidad primero',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: EunoraTokens.blue700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tu correo no es obligatorio. Puedes seguir usando Eunora sin registrarte.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        height: 1.25,
                        color: EunoraTokens.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Enlace inferior sin borde redondeado.
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showMessage(
            context,
            'Cuenta opcional',
            'Una cuenta permite respaldar y sincronizar tu progreso.',
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '¿Qué cambia al crear una cuenta?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: Color(0xFF8C74D5),
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: Color(0xFF8C74D5)),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: Color(0xFFDCE6E5)),
      ],
    ),
  );
}
