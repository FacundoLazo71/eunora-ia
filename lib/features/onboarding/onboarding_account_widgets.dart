import 'package:flutter/material.dart';

abstract final class EunoraAccountColors {
  static const purple = Color(0xFF8A78C7);
  static const purpleBorder = Color(0xFFC8BFFF);
  static const purpleSurface = Color(0xFFF7F5FF);
  static const teal = Color(0xFF176B66);
  static const tealButton = Color(0xFF58B9A9);
  static const tealBorder = Color(0xFF9ADAC8);
  static const tealSurface = Color(0xFFF0FBF8);
  static const title = Color(0xFF26385A);
  static const secondary = Color(0xFF7C879A);
  static const border = Color(0xFFD7DEE8);
}

abstract final class EunoraAccountAssets {
  static const background =
      'assets/images/onboarding/background_subtle.png';
  static const back =
      'assets/images/onboarding/permissions/permissions_back.png';
  static const root = 'assets/images/onboarding/account';
}

class EunoraAccountBackdrop extends StatelessWidget {
  const EunoraAccountBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            EunoraAccountAssets.background,
            fit: BoxFit.cover,
            alignment: const Alignment(0.6, 0),
            filterQuality: FilterQuality.high,
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class EunoraAccountBackButton extends StatelessWidget {
  const EunoraAccountBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        key: const Key('account-back'),
        onPressed: onPressed ?? () => Navigator.maybePop(context),
        padding: const EdgeInsets.all(11),
        icon: Image.asset(
          EunoraAccountAssets.back,
          width: 22,
          height: 22,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class EunoraAccountPrimaryButton extends StatelessWidget {
  const EunoraAccountPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = EunoraAccountColors.purple,
    this.buttonKey,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        key: buttonKey,
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: backgroundColor.withValues(alpha: 0.55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class EunoraAccountField extends StatelessWidget {
  const EunoraAccountField({
    super.key,
    required this.controller,
    required this.hint,
    required this.iconPath,
    this.fieldKey,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffix,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final String iconPath;
  final Key? fieldKey;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: TextField(
        key: fieldKey,
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: obscureText,
        onSubmitted: onSubmitted,
        style: const TextStyle(
          fontFamily: 'Inter',
          color: EunoraAccountColors.title,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            color: EunoraAccountColors.secondary,
            fontSize: 14,
          ),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.92),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: Padding(
            padding: const EdgeInsets.fromLTRB(15, 13, 12, 13),
            child: Image.asset(
              iconPath,
              width: 22,
              height: 22,
              fit: BoxFit.contain,
              color: EunoraAccountColors.secondary,
              colorBlendMode: BlendMode.srcIn,
              filterQuality: FilterQuality.high,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 50),
          suffixIcon: suffix,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: EunoraAccountColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: EunoraAccountColors.purple,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class EunoraPasswordEye extends StatelessWidget {
  const EunoraPasswordEye({
    super.key,
    required this.onPressed,
    this.eyeKey,
  });

  final VoidCallback onPressed;
  final Key? eyeKey;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: eyeKey,
      onPressed: onPressed,
      padding: const EdgeInsets.all(12),
      icon: Image.asset(
        '${EunoraAccountAssets.root}/eye.png',
        width: 23,
        height: 16,
        color: EunoraAccountColors.secondary,
        colorBlendMode: BlendMode.srcIn,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

Future<bool> showEunoraGoogleSessionDialog(
  BuildContext context, {
  required bool simulated,
}) async {
  final shouldContinue = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text(
        'Sesión iniciada',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Inter',
          color: EunoraAccountColors.title,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F6F9),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              '${EunoraAccountAssets.root}/google.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            simulated
                ? 'El inicio con Google se completó de forma simulada. '
                    'Este mismo botón quedará conectado al backend más adelante.'
                : 'Tu cuenta de Google se vinculó correctamente con Eunora.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: EunoraAccountColors.secondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        SizedBox(
          width: 150,
          child: ElevatedButton(
            key: const Key('google-session-continue'),
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: EunoraAccountColors.purple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Continuar'),
          ),
        ),
      ],
    ),
  );
  return shouldContinue ?? false;
}

