import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';

/// Frame 00.1 de Figma: bienvenida del onboarding.
///
/// La estructura usa Column, Expanded y LayoutBuilder en vez de un lienzo
/// fijo. Por eso el contenido se ajusta al espacio real del teléfono y no
/// necesita desplazamiento en pantallas normales.
class EunoraOnboardingWelcomePage extends StatelessWidget {
  const EunoraOnboardingWelcomePage({super.key, this.onFinished});

  final void Function(BuildContext context)? onFinished;

  static const _purple = Color(0xFF8A78C7);
  static const _titleColor = Color(0xFF26385A);
  static const _secondaryColor = Color(0xFF7C879A);

  void _finish(BuildContext context) => onFinished?.call(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Es el IMAGE fill del frame 00.1 de Figma: ocupa toda la pantalla.
          Image.asset(
            'assets/images/onboarding/background.png',
            fit: BoxFit.fill,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
            final compact = constraints.maxHeight < 680;
            final horizontalPadding = math.min(
              32.0,
              math.max(16.0, constraints.maxWidth * 0.067),
            ).toDouble();

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                children: [
                  SizedBox(height: compact ? 18 : 42),
                  const _OnboardingProgress(),
                  SizedBox(height: compact ? 12 : 20),
                  const Text(
                    'PRIMERA VEZ EN EUNORA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _purple,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 280,
                          maxHeight: compact ? 245 : 280,
                        ),
                        child: const AspectRatio(
                          aspectRatio: 1,
                          child: _OnboardingArtwork(),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 12),
                  const Text(
                    'Vuelve a lo que importa para ti.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _titleColor,
                      fontSize: 27,
                      height: 1.03,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 300),
                    child: Text(
                      'Eunora te ayuda a observar tu día, entender lo que necesitas y elegir con más intención',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _secondaryColor,
                        fontSize: 15,
                        height: 1.18,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 16),
                  Container(
                    width: 38,
                    height: 2,
                    decoration: BoxDecoration(
                      color: _secondaryColor.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 14),
                  const Text(
                    'Sin juicios. A tu ritmo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _secondaryColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _finish(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _purple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Comenzar'),
                    ),
                  ),
                  SizedBox(
                    height: compact ? 34 : 40,
                    child: TextButton(
                      onPressed: () => _finish(context),
                      style: TextButton.styleFrom(
                        foregroundColor: _secondaryColor,
                        padding: EdgeInsets.zero,
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: const Text('Omitir por ahora'),
                    ),
                  ),
                ],
              ),
            );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicador hecho con widgets Flutter, no con una captura del diseño.
class _OnboardingProgress extends StatelessWidget {
  const _OnboardingProgress();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 7,
          decoration: BoxDecoration(
            color: EunoraTokens.brandPurple,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 4),
        for (var index = 0; index < 4; index++) ...[
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: Color(0xFFE3E5E8),
              shape: BoxShape.circle,
            ),
          ),
          if (index < 3) const SizedBox(width: 4),
        ],
      ],
    );
  }
}

/// Composición de las ilustraciones complejas del frame.
class _OnboardingArtwork extends StatelessWidget {
  const _OnboardingArtwork();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/onboarding/botanical.png',
            fit: BoxFit.contain,
          ),
        ),
        FractionallySizedBox(
          widthFactor: 0.77,
          heightFactor: 0.77,
          child: Image.asset(
            'assets/images/onboarding/aura.png',
            fit: BoxFit.contain,
          ),
        ),
        FractionallySizedBox(
          widthFactor: 0.64,
          heightFactor: 0.64,
          child: Image.asset(
            'assets/images/onboarding/emblem.png',
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
