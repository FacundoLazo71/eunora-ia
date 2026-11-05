import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../domain/focus_session_progress.dart';
import '../widgets/focus_canvas_viewport.dart';

part '../widgets/focus_result_page_widgets.dart';

/// Figma 02.5 · Enfoque · Resultado (nodo 1:125, 360 × 800).
/// Resumen local del ciclo de Enfoque. Las tareas asociadas a una actividad
/// se comparten entre sesiones mientras la app siga en ejecución.
/// No hay persistencia de sesiones ni tareas en FastAPI/PostgreSQL.
class EunoraFocusResultPage extends StatefulWidget {
  const EunoraFocusResultPage({
    super.key,
    required this.progress,
    required this.onContinue,
    this.onTabSelected,
  });

  final FocusSessionProgress progress;

  /// Callback con el contexto ACTIVO de Resultado (no el del timer reemplazado).
  final ValueChanged<BuildContext> onContinue;
  final ValueChanged<int>? onTabSelected;

  @override
  State<EunoraFocusResultPage> createState() => _EunoraFocusResultPageState();
}

class _EunoraFocusResultPageState extends State<EunoraFocusResultPage> {
  static const _green = Color(0xFF176B66);
  static const _ink = Color(0xFF102A31);
  static const _secondary = Color(0xFF667980);
  static const _bg = Color(0xFFF7FAF9);
  static const _border = Color(0xFFE4E9F0);
  static const _assets = 'assets/images/enfoque/';
  bool _leaving = false;

  void _selectTab(int tab) {
    if (_leaving) return;
    // PopScope must rebuild with canPop=true BEFORE popUntil, otherwise
    // Navigator repeatedly tries to pop a route that vetoes the pop.
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final callback = widget.onTabSelected;
      Navigator.of(context).popUntil((route) => route.isFirst);
      callback?.call(tab);
    });
  }

  void _toggleStep(String id) => setState(() => widget.progress.toggleStep(id));

  void _continue() {
    if (_leaving) return;
    // Habilitar la salida antes de volver a Preparar enfoque. PopScope debe
    // reconstruirse antes de que Navigator ejecute el pop.
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onContinue(context);
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _leaving,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _selectTab(1);
    },
    child: Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FocusCanvasViewport(designHeight: 744, child: _canvas()),
            ),
            SizedBox(
              height: 56,
              child: EunoraBottomNav(
                selectedIndex: 1,
                onDestinationSelected: _selectTab,
              ),
            ),
          ],
        ),
      ),
    ),
  );

}
