import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'domain/focus_session_plan.dart';
import 'domain/focus_session_progress.dart';
import 'focus_result_page.dart';
import 'presentation/focus_timer_controller.dart';
import 'presentation/focus_ring_painter.dart';
import 'presentation/focus_task_list.dart';
import 'presentation/focus_current_task_row.dart';
import 'presentation/focus_activity_task_section.dart';
import 'presentation/focus_canvas_viewport.dart';
import 'focus_break_page.dart';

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

  Widget _canvas() {
    final plan = widget.plan;
    return AnimatedBuilder(
      animation: _timer,
      builder: (context, _) {
        final status = _timer.status;
        final running = _timer.running;
        final title = status == LocalFocusStatus.timeUp
            ? '¡Tiempo de enfoque completado!'
            : status == LocalFocusStatus.paused
            ? 'Sesión en pausa'
            : 'Confía en tu progreso, estás haciendo un gran trabajo';
        // El encabezado conserva la composición de Figma. A partir del
        // objetivo, las secciones se distribuyen por altura real.
        return Stack(
          children: [
            // Mantiene el lienzo en 800 de alto como mínimo, sin limitar
            // el crecimiento del contenido cuando se abre la lista.
            const SizedBox(width: 360, height: 800),
            // El fondo conserva la altura de diseño aunque la lista crezca.
            Positioned(
              left: 0,
              top: 0,
              width: 360,
              height: 800,
              child: Image.asset(
                '${_assetDir}temporizador_fondo.png',
                key: const ValueKey('focus_timer_background_image'),
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              width: 360,
              height: 800,
              child: DecoratedBox(
                key: const ValueKey('focus_timer_background_gradient'),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, .61, .70, 1],
                    colors: [
                      Colors.white.withValues(alpha: .20),
                      Colors.white.withValues(alpha: .20),
                      _bg.withValues(alpha: .9),
                      _bg,
                    ],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 526,
                  child: Stack(
                    children: [
                      _at(
                        17,
                        26,
                        22,
                        22,
                        SvgPicture.asset('${_assetDir}volver.svg'),
                      ),
                      _at(
                        5,
                        9,
                        49,
                        53,
                        _tap(_leave, 'Volver a Preparar enfoque'),
                      ),
                      _text('Enfoque en curso', 62, 26, 18, FontWeight.w600),
                      _text('Mi mensaje', 146, 65, 11, FontWeight.w500),
                      _at(
                        51,
                        84,
                        258,
                        44,
                        Center(
                          child: Text(
                            plan.message?.trim().isNotEmpty == true
                                ? '“${plan.message!.trim()}”'
                                : 'Este momento es para ti.',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: _style(16, FontWeight.w600, height: 1.2),
                          ),
                        ),
                      ),

                      // Anillo central: el valor real cambia con el tiempo restante.
                      _at(
                        37,
                        142,
                        284,
                        284,
                        CustomPaint(
                          painter: FocusRingPainter(
                            fraction: _timer.remainingFraction,
                          ),
                        ),
                      ),
                      _text(
                        'Tiempo restante',
                        136,
                        253,
                        11,
                        FontWeight.w400,
                        color: _secondary,
                      ),
                      _at(
                        79,
                        270,
                        202,
                        48,
                        Center(
                          child: Text(
                            _timer.clockLabel,
                            style: _style(32, FontWeight.w700),
                          ),
                        ),
                      ),
                      _at(
                        74,
                        443,
                        212,
                        49,
                        Center(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: _style(14, FontWeight.w300, height: 1.2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _adaptiveBottomContent(status, running),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Parte variable del reloj. La tarea larga y «Ver más» ocupan la altura
  /// necesaria; la lista, avisos y acciones dejan de superponerse.
  Widget _adaptiveBottomContent(LocalFocusStatus status, bool running) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 90),
              child: FocusActivityTaskSection(
                activityTitle: widget.plan.title,
                currentTaskRow: FocusCurrentTaskRow(
                  title:
                      _progress.currentStepTitle ??
                      (widget.plan.steps.isEmpty
                          ? 'Sin tarea asignada'
                          : 'Todas las tareas completadas'),
                  expanded: _expandedTasks,
                  showToggle: widget.plan.steps.isNotEmpty,
                  onToggle: _toggleTasks,
                  toggleKey: const ValueKey('focus_tasks_toggle'),
                ),
              ),
            ),
          ),
          if (_expandedTasks && widget.plan.steps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .84),
                  ),
                  child: FocusTaskList(
                    progress: _progress,
                    shrinkWrap: true,
                    onToggleStep: _toggleStep,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 84, right: 23),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 25),
              child: Row(
                children: [
                  Image.asset(
                    '${_assetDir}preparar_campana.png',
                    width: 19,
                    height: 19,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      widget.plan.quietNotificationsRequested
                          ? 'Silenciar avisos: pendiente de Android ›'
                          : 'Avisos sin silenciar ›',
                      style: _style(11, FontWeight.w400, color: _ink),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 46),
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: _green),
                      ),
                      child: InkWell(
                        onTap: status == LocalFocusStatus.timeUp
                            ? (widget.plan.breakDuration == Duration.zero
                                  ? _restartFocus
                                  : null)
                            : (running ? _timer.pause : _timer.resume),
                        borderRadius: BorderRadius.circular(16),
                        child: Center(
                          child: Text(
                            running
                                ? 'Pausar sesión'
                                : status == LocalFocusStatus.timeUp
                                ? (widget.plan.breakDuration == Duration.zero
                                      ? 'Otro bloque'
                                      : 'Tiempo cumplido')
                                : 'Reanudar sesión',
                            style: _style(14, FontWeight.w600, color: _green),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 46),
                    child: Material(
                      color: _green,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: _finish,
                        borderRadius: BorderRadius.circular(16),
                        child: Center(
                          child: Text(
                            'Finalizar sesión',
                            style: _style(
                              14,
                              FontWeight.w600,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Center(
            child: Text(
              'Puedes pausar cuando lo necesites.',
              style: _style(11, FontWeight.w400, color: _secondary),
            ),
          ),
          const SizedBox(height: 11),
        ],
      );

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

  static Widget _tap(VoidCallback callback, String label) => Semantics(
    label: label,
    button: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(onTap: callback),
    ),
  );

  static Widget _at(double x, double y, double w, double h, Widget child) =>
      Positioned(left: x, top: y, width: w, height: h, child: child);

  static Widget _text(
    String label,
    double x,
    double y,
    double size,
    FontWeight weight, {
    Color color = _ink,
    double? width,
  }) => Positioned(
    left: x,
    top: y,
    width: width,
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: _style(size, weight, color: color),
    ),
  );

  static TextStyle _style(
    double size,
    FontWeight weight, {
    Color color = _ink,
    double height = 1.17,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}
