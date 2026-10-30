import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/eunora_tokens.dart';
import '../../shared/widgets/eunora_bottom_nav.dart';
import '../home/domain/home_dashboard.dart';
import '../home/presentation_formatters.dart';
import 'domain/focus_overview.dart';
import 'domain/focus_repository.dart';
import 'domain/focus_preparation_repository.dart';
import 'domain/focus_task_completion_store.dart';
import 'presentation/focus_labels.dart';
import 'presentation/focus_canvas_viewport.dart';
import 'prepare_focus_page.dart';

/// Figma > 02 · Enfoque > 02.1 · Elegir actividad (nodo 1:292, 360x800).
/// Los datos se reciben vía FocusRepository; NO contiene valores demo fijos.
class EunoraFocusPage extends StatefulWidget {
  const EunoraFocusPage({
    super.key,
    required this.repository,
    required this.preparationRepository,
    this.taskCompletionStore,
    required this.onTabSelected,
    required this.onGoHome,
  });

  final FocusRepository repository;
  final FocusPreparationRepository preparationRepository;
  final FocusTaskCompletionStore? taskCompletionStore;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onGoHome;

  @override
  State<EunoraFocusPage> createState() => _EunoraFocusPageState();
}

class _EunoraFocusPageState extends State<EunoraFocusPage> {
  static const _ink = Color(0xFF102A31);
  static const _secondary = Color(0xFF667980);
  static const _green = Color(0xFF176B66);
  static const _border = Color(0xFFE4E9F0);
  static const _assets = 'assets/images/enfoque/';

  FocusOverview? _overview;
  String? _chosenActivityId;
  bool _loading = true;
  bool _loadError = false;
  int _requestVersion = 0;

  @override
  void initState() {
    super.initState();
    _load(showLoading: false);
  }

