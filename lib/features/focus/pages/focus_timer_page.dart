import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../domain/focus_session_plan.dart';
import '../domain/focus_session_progress.dart';
import 'focus_result_page.dart';
import '../controllers/focus_timer_controller.dart';
import '../widgets/focus_ring_painter.dart';
import '../widgets/focus_task_list.dart';
import '../widgets/focus_current_task_row.dart';
import '../widgets/focus_activity_task_section.dart';
import '../widgets/focus_canvas_viewport.dart';
import 'focus_break_page.dart';

part '../widgets/focus_timer_page_widgets.dart';

/// Figma 02.3 · Enfoque / Temporizador (nodo 1:199; 360x800).
/// Primera iteración del temporizador FUNCIONAL, exclusivamente local.
/// No persiste sesiones ni activa No molestar en Android.
class EunoraFocusTimerPage extends StatefulWidget {
  const EunoraFocusTimerPage({
    super.key,
    required this.plan,
    this.progress,
    this.onTabSelected,
    this.onPreparationRefresh,
  });

  final FocusSessionPlan plan;
  final FocusSessionProgress? progress;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onPreparationRefresh;

  @override
  State<EunoraFocusTimerPage> createState() => _EunoraFocusTimerPageState();
}

class _EunoraFocusTimerPageState extends State<EunoraFocusTimerPage>
    with WidgetsBindingObserver {
  static const _green = Color(0xFF176B66);
  static const _ink = Color(0xFF102A31);
  static const _secondary = Color(0xFF667980);
  static const _bg = Color(0xFFF7FAF9);
  static const _assetDir = 'assets/images/enfoque/';

  late final FocusTimerController _timer;
  late final FocusSessionProgress _progress;
  bool _blockRecorded = false;
  bool _expandedTasks = false;
  bool _allowPop = false;
  bool _breakRequested = false;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress ?? FocusSessionProgress(widget.plan);
    _timer = FocusTimerController(widget.plan);
    _timer.addListener(_onTimerChange);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No se ejecuta un temporizador sin que la persona vea la aplicación.
    // Al regresar deberá pulsar "Reanudar" explícitamente.
    if (state != AppLifecycleState.resumed) _timer.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.removeListener(_onTimerChange);
    _timer.dispose();
    super.dispose();
  }

  // Al completar un bloque, sumarlo una sola vez al resumen. Si hay descanso,
  // abrir 02.4; al terminarlo, 02.4 pedirá elegir continuar o ver el resumen.
  void _onTimerChange() {
    if (!_timer.timeUp || _breakRequested) return;
    _breakRequested = true;
    _recordCurrentBlock();
    if (widget.plan.breakDuration == Duration.zero) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openBreak();
    });
  }

  Future<void> _openBreak() async {
    final outcome = await Navigator.of(context).push<FocusBreakResult>(
      MaterialPageRoute(
        builder: (_) =>
            EunoraFocusBreakPage(plan: widget.plan, progress: _progress),
      ),
    );
    if (!mounted) return;
    if (outcome == FocusBreakResult.nextBlock) {
      _restartFocus();
    } else if (outcome == FocusBreakResult.finish) {
      _timer.finish();
      _showResult();
    }
  }

  void _restartFocus() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => EunoraFocusTimerPage(
          plan: widget.plan,
          progress: _progress,
          onTabSelected: widget.onTabSelected,
          onPreparationRefresh: widget.onPreparationRefresh,
        ),
      ),
    );
  }

  void _recordCurrentBlock() {
    if (_blockRecorded) return;
    _blockRecorded = true;
    _progress.recordFocusBlock(
      elapsed: _timer.elapsed,
      completed: _timer.timeUp,
    );
  }

  void _showResult() {
    if (!mounted) return;
    _recordCurrentBlock();
    final progress = _progress;
    final onTabSelected = widget.onTabSelected;
    final onPreparationRefresh = widget.onPreparationRefresh;
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => EunoraFocusResultPage(
          progress: progress,
          onTabSelected: onTabSelected,
          onContinue: (resultContext) {
            Navigator.of(resultContext).pop();
            onPreparationRefresh?.call();
          },
        ),
      ),
    );
  }

  void _closePage() {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _leave() async {
    if (_timer.timeUp) {
      // A completed block should never be discarded by Android Back.
      _showResult();
      return;
    }
    if (_timer.finished) {
      if (mounted) _closePage();
      return;
    }
    // Pausar antes del diálogo evita registrar tiempo durante la confirmación.
    final wasRunning = _timer.running;
    _timer.pause();
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Salir de la sesión?'),
        content: const Text(
          'Se descartará esta sesión de demostración. '
          'No se registrará progreso en el backend.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Seguir aquí'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if (leave == true) {
      _timer.finish();
      _closePage();
    } else if (wasRunning) {
      _timer.resume();
    }
  }

  Future<void> _finish() async {
    if (_timer.finished) return;
    final wasRunning = _timer.running;
    _timer.pause();
    final finish = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Finalizar sesión?'),
        content: const Text(
          'Finalizará el temporizador local. '
          'Esta versión todavía no registra sesiones en FastAPI.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if (finish == true) {
      _recordCurrentBlock();
      _timer.finish();
      _showResult();
    } else if (wasRunning) {
      _timer.resume();
    }
  }

  void _toggleTasks() => setState(() => _expandedTasks = !_expandedTasks);

  void _toggleStep(String id) => setState(() => _progress.toggleStep(id));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    body: SafeArea(
      child: PopScope(
        canPop: _allowPop,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: FocusIntrinsicCanvasViewport(child: _canvas()),
      ),
    ),
  );

}
