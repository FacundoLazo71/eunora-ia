import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'domain/focus_session_plan.dart';
import 'domain/focus_session_progress.dart';
import 'presentation/focus_task_list.dart';
import 'presentation/focus_current_task_row.dart';
import 'presentation/focus_activity_task_section.dart';
import 'presentation/focus_canvas_viewport.dart';
import 'presentation/focus_ring_painter.dart';
import 'presentation/focus_timer_controller.dart';

/// Decisión explícita al terminar o saltar el descanso.
/// La página que lo abrió decide qué navegación realizar después.
enum FocusBreakResult { nextBlock, finish }

/// Figma: 02.4 · Enfoque · Descanso entre bloques (nodo 1:175, 360×800).
/// Contador local. No comunica datos al backend ni modifica notificaciones.
class EunoraFocusBreakPage extends StatefulWidget {
  const EunoraFocusBreakPage({
    super.key,
    required this.plan,
    this.progress,
    this.debugBreakDuration,
  });

  final FocusSessionPlan plan;
  final FocusSessionProgress? progress;

  /// Permite probar el vencimiento sin esperar varios minutos; no se configura en producción.
  final Duration? debugBreakDuration;

  @override
  State<EunoraFocusBreakPage> createState() => _EunoraFocusBreakPageState();
}

