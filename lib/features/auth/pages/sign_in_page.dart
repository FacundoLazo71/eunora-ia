import 'package:flutter/material.dart';

import '../../../core/theme/eunora_typography.dart';
import '../domain/auth_account_models.dart';
import '../data/local_account_store.dart';
import '../widgets/auth_account_widgets.dart';

class EunoraOnboardingSignInPage extends StatefulWidget {
  const EunoraOnboardingSignInPage({
    super.key,
    this.onBack,
    required this.onFinished,
    this.onGoogleSignIn,
    this.allowGoogleSignIn = true,
    this.accountStore,
  });

  final VoidCallback? onBack;
  final ValueChanged<EunoraOnboardingAccountResult> onFinished;
  final EunoraGoogleSignInHandler? onGoogleSignIn;
  final bool allowGoogleSignIn;
  final LocalAccountStore? accountStore;

  @override
  State<EunoraOnboardingSignInPage> createState() =>
      _EunoraOnboardingSignInPageState();
}

class _EunoraOnboardingSignInPageState
    extends State<EunoraOnboardingSignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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

  Future<void> _submitEmail() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Ingresa un correo electrónico válido.');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      final account = await (widget.accountStore ?? LocalAccountStore.shared)
          .signIn(email, password);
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
        setState(() => _error = 'No pudimos iniciar sesión. Inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return EunoraAccountBackdrop(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth < 360 ? 18.0 : 22.0;
          final compact = constraints.maxHeight < 700;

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
                  SizedBox(height: compact ? 18 : 38),
                  Text(
                    'Iniciar sesión',
                    textAlign: TextAlign.center,
                    style: EunoraTypography.pageTitleStyle.copyWith(
                      color: EunoraAccountColors.title,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Continúa con tus objetivos y tus hábitos personales.',
                    textAlign: TextAlign.center,
                    style: EunoraTypography.sectionTitleStyle.copyWith(
                      color: EunoraAccountColors.secondary,
                    ),
                  ),
                  SizedBox(height: compact ? 25 : 42),
                  if (widget.allowGoogleSignIn) ...[
                  SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      key: const Key('sign-in-google'),
                      onPressed: _finishWithGoogle,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        foregroundColor: EunoraAccountColors.title,
                        side: const BorderSide(
                          color: EunoraAccountColors.border,
                        ),
                        backgroundColor: Colors.white.withValues(alpha: 0.92),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: EunoraTypography.bodyStyle.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Image.asset(
                              'assets/icons/external/google.png',
                              width: 24,
                              height: 24,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                          const Center(child: Text('Continuar con Google')),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ],
                  if (widget.allowGoogleSignIn) Row(
                    children: [
                      const Expanded(
                        child: Divider(color: EunoraAccountColors.border),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: constraints.maxWidth < 340 ? 6 : 12,
                        ),
                        child: Text(
                          constraints.maxWidth < 340
                              ? 'o usa tu correo'
                              : 'o ingresa con tu correo',
                          style: EunoraTypography.captionStyle.copyWith(
                            color: EunoraAccountColors.secondary,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(color: EunoraAccountColors.border),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  EunoraAccountField(
                    fieldKey: const Key('sign-in-email-field'),
                    controller: _emailController,
                    hint: 'Correo electrónico',
                    iconPath: 'assets/icons/features/envelope.png',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  EunoraAccountField(
                    fieldKey: const Key('sign-in-password-field'),
                    controller: _passwordController,
                    hint: 'Contraseña',
                    iconPath: 'assets/icons/features/lock.png',
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submitEmail(),
                    suffix: EunoraPasswordEye(
                      eyeKey: const Key('sign-in-toggle-password'),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      key: const Key('sign-in-error'),
                      textAlign: TextAlign.center,
                      style: EunoraTypography.captionStyle.copyWith(
                        color: Color(0xFFC75C6B),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  EunoraAccountPrimaryButton(
                    label: _submitting ? 'Verificando...' : 'Iniciar sesión',
                    buttonKey: const Key('sign-in-submit'),
                    backgroundColor: EunoraAccountColors.tealButton,
                    onPressed: _submitting ? null : _submitEmail,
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
