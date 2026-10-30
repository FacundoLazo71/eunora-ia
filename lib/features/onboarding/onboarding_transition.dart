import 'package:flutter/material.dart';

/// Transición compartida del onboarding.
///
/// La pantalla nueva entra desde la derecha mientras la anterior se desplaza
/// suavemente hacia la izquierda. Al volver, Flutter reproduce el movimiento
/// inverso para conservar la orientación espacial del flujo.
PageRoute<T> eunoraOnboardingRoute<T>({
  required WidgetBuilder builder,
}) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final incoming = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final outgoing = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.16, 0),
        ).animate(outgoing),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(incoming),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.94, end: 1).animate(incoming),
            child: child,
          ),
        ),
      );
    },
  );
}