class _EunoraFocusBreakPageState extends State<EunoraFocusBreakPage>
    with WidgetsBindingObserver {
  static const _green = Color(0xFF176B66);
  static const _ink = Color(0xFF102A31);
  static const _secondary = Color(0xFF667980);
  static const _background = Color(0xFFF7FAF9);
  static const _assets = 'assets/images/enfoque/';

  late final FocusTimerController _timer;
  late final FocusSessionProgress _progress;
  bool _showTasks = false;
  bool _closing = false;
  bool _confirmingFinish = false;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress ?? FocusSessionProgress(widget.plan);
    // Reutilizamos el mismo controlador de 02.3, con duración de descanso.
    _timer = FocusTimerController(
      widget.plan,
      duration: widget.debugBreakDuration ?? widget.plan.breakDuration,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _timer.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.dispose();
    super.dispose();
  }

  // El descanso terminado permanece visible hasta que la persona decida.
  // Nunca comenzar otro bloque automáticamente.
  void _resolveBreak(FocusBreakResult decision) {
    if (_closing) return;
    setState(() => _closing = true);
    _timer.finish();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(decision);
    });
  }

  void _nextBlock() => _resolveBreak(FocusBreakResult.nextBlock);

  void _showSummary() => _resolveBreak(FocusBreakResult.finish);

  Future<void> _finishDay() async {
    if (_closing || _confirmingFinish) return;
    _confirmingFinish = true;
    final wasRunning = _timer.running;
    _timer.pause();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Terminar por hoy?'),
        content: const Text(
          'Finalizarás el descanso y la sesión local. '
          'Todavía no se registra el progreso en el backend.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Seguir aquí'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Terminar'),
          ),
        ],
      ),
    );
    _confirmingFinish = false;
    if (!mounted) return;
    if (confirmed != true) {
      if (wasRunning) _timer.resume();
      return;
    }
    _showSummary();
  }

  void _toggleTasks() => setState(() => _showTasks = !_showTasks);

  void _toggleStep(String id) => setState(() => _progress.toggleStep(id));

  Widget _canvas() {
    final plan = widget.plan;
    return AnimatedBuilder(
      animation: _timer,
      builder: (context, _) {
        final status = _timer.status;
        final running = _timer.running;
        final title = status == LocalFocusStatus.timeUp
            ? 'Descanso terminado. ¿Quieres realizar otro bloque de enfoque?'
            : status == LocalFocusStatus.paused
            ? 'Tu descanso está en pausa.'
            : 'Puedes relajarte. Al terminar, decidirás si quieres continuar.';
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Mantiene el lienzo en 800 de alto como mínimo, sin limitar
            // el crecimiento del contenido cuando se abre la lista.
            const SizedBox(width: 360, height: 800),
            // Imagen de fondo original 02.4: fondo relajante con taza y lavanda.
            Positioned(
              left: -33.26,
              top: -241.12,
              width: 450.25,
              height: 800,
              child: IgnorePointer(
                child: Image.asset(
                  '${_assets}descanso_fondo.png',
                  key: const ValueKey('focus_break_background_image'),
                  fit: BoxFit.fill,
                ),
              ),
            ),
            // El degradado también conserva el alto del lienzo de diseño.
            Positioned(
              left: 0,
              top: 0,
              width: 360,
              height: 800,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: const ValueKey('focus_break_background_gradient'),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, .61538, .69712, 1],
                      colors: [
                        Colors.white.withValues(alpha: .2),
                        Colors.white.withValues(alpha: .2),
                        _background.withValues(alpha: .94),
                        _background,
                      ],
                    ),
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
                        SvgPicture.asset('${_assets}volver.svg'),
                      ),
                      _at(
                        5,
                        9,
                        49,
                        53,
                        _tap(_finishDay, 'Volver del descanso'),
                      ),
                      _text(
                        'Descanso entre bloques',
                        62,
                        26,
                        18,
                        FontWeight.w600,
                      ),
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
                        'Descanso restante',
                        130,
                        253,
                        11,
                        FontWeight.w400,
                        color: _secondary,
                      ),
                      _at(
                        79,
                        266,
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
                        65,
                        443,
                        230,
                        58,
                        Center(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 3,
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
                  expanded: _showTasks,
                  showToggle: widget.plan.steps.isNotEmpty,
                  onToggle: _toggleTasks,
                  toggleKey: const ValueKey('break_tasks_toggle'),
                ),
              ),
            ),
          ),
          if (_showTasks && widget.plan.steps.isNotEmpty)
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
          if (status != LocalFocusStatus.timeUp)
            SizedBox(
              height: 28,
              child: Center(
                child: SizedBox(
                  width: 122,
                  height: 28,
                  child: _tap(
                    _nextBlock,
                    'Saltar descanso',
                    key: const ValueKey('break_skip'),
                    child: Center(
                      child: Text(
                        'Saltar descanso',
                        style: _style(
                          10,
                          FontWeight.w500,
                          color: _green,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.only(left: 94, right: 21),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 25),
              child: Row(
                children: [
                  Image.asset(
                    '${_assets}descanso_notificacion.png',
                    width: 12,
                    height: 12,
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
          const SizedBox(height: 8),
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
                        key: const ValueKey('break_pause_toggle'),
                        onTap: status == LocalFocusStatus.timeUp
                            ? _nextBlock
                            : (running ? _timer.pause : _timer.resume),
                        borderRadius: BorderRadius.circular(16),
                        child: Center(
                          child: Text(
                            status == LocalFocusStatus.timeUp
                                ? 'Otro bloque'
                                : running
                                ? 'Pausar descanso'
                                : 'Reanudar descanso',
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
                        key: const ValueKey('break_finish'),
                        onTap: status == LocalFocusStatus.timeUp
                            ? _showSummary
                            : _finishDay,
                        borderRadius: BorderRadius.circular(16),
                        child: Center(
                          child: Text(
                            status == LocalFocusStatus.timeUp
                                ? 'Ver resumen'
                                : 'Terminar por hoy',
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
    backgroundColor: _background,
    body: SafeArea(
      child: PopScope(
        canPop: _closing,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !_closing) _finishDay();
        },
        child: FocusIntrinsicCanvasViewport(child: _canvas()),
      ),
    ),
  );

  static Widget _tap(
    VoidCallback callback,
    String label, {
    Widget? child,
    Key? key,
  }) => Semantics(
    label: label,
    button: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(key: key, onTap: callback, child: child),
    ),
  );

  static Widget _at(double x, double y, double w, double h, Widget child) =>
      Positioned(left: x, top: y, width: w, height: h, child: child);

  static Widget _text(
    String text,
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
      text,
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