  @override
  void didUpdateWidget(covariant EunoraFocusPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _overview = null;
      _chosenActivityId = null;
      _loading = true;
      _load(showLoading: false);
    }
  }

  Future<void> _load({bool showLoading = true}) async {
    final request = ++_requestVersion;
    if (showLoading) {
      setState(() {
        _loading = true;
        _loadError = false;
      });
    }
    try {
      final data = await widget.repository.loadOverview();
      if (!mounted || request != _requestVersion) return;
      setState(() {
        _overview = data;
        _loading = false;
        _loadError = false;
        if (_chosenActivityId != null &&
            !data.eligibleActivities.any((a) => a.id == _chosenActivityId)) {
          _chosenActivityId = null;
        }
      });
    } catch (_) {
      if (!mounted || request != _requestVersion) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  void _notice(String value) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(value), duration: const Duration(seconds: 2)),
      );
  }

  AgendaActivity? _selected(FocusOverview data) {
    for (final activity in data.eligibleActivities) {
      if (activity.id == _chosenActivityId) return activity;
    }
    return data.suggestedActivity;
  }

  Future<void> _chooseActivity(FocusOverview overview) async {
    if (overview.eligibleActivities.isEmpty) {
      _notice('No hay actividades disponibles para una sesión de enfoque.');
      return;
    }
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF7FAF9),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(
                  'Elegir actividad de mi agenda',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * .60,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: overview.eligibleActivities.length,
                  itemBuilder: (context, index) {
                    final activity = overview.eligibleActivities[index];
                    return ListTile(
                      title: Text(activity.title),
                      subtitle: Text(
                        '${HomeFormatters.time(activity.startsAt)} · ${FocusLabels.category(activity.category)}',
                      ),
                      trailing:
                          activity.id ==
                              (_chosenActivityId ??
                                  overview.suggestedActivity?.id)
                          ? const Icon(
                              Icons.check_circle_outline,
                              color: _green,
                            )
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(activity.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => _chosenActivityId = selected);
  }

  Future<void> _prepare(
    AgendaActivity? activity,
    FocusOverview overview,
  ) async {
    final updated = await Navigator.of(context).push<AgendaActivity?>(
      MaterialPageRoute(
        builder: (_) => EunoraPrepareFocusPage(
          repository: widget.preparationRepository,
          taskCompletionStore: widget.taskCompletionStore,
          selectedActivity: activity,
          eligibleActivities: overview.eligibleActivities,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );
    if (!mounted) return;
    if (updated != null) setState(() => _chosenActivityId = updated.id);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _overview == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF7FAF9),
        body: SafeArea(
          child: Center(child: CircularProgressIndicator(color: _green)),
        ),
      );
    }
    if (_loadError) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7FAF9),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No pudimos cargar Enfoque.'),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _load(),
                  child: const Text('Reintentar'),
                ),
                TextButton(
                  onPressed: widget.onGoHome,
                  child: const Text('Volver a Inicio'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final overview = _overview;
    if (overview == null) return const SizedBox.shrink();
    final suggested = _selected(overview);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF9),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FocusCanvasViewport(
                designHeight: 620,
                child: _focusCanvas(overview, suggested),
              ),
            ),
            SizedBox(
              height: 56,
              child: EunoraBottomNav(
                selectedIndex: 1,
                onDestinationSelected: widget.onTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _focusCanvas(FocusOverview overview, AgendaActivity? suggested) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Imagen original de fondo del frame de Figma (la ilustración botánica).
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: .20,
              child: Image.asset(
                '${_assets}enfoque_fondo.png',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
        ),

        _at(
          17,
          26,
          22,
          22,
          SvgPicture.asset('${_assets}volver.svg', fit: BoxFit.contain),
        ),
        _at(
          10,
          12,
          46,
          46,
          Semantics(
            label: 'Volver a Inicio',
            button: true,
            child: _tap(widget.onGoHome),
          ),
        ),
        _text('Enfoque', 62, 26, 18, FontWeight.w600),
        _text(
          '¿En qué quieres enfocarte?',
          77,
          73,
          15,
          FontWeight.w600,
          width: 252,
        ),

        // Contenedor principal sugerido para ahora: x19 y106 w320 h170.
        _at(19, 106, 320, 170, _panel(Colors.white, _border, 16)),
        _at(
          28,
          117,
          26,
          25,
          Image.asset('${_assets}sugerencia_agenda.png', fit: BoxFit.contain),
        ),
        _text(
          'Sugerido para ahora',
          65,
          124,
          11,
          FontWeight.w500,
          color: _green,
        ),
        _text(
          suggested == null
              ? 'Sin actividad disponible'
              : '${HomeFormatters.time(suggested.startsAt)} · ${FocusLabels.category(suggested.category)}',
          33,
          156,
          11,
          FontWeight.w400,
          color: _secondary,
          width: 290,
        ),
        _text(
          suggested?.title ?? 'Elige una actividad de tu agenda',
          33,
          176,
          16,
          FontWeight.w600,
          width: 294,
        ),
        _at(
          33,
          219,
          294,
          38,
          Material(
            color: suggested == null ? const Color(0xFFBFCFCC) : _green,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: suggested == null
                  ? null
                  : () => _prepare(suggested, overview),
              child: Center(
                child: Text(
                  'Usar esta tarea',
                  style: _style(14, FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ),
        ),

        _text('O también puedes...', 109, 297, 14, FontWeight.w600),
        _at(19, 335, 320, 152, _panel(const Color(0xFFF7FAF9), _border, 16)),
        _at(19, 384, 320, 1, const ColoredBox(color: Color(0xFFD7E4E0))),
        _at(19, 435, 320, 1, const ColoredBox(color: Color(0xFFD7E4E0))),
        _at(
          31,
          351,
          20,
          22,
          Image.asset('${_assets}opcion_agenda.png', fit: BoxFit.contain),
        ),
        _at(
          27,
          396,
          29,
          27,
          Image.asset('${_assets}opcion_objetivo.png', fit: BoxFit.contain),
        ),
        _at(
          32,
          452,
          21,
          20,
          Image.asset('${_assets}opcion_libre.png', fit: BoxFit.contain),
        ),
        _text(
          'Elegir otro objetivo de mi agenda',
          63,
          353,
          12,
          FontWeight.w500,
          width: 260,
        ),
        _text(
          'Crear un nuevo objetivo',
          63,
          403,
          12,
          FontWeight.w500,
          width: 260,
        ),
        _text(
          'Iniciar un enfoque libre',
          63,
          453,
          12,
          FontWeight.w500,
          width: 260,
        ),
        _at(19, 336, 320, 48, _tap(() => _chooseActivity(overview))),
        _at(
          19,
          385,
          320,
          50,
          _tap(
            () => _notice(
              'Crear objetivo: disponible al implementar el flujo correspondiente.',
            ),
          ),
        ),
        _at(19, 436, 320, 51, _tap(() => _prepare(null, overview))),

        // El dato "2 de 3" es demo SOLO en repositorio, nunca fijo en UI.
        _at(
          15,
          506,
          324,
          74,
          _panel(EunoraTokens.teal50, EunoraTokens.teal300, 18),
        ),
        _text('Progreso de hoy', 27, 518, 12, FontWeight.w600),
        _text(
          overview.progressText,
          27,
          542,
          12,
          FontWeight.w400,
          color: _secondary,
          width: 218,
        ),
        _text(
          'Ver objetivos ›',
          250,
          542,
          11,
          FontWeight.w500,
          color: _green,
          width: 85,
        ),
        _at(
          240,
          533,
          103,
          36,
          _tap(() => _notice('Objetivos: pantalla por implementar.')),
        ),
      ],
    );
  }

  static Widget _at(
    double x,
    double y,
    double width,
    double height,
    Widget child,
  ) => Positioned(left: x, top: y, width: width, height: height, child: child);

  static Widget _panel(Color background, Color border, double radius) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border, width: 1),
          borderRadius: BorderRadius.circular(radius),
        ),
      );

  static Widget _text(
    String value,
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
      value,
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
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: 1.17,
  );

  static Widget _tap(VoidCallback onTap) => Material(
    color: Colors.transparent,
    child: InkWell(onTap: onTap),
  );
}
