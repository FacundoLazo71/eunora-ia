import 'package:flutter/material.dart';

import 'onboarding_account_models.dart';
import 'onboarding_account_widgets.dart';

class EunoraOnboardingSignInPage extends StatelessWidget {
  const EunoraOnboardingSignInPage({
    super.key,
    this.onBack,
    required this.onFinished,
  });

  final VoidCallback? onBack;
  final ValueChanged<EunoraOnboardingAccountResult> onFinished;

  void _finishWithGoogle() {
    onFinished(
      const EunoraOnboardingAccountResult(mode: EunoraAccountMode.google),
    );
  }

  Future<void> _openEmailSignIn(BuildContext context) async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    var obscurePassword = true;
    String? error;

    final result = await showModalBottomSheet<EunoraOnboardingAccountResult>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          void submit() {
            final email = emailController.text.trim();
            final password = passwordController.text;
            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
              setSheetState(
                () => error = 'Ingresa un correo electrónico válido.',
              );
              return;
            }
            if (password.length < 6) {
              setSheetState(
                () => error = 'La contraseña debe tener al menos 6 caracteres.',
              );
              return;
            }
            Navigator.pop(
              sheetContext,
              EunoraOnboardingAccountResult(
                mode: EunoraAccountMode.email,
                email: email,
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
              24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8DDE6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Ingresa con tu correo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraAccountColors.title,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Por ahora validaremos el flujo de forma simulada.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraAccountColors.secondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 22),
                EunoraAccountField(
                  fieldKey: const Key('sign-in-email-field'),
                  controller: emailController,
                  hint: 'Correo electrónico',
                  iconPath: '${EunoraAccountAssets.root}/email.png',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                EunoraAccountField(
                  fieldKey: const Key('sign-in-password-field'),
                  controller: passwordController,
                  hint: 'Contraseña',
                  iconPath: '${EunoraAccountAssets.root}/lock.png',
                  obscureText: obscurePassword,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => submit(),
                  suffix: EunoraPasswordEye(
                    eyeKey: const Key('sign-in-toggle-password'),
                    onPressed: () => setSheetState(
                      () => obscurePassword = !obscurePassword,
                    ),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    error!,
                    key: const Key('sign-in-error'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: Color(0xFFC75C6B),
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                EunoraAccountPrimaryButton(
                  label: 'Iniciar sesión',
                  buttonKey: const Key('sign-in-submit'),
                  backgroundColor: EunoraAccountColors.tealButton,
                  onPressed: submit,
                ),
              ],
            ),
          );
        },
      ),
    );

    emailController.dispose();
    passwordController.dispose();
    if (result != null) onFinished(result);
  }

  @override
  Widget build(BuildContext context) {
    return EunoraAccountBackdrop(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth < 360 ? 18.0 : 22.0;
          final compact = constraints.maxHeight < 680;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Transform.translate(
                    offset: const Offset(-11, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: EunoraAccountBackButton(onPressed: onBack),
                    ),
                  ),
                  SizedBox(height: compact ? 18 : 39),
                  const Text(
                    'Iniciar sesión',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: EunoraAccountColors.title,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Guarda tu progreso y accede desde otros dispositivos.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: EunoraAccountColors.secondary,
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: compact ? 28 : 43),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      border: Border.all(color: EunoraAccountColors.border),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _SignInOption(
                          optionKey: const Key('sign-in-google'),
                          label: 'Continuar con Google',
                          iconPath: '${EunoraAccountAssets.root}/google.png',
                          onTap: _finishWithGoogle,
                        ),
                        const SizedBox(height: 14),
                        _SignInOption(
                          optionKey: const Key('sign-in-email'),
                          label: 'Continuar con correo',
                          iconPath: '${EunoraAccountAssets.root}/email.png',
                          tint: EunoraAccountColors.purple,
                          onTap: () => _openEmailSignIn(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      key: const Key('sign-in-existing'),
                      onPressed: () => _openEmailSignIn(context),
                      style: TextButton.styleFrom(
                        foregroundColor: EunoraAccountColors.purple,
                        textStyle: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Ya tengo una cuenta'),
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

class _SignInOption extends StatelessWidget {
  const _SignInOption({
    required this.optionKey,
    required this.label,
    required this.iconPath,
    required this.onTap,
    this.tint,
  });

  final Key optionKey;
  final String label;
  final String iconPath;
  final VoidCallback onTap;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: optionKey,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: EunoraAccountColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 53,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F6F9),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    iconPath,
                    fit: BoxFit.contain,
                    color: tint,
                    colorBlendMode: tint == null ? null : BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: EunoraAccountColors.title,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Text(
                  '›',
                  style: TextStyle(
                    color: EunoraAccountColors.secondary,
                    fontSize: 21,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
