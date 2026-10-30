import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'domain/focus_session_progress.dart';
import 'presentation/focus_canvas_viewport.dart';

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

  Widget _canvas() {
    final result = widget.progress;
    final plan = result.plan;
    final steps = plan.steps;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        const Positioned.fill(child: ColoredBox(color: _bg)),
        Positioned(
          left: 0,
          top: -105,
          width: 360,
          height: 842,
          child: IgnorePointer(
            child: Opacity(
              opacity: .20,
              child: Image.asset(
                '${_assets}resultado_fondo.png',
                fit: BoxFit.fill,
              ),
            ),
          ),
        ),
        _at(17, 26, 22, 22, SvgPicture.asset('${_assets}volver.svg')),
        _at(6, 9, 46, 51, _tap(() => _selectTab(1), 'Volver a Enfoque')),
        _text('Sesión finalizada', 62, 26, 18, FontWeight.w600, width: 280),
        _text(
          'Reconoce tu avance.',
          62,
          49,
          11,
          FontWeight.w400,
          color: _secondary,
          width: 280,
        ),

        // Estadísticas REALES del ciclo local: nunca usa "2" ni "60" fijos.
        _at(19, 82, 320, 110, _panel()),
        _at(179, 82, 1, 110, const ColoredBox(color: Color(0xFFD7E4E0))),
        _at(
          28,
          107,
          58,
          58,
          SvgPicture.asset(
            '${_assets}resultado_circulo_verde.svg',
            fit: BoxFit.contain,
          ),
        ),
        _at(
          188,
          107,
          58,
          58,
          SvgPicture.asset(
            '${_assets}resultado_circulo_azul.svg',
            fit: BoxFit.contain,
          ),
        ),
        _at(
          41,
          124,
          34,
          27,
          Image.asset(
            'assets/images/shared/resultado_check.png',
            fit: BoxFit.contain,
          ),
        ),
        _at(
          200,
          120,
          36,
          35,
          Image.asset('${_assets}resultado_reloj.png', fit: BoxFit.contain),
        ),
        _text(
          '${result.completedBlocks}',
          100,
          103,
          32,
          FontWeight.w500,
          width: 75,
          color: Colors.black,
        ),
        _at(
          100,
          140,
          74,
          33,
          Text(
            'bloques\ncompletados',
            style: _style(11, FontWeight.w500, color: _secondary),
          ),
        ),
        _text(
          '${result.focusMinutes}',
          258,
          103,
          32,
          FontWeight.w500,
          width: 68,
          color: Colors.black,
        ),
        _at(
          260,
          140,
          70,
          33,
          Text(
            'min de\nenfoque',
            style: _style(11, FontWeight.w500, color: _secondary),
          ),
        ),

        _at(19, 205, 320, 96, _panel()),
        _text(
          'Progreso acumulado del objetivo',
          32,
          213,
          13,
          FontWeight.w600,
          width: 290,
        ),
        _at(
          25,
          233,
          40,
          38,
          Image.asset('${_assets}resultado_objetivo.png', fit: BoxFit.contain),
        ),
        _text(plan.title, 77, 238, 13, FontWeight.w500, width: 190),
        _text(
          steps.isEmpty
              ? 'Sin tareas registradas'
              : '${result.completedSteps} de ${result.totalSteps} tareas',
          77,
          257,
          11,
          FontWeight.w500,
          width: 190,
          color: const Color(0xFF929FA5),
        ),
        if (steps.isNotEmpty) ...[
          _at(
            280,
            247,
            47,
            25,
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFBFEBDD),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '${result.stepPercentage}%',
                  style: _style(
                    13,
                    FontWeight.w500,
                    color: const Color(0xFF2E9F83),
                  ),
                ),
              ),
            ),
          ),
          _at(
            77,
            276,
            250,
            12,
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xD4D7E4E0),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          if (result.stepFraction > 0)
            _at(
              77,
              276,
              250 * result.stepFraction,
              12,
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
        ],

        _at(19, 314, 320, 158, _panel()),
        _text(
          'Estado de las tareas del objetivo',
          32,
          327,
          13,
          FontWeight.w600,
          width: 290,
        ),
        _at(
          31,
          351,
          288,
          111,
          steps.isEmpty
              ? Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text(
                      'Esta sesión no tiene tareas asociadas.',
                      style: _style(12, FontWeight.w400, color: _secondary),
                    ),
                  ),
                )
              : ListView.builder(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: steps.length,
                  itemBuilder: (context, index) {
                    final step = steps[index];
                    final checked = result.isStepCompleted(step.id);
                    final next = !checked && result.currentStepId == step.id;
                    final statusIcon = checked
                        ? 'resultado_tarea_completa.svg'
                        : next
                        ? 'resultado_tarea_en_progreso.svg'
                        : 'resultado_tarea_pendiente.svg';
                    return SizedBox(
                      height: 28,
                      child: InkWell(
                        key: ValueKey('result_step_${step.id}'),
                        onTap: () => _toggleStep(step.id),
                        child: Row(
                          children: [
                            Expanded(
                              child: Tooltip(
                                message: step.title,
                                child: Text(
                                  step.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _style(12, FontWeight.w400),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Semantics(
                              label: checked
                                  ? 'Marcar ${step.title} como pendiente'
                                  : 'Marcar ${step.title} como completada',
                              checked: checked,
                              child: SvgPicture.asset(
                                '$_assets$statusIcon',
                                width: 18,
                                height: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        _at(
          19,
          487,
          320,
          121,
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Opacity(
              opacity: .40,
              child: Image.asset(
                '${_assets}resultado_banner.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        _at(
          62,
          518,
          234,
          59,
          Center(
            child: Text(
              'Cada paso cuenta. Hoy avanzaste en tu objetivo. Sigue así.',
              textAlign: TextAlign.center,
              style: _style(16, FontWeight.w600, color: _ink),
            ),
          ),
        ),

        _at(
          17,
          625,
          324,
          44,
          Material(
            color: _green,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              key: const ValueKey('result_finish'),
              onTap: () => _selectTab(1),
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: Text(
                  'Terminar por hoy',
                  style: _style(14, FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
        _at(
          17,
          677,
          324,
          44,
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: _green),
            ),
            child: InkWell(
              key: const ValueKey('result_continue'),
              onTap: _continue,
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: Text(
                  'Continuar con otro bloque',
                  style: _style(14, FontWeight.w600, color: _green),
                ),
              ),
            ),
          ),
        ),
      ],
    );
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

  static Widget _at(double x, double y, double w, double h, Widget child) =>
      Positioned(left: x, top: y, width: w, height: h, child: child);

  static Widget _text(
    String text,
    double x,
    double y,
    double size,
    FontWeight weight, {
    double? width,
    Color color = _ink,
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
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    height: 1.16,
    color: color,
  );

  static Widget _panel() => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(16),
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
}
