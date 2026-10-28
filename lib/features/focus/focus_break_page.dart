import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'domain/focus_session_plan.dart';
import 'domain/focus_session_progress.dart';
import 'presentation/focus_task_list.dart';
import 'presentation/focus_current_task_row.dart';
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
    if (_closing) return;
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
    if (!mounted || confirmed != true) return;
    _showSummary();
  }

  void _toggleTasks() => setState(() => _showTasks = !_showTasks);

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
        return Stack(clipBehavior: Clip.hardEdge, children: [
          // Imagen de fondo original 02.4: fondo relajante con taza y lavanda.
          Positioned(
            left: -33.26, top: -241.12, width: 450.25, height: 800,
            child: IgnorePointer(child: Image.asset(
              '${_assets}descanso_fondo.png', fit: BoxFit.fill,
            )),
          ),
          Positioned.fill(child: IgnorePointer(child: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, .61538, .69712, 1],
              colors: [
                Colors.white.withValues(alpha: .2),
                Colors.white.withValues(alpha: .2),
                _background.withValues(alpha: .94),
                _background,
              ],
            )),
          ))),
          _at(17, 26, 22, 22,
              SvgPicture.asset('${_assets}volver.svg')),
          _at(5, 9, 49, 53,
              _tap(_finishDay, 'Volver del descanso')),
          _text('Descanso entre bloques', 62, 26, 18, FontWeight.w600),
          _text('Mi mensaje', 146, 65, 11, FontWeight.w500),
          _at(51, 84, 258, 44, Center(child: Text(
            plan.message?.trim().isNotEmpty == true
                ? '“${plan.message!.trim()}”'
                : 'Este momento es para ti.',
            textAlign: TextAlign.center,
            maxLines: 2, overflow: TextOverflow.ellipsis,
            style: _style(16, FontWeight.w600, height: 1.2),
          ))),
          _at(37, 142, 284, 284,
            CustomPaint(painter: FocusRingPainter(
              fraction: _timer.remainingFraction,
            )),
          ),
          _text('Descanso restante', 130, 253, 11, FontWeight.w400,
              color: _secondary),
          _at(79, 266, 202, 48, Center(child: Text(
            _timer.clockLabel,
            style: _style(32, FontWeight.w700),
          ))),
          _at(65, 443, 230, 58, Center(child: Text(
            title, textAlign: TextAlign.center,
            maxLines: 3,
            style: _style(14, FontWeight.w300, height: 1.2),
          ))),
          _text('Objetivo de esta sesión', 26, 532, 10, FontWeight.w500,
              color: _green),
          _text(plan.title, 26, 548, 14, FontWeight.w600, width: 308),
          _text('Tarea en progreso', 26, 572, 10, FontWeight.w500,
              color: _green),
          _at(26, 578, 308, 38, FocusCurrentTaskRow(
            title: _progress.currentStepTitle ??
                (plan.steps.isEmpty
                    ? 'Sin tarea asignada'
                    : 'Todas las tareas completadas'),
            expanded: _showTasks,
            showToggle: plan.steps.isNotEmpty,
            onToggle: _toggleTasks,
            toggleKey: const ValueKey('break_tasks_toggle'),
          )),
          if (_showTasks && plan.steps.isNotEmpty)
            _at(26, 617, 308, 57, DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .84),
                borderRadius: BorderRadius.circular(12),
              ),
              child: FocusTaskList(progress: _progress),
            )),
          if (status != LocalFocusStatus.timeUp)
            _at(119, 668, 122, 28,
              _tap(_nextBlock, 'Saltar descanso',
                key: const ValueKey('break_skip'), child: Center(child: Text(
                'Saltar descanso',
                style: _style(10, FontWeight.w500, color: _green)
                    .copyWith(decoration: TextDecoration.underline),
              ))),
            ),
          _at(94, 696, 12, 12,
            Image.asset('${_assets}descanso_notificacion.png',
              fit: BoxFit.contain)),
          _at(111, 692, 228, 23, Text(
            plan.quietNotificationsRequested
                ? 'Silenciar avisos: pendiente de Android ›'
                : 'Avisos sin silenciar ›',
            style: _style(11, FontWeight.w400, color: _ink),
          )),
          _at(12, 719, 163, 46, Material(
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
              child: Center(child: Text(
                status == LocalFocusStatus.timeUp
                    ? 'Otro bloque'
                    : running ? 'Pausar descanso' : 'Reanudar descanso',
                style: _style(14, FontWeight.w600, color: _green),
              )),
            ),
          )),
          _at(183, 719, 163, 46, Material(
            color: _green,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              key: const ValueKey('break_finish'),
              onTap: status == LocalFocusStatus.timeUp
                  ? _showSummary : _finishDay,
              borderRadius: BorderRadius.circular(16),
              child: Center(child: Text(
                status == LocalFocusStatus.timeUp
                    ? 'Ver resumen' : 'Terminar por hoy',
                style: _style(14, FontWeight.w600, color: Colors.white))),
            ),
          )),
          _at(66, 770, 230, 19, Center(child: Text(
            'Puedes pausar cuando lo necesites.',
            style: _style(11, FontWeight.w400, color: _secondary),
          ))),
        ]);
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
      final scale = constraints.maxWidth / 360;
      final canvasHeight = math.max(800.0, constraints.maxHeight / scale);
      return PopScope(
        canPop: _closing,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !_closing) _finishDay();
        },
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: constraints.maxWidth,
            height: canvasHeight * scale,
            child: FittedBox(
              fit: BoxFit.fill,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 360, height: canvasHeight, child: _canvas(),
              ),
            ),
          ),
        ),
      );
    })),
  );

  static Widget _tap(VoidCallback callback, String label,
          {Widget? child, Key? key}) =>
      Semantics(label: label, button: true, child: Material(
        color: Colors.transparent,
        child: InkWell(key: key, onTap: callback, child: child),
      ));

  static Widget _at(double x, double y, double w, double h, Widget child) =>
      Positioned(left: x, top: y, width: w, height: h, child: child);

  static Widget _text(String text, double x, double y, double size,
          FontWeight weight, {Color color = _ink, double? width}) =>
      Positioned(left: x, top: y, width: width,
        child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: _style(size, weight, color: color)));

  static TextStyle _style(double size, FontWeight weight,
          {Color color = _ink, double height = 1.17}) =>
      TextStyle(fontFamily: 'Inter', fontSize: size,
          fontWeight: weight, color: color, height: height);
}
