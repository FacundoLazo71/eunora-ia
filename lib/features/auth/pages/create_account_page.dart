import 'package:flutter/material.dart';

import '../../../core/theme/eunora_typography.dart';
import '../domain/auth_account_models.dart';
import '../data/local_account_store.dart';
import '../widgets/auth_account_widgets.dart';

class EunoraOnboardingCreateAccountPage extends StatefulWidget {
  const EunoraOnboardingCreateAccountPage({
    super.key,
    this.onBack,
    required this.onFinished,
    required this.onSignIn,
    required this.onAnonymous,
    this.onGoogleSignIn,
    this.allowGoogleSignIn = true,
    this.allowAnonymous = true,
    this.accountStore,
  });

  final VoidCallback? onBack;
  final ValueChanged<EunoraOnboardingAccountResult> onFinished;
  final VoidCallback onSignIn;
  final VoidCallback onAnonymous;
  final EunoraGoogleSignInHandler? onGoogleSignIn;
  final bool allowGoogleSignIn;
  final bool allowAnonymous;
  final LocalAccountStore? accountStore;

  @override
  State<EunoraOnboardingCreateAccountPage> createState() =>
      _EunoraOnboardingCreateAccountPageState();
}

class _EunoraOnboardingCreateAccountPageState
    extends State<EunoraOnboardingCreateAccountPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _acceptedTerms = false;
  bool _showPassword = false;
  bool _showConfirmation = false;
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmation = _confirmController.text;

    String? validationError;
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmation.isEmpty) {
      validationError = 'Completa todos los campos para continuar.';
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      validationError = 'Ingresa un correo electrónico válido.';
    } else if (password.length < 6) {
      validationError = 'La contraseña debe tener al menos 6 caracteres.';
    } else if (password != confirmation) {
      validationError = 'Las contraseñas no coinciden.';
    } else if (!_acceptedTerms) {
      validationError = 'Acepta la política de privacidad para continuar.';
    }

    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }

    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      final account = await (widget.accountStore ?? LocalAccountStore.shared)
          .register(name, email, password);
      if (!mounted) return;
      widget.onFinished(EunoraOnboardingAccountResult(
        mode: EunoraAccountMode.email,
        displayName: account.displayName,
        email: account.email,
      ));
    } on LocalAccountException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No pudimos crear tu cuenta. Inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _finishWithGoogle() async {
    FocusScope.of(context).unfocus();
    final handler = widget.onGoogleSignIn;
    final result = handler == null
        ? const EunoraOnboardingAccountResult(mode: EunoraAccountMode.google)
        : await handler();
    if (!mounted || result == null) return;

    final shouldContinue = await showEunoraGoogleSessionDialog(
      context,
      simulated: handler == null,
    );
    if (mounted && shouldContinue) widget.onFinished(result);
  }

  void _showLegalInformation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Privacidad y términos'),
        content: const Text(
          'Tus datos se guardan en este dispositivo y puedes gestionar '
          'tu nombre, tus preferencias y el acceso a tu cuenta desde Perfil.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EunoraAccountBackdrop(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth < 360 ? 18.0 : 22.0;
          final compact = constraints.maxHeight < 720;

          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Transform.translate(
                    offset: const Offset(-11, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: EunoraAccountBackButton(onPressed: widget.onBack),
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 23),
                  Text(
                    'Crear cuenta',
                    textAlign: TextAlign.center,
                    style: EunoraTypography.pageTitleStyle.copyWith(
                      color: EunoraAccountColors.title,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Organiza tus objetivos y sigue tu progreso personal.',
                    textAlign: TextAlign.center,
                    style: EunoraTypography.sectionTitleStyle.copyWith(
                      color: EunoraAccountColors.secondary,
                    ),
                  ),
                  SizedBox(height: compact ? 20 : 32),
                  EunoraAccountField(
                    fieldKey: const Key('create-name'),
                    controller: _nameController,
                    hint: 'Nombre o apodo',
                    iconPath: 'assets/icons/navigation/profile.png',
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),
                  EunoraAccountField(
                    fieldKey: const Key('create-email'),
                    controller: _emailController,
                    hint: 'Correo electrónico',
                    iconPath: 'assets/icons/features/envelope.png',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),
                  EunoraAccountField(
                    fieldKey: const Key('create-password'),
                    controller: _passwordController,
                    hint: 'Contraseña',
                    iconPath: 'assets/icons/features/lock.png',
                    obscureText: !_showPassword,
                    textInputAction: TextInputAction.next,
                    suffix: EunoraPasswordEye(
                      eyeKey: const Key('create-toggle-password'),
                      onPressed: () =>
                          setState(() => _showPassword = !_showPassword),
                    ),
                  ),
                  const SizedBox(height: 10),
                  EunoraAccountField(
                    fieldKey: const Key('create-confirm-password'),
                    controller: _confirmController,
                    hint: 'Confirmar contraseña',
                    iconPath: 'assets/icons/features/lock.png',
                    obscureText: !_showConfirmation,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    suffix: EunoraPasswordEye(
                      eyeKey: const Key('create-toggle-confirmation'),
                      onPressed: () => setState(
                        () => _showConfirmation = !_showConfirmation,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    key: const Key('create-consent'),
                    onTap: () =>
                        setState(() => _acceptedTerms = !_acceptedTerms),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: _acceptedTerms
                                  ? EunoraAccountColors.tealButton
                                  : Colors.white.withValues(alpha: 0.9),
                              border: Border.all(
                                color: _acceptedTerms
                                    ? EunoraAccountColors.tealButton
                                    : EunoraAccountColors.border,
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: _acceptedTerms
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: GestureDetector(
                              onLongPress: _showLegalInformation,
                              child: Text.rich(
                                TextSpan(
                                  text: 'Acepto la ',
                                  children: [
                                    TextSpan(
                                      text: 'política de privacidad',
                                      style: EunoraTypography.bodyStyle
                                          .copyWith(
                                            color: EunoraAccountColors.purple,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    TextSpan(text: ' y los '),
                                    TextSpan(
                                      text: 'términos de uso',
                                      style: EunoraTypography.bodyStyle
                                          .copyWith(
                                            color: EunoraAccountColors.purple,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    TextSpan(text: '.'),
                                  ],
                                ),
                                style: EunoraTypography.captionStyle.copyWith(
                                  color: EunoraAccountColors.secondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      key: const Key('create-error'),
                      textAlign: TextAlign.center,
                      style: EunoraTypography.captionStyle.copyWith(
                        color: Color(0xFFC75C6B),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  EunoraAccountPrimaryButton(
                    label: _submitting ? 'Creando cuenta...' : 'Crear cuenta',
                    buttonKey: const Key('create-submit'),
                    backgroundColor: EunoraAccountColors.tealButton,
                    onPressed: _submitting ? null : _submit,
                  ),
                  if (widget.allowGoogleSignIn) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(color: EunoraAccountColors.border),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'o',
                          style: EunoraTypography.secondaryStyle.copyWith(
                            color: EunoraAccountColors.secondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: EunoraAccountColors.border),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      key: const Key('create-google'),
                      onPressed: _finishWithGoogle,
                      icon: Image.asset(
                        'assets/icons/external/google.png',
                        width: 24,
                        height: 24,
                      ),
                      label: const Text('Continuar con Google'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: EunoraAccountColors.title,
                        side: const BorderSide(
                          color: EunoraAccountColors.border,
                        ),
                        backgroundColor: Colors.white.withValues(alpha: 0.9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: EunoraTypography.bodyStyle.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  ],
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 2,
                    children: [
                      Text(
                        '¿Ya tienes una cuenta?',
                        style: EunoraTypography.secondaryStyle.copyWith(
                          color: EunoraAccountColors.secondary,
                        ),
                      ),
                      TextButton(
                        key: const Key('create-sign-in'),
                        onPressed: widget.onSignIn,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Iniciar sesión'),
                      ),
                    ],
                  ),
                  if (widget.allowAnonymous) Center(
                    child: TextButton(
                      key: const Key('create-anonymous'),
                      onPressed: widget.onAnonymous,
                      style: TextButton.styleFrom(
                        foregroundColor: EunoraAccountColors.purple,
                        visualDensity: VisualDensity.compact,
                        textStyle: EunoraTypography.secondaryStyle.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Prefiero crear un perfil anónimo'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
