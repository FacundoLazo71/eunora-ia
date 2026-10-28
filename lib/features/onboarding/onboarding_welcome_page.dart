import 'package:flutter/material.dart';

/// Primera pantalla del onboarding de Eunora: frame 00.1 de Figma.
///
/// El diseño base mide 360 x 800. La pantalla conserva esa proporción, pero
/// se adapta al ancho disponible y permite desplazamiento en pantallas bajas.
class EunoraOnboardingWelcomePage extends StatelessWidget {
  const EunoraOnboardingWelcomePage({super.key, this.onFinished});

  final void Function(BuildContext context)? onFinished;

  static const _designWidth = 360.0;
  static const _designHeight = 800.0;

  void _finish(BuildContext context) => onFinished?.call(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.clamp(280.0, 480.0).toDouble();
            final height = width * _designHeight / _designWidth;

            return SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  height: height,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Captura local del frame de Figma; no depende de una
                        // URL externa que pueda expirar.
                        Image.asset(
                          'assets/images/onboarding/00_1_bienvenida.png',
                          fit: BoxFit.fill,
                        ),

                        // El texto visual pertenece al recurso de diseño.
                        // Estos botones transparentes son controles reales de
                        // Flutter y mantienen la pantalla lista para conectar
                        // la navegación del onboarding.
                        Positioned.fill(
                          child: LayoutBuilder(
                            builder: (context, overlayConstraints) {
                              return Stack(
                                children: [
                                  _TouchTarget(
                                    left: 24 / _designWidth,
                                    top: 662 / _designHeight,
                                    width: 312 / _designWidth,
                                    height: 48 / _designHeight,
                                    availableWidth: overlayConstraints.maxWidth,
                                    availableHeight: overlayConstraints.maxHeight,
                                    label: 'Comenzar onboarding',
                                    onTap: () => _finish(context),
                                  ),
                                  _TouchTarget(
                                    left: 24 / _designWidth,
                                    top: 714 / _designHeight,
                                    width: 312 / _designWidth,
                                    height: 38 / _designHeight,
                                    availableWidth: overlayConstraints.maxWidth,
                                    availableHeight: overlayConstraints.maxHeight,
                                    label: 'Omitir onboarding',
                                    onTap: () => _finish(context),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TouchTarget extends StatelessWidget {
  const _TouchTarget({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.availableWidth,
    required this.availableHeight,
    required this.label,
    required this.onTap,
  });

  final double left;
  final double top;
  final double width;
  final double height;
  final double availableWidth;
  final double availableHeight;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left * availableWidth,
      top: top * availableHeight,
      width: width * availableWidth,
      height: height * availableHeight,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
