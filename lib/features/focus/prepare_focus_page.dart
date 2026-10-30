import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../home/domain/home_dashboard.dart';
import 'domain/focus_preparation.dart';
import 'domain/focus_preparation_repository.dart';
import 'domain/focus_session_plan.dart';
import 'domain/focus_session_progress.dart';
import 'domain/focus_task_completion_store.dart';
import 'focus_timer_page.dart';
import 'presentation/focus_labels.dart';
import 'presentation/focus_canvas_viewport.dart';

/// Figma 02.2 · Preparar sesión (nodo 1:222; lienzo de 360 x 800).
/// Los textos personales/tareas no se definen aquí, sino en el repositorio.
/// Abre un temporizador LOCAL en 02.3; no crea sesiones en el backend.
class EunoraPrepareFocusPage extends StatefulWidget {
  const EunoraPrepareFocusPage({
    super.key,
    required this.repository,
    required this.selectedActivity,
    required this.eligibleActivities,
    this.taskCompletionStore,
    this.onTabSelected,
  });

  final FocusPreparationRepository repository;
  final AgendaActivity? selectedActivity;
  final List<AgendaActivity> eligibleActivities;
  final FocusTaskCompletionStore? taskCompletionStore;
  final ValueChanged<int>? onTabSelected;

  @override
  State<EunoraPrepareFocusPage> createState() => _EunoraPrepareFocusPageState();
}

class _EunoraPrepareFocusPageState extends State<EunoraPrepareFocusPage> {
  static const _green = Color(0xFF176B66);
  static const _ink = Color(0xFF102A31);
  static const _secondary = Color(0xFF667980);
  static const _background = Color(0xFFF7FAF9);
  static const _border = Color(0xFFE4E9F0);
  static const _soft = Color(0xFFE3F6EF);
  static const _assets = 'assets/images/enfoque/';

  FocusPreparation? _data;
  AgendaActivity? _activity;
  bool _loading = true;
  bool _error = false;
  bool _preferQuiet = false;
  int _focusMinutes = 30;
  int _breakMinutes = 10;
  // Los tres presets mantienen siempre sus valores originales.
  // La configuración a medida se guarda como cuarta opción independiente.
  final Map<String, (int, int)> _presets = {
    'Clásico': (25, 5),
    'Equilibrado': (30, 10),
    'Profundo': (45, 15),
  };

  (int, int)? _customDuration;
  String _selectedPreset = 'Equilibrado';
  String? _message;
  int _requestVersion = 0;

  @override
  void initState() {
    super.initState();
    _activity = widget.selectedActivity;
    _load();
  }

  Future<void> _load() async {
    final currentRequest = ++_requestVersion;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final loaded = await widget.repository.load(activity: _activity);
      if (!mounted || currentRequest != _requestVersion) return;
      setState(() {
        _data = loaded;
        // La sugerencia de Eunora se muestra por separado. La duración
        // configurada por el usuario no se pierde al cambiar actividad.
        final selectedDuration = _selectedPreset == 'Personalizado'
            ? _customDuration ?? _presets['Equilibrado']!
            : _presets[_selectedPreset]!;
        _focusMinutes = selectedDuration.$1;
        _breakMinutes = selectedDuration.$2;
        _preferQuiet = loaded.preferQuietNotifications;
        _message = loaded.personalMessage;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || currentRequest != _requestVersion) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  void _back() => Navigator.of(context).pop(_activity);

  Future<void> _startFocus() async {
    final preparation = _data;
    if (preparation == null || _loading || _error) return;
    final plan = FocusSessionPlan(
      preparation: preparation,
      focusMinutes: _focusMinutes,
      breakMinutes: _breakMinutes,
      quietNotificationsRequested: _preferQuiet,
      message: _message,
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EunoraFocusTimerPage(
          plan: plan,
          progress: FocusSessionProgress(
            plan,
            taskCompletionStore: widget.taskCompletionStore,
          ),
          onTabSelected: widget.onTabSelected,
          onPreparationRefresh: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
    // Re-read the shared task store when Android Back returns to 02.2.
    if (!mounted) return;
    setState(() {});
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
      );
  }

  Future<void> _changeActivity() async {
    final activities = widget.eligibleActivities;
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: _background,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text(
                  'Cambiar actividad de enfoque',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              for (final item in activities)
                ListTile(
                  title: Text(item.title),
                  subtitle: Text(FocusLabels.category(item.category)),
                  trailing: _activity?.id == item.id
                      ? const Icon(Icons.check_circle_outline, color: _green)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(item.id),
                ),
              ListTile(
                title: const Text('Enfoque libre'),
                onTap: () => Navigator.of(sheetContext).pop('__free__'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (selected == null) return; // El usuario canceló el selector.
    final nextActivity = selected == '__free__'
        ? null
        : activities.where((item) => item.id == selected).firstOrNull;
    if (selected != '__free__' && nextActivity == null) return;
    if (nextActivity?.id != _activity?.id) {
      _activity = nextActivity;
      await _load();
    }
  }

  void _selectDuration(String preset) {
    final duration = preset == 'Personalizado'
        ? _customDuration
        : _presets[preset];
    if (duration == null) return;

    setState(() {
      _selectedPreset = preset;
      _focusMinutes = duration.$1;
      _breakMinutes = duration.$2;
    });
  }

  Future<void> _customizeDuration() async {
    // Los campos administran sus propios controladores mientras el diálogo
    // esté montado. No liberar controladores al resolverse showDialog:
    // la animación de salida todavía puede estar activa.
    final formKey = GlobalKey<FormState>();
    var focusText = '$_focusMinutes';
    var breakText = '$_breakMinutes';
    final selection = await showDialog<(int, int)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Personalizar sesión'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: focusText,
                onChanged: (value) => focusText = value,
                decoration: const InputDecoration(
                  labelText: 'Minutos de enfoque',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (text) {
                  final n = int.tryParse(text ?? '');
                  return n == null || n < 1 || n > 180
                      ? 'Elige entre 1 y 180 minutos'
                      : null;
                },
              ),
              TextFormField(
                initialValue: breakText,
                onChanged: (value) => breakText = value,
                decoration: const InputDecoration(
                  labelText: 'Minutos de descanso',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (text) {
                  final n = int.tryParse(text ?? '');
                  return n == null || n < 0 || n > 60
                      ? 'Elige entre 0 y 60 minutos'
                      : null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.pop(dialogContext, (
                int.parse(focusText),
                int.parse(breakText),
              ));
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (!mounted || selection == null) return;

    setState(() {
      _customDuration = (selection.$1, selection.$2);
      _selectedPreset = 'Personalizado';
      _focusMinutes = selection.$1;
      _breakMinutes = selection.$2;
    });
  }

  Future<void> _editMessage() async {
    // TextFormField mantiene el controlador durante toda la vida del diálogo.
    var messageText = _message ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mi mensaje'),
        content: TextFormField(
          initialValue: messageText,
          onChanged: (value) => messageText = value,
          maxLength: 180,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: '¿Qué quieres recordarte?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, messageText.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    try {
      await widget.repository.saveMessage(activity: _activity, message: result);
      if (!mounted) return;
      setState(() => _message = result.isEmpty ? null : result);
    } catch (_) {
      if (mounted) _notice('No se pudo guardar el mensaje.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Center(child: CircularProgressIndicator(color: _green)),
        ),
      );
    }
    if (_error || _data == null) {
      return Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No pudimos preparar la sesión.'),
                TextButton(onPressed: _load, child: const Text('Reintentar')),
                TextButton(onPressed: _back, child: const Text('Volver')),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: FocusIntrinsicCanvasViewport(child: _canvas(_data!)),
      ),
    );
  }

  Widget _canvas(FocusPreparation data) {
    final hasCustomDuration = _customDuration != null;
    // Cuando aparece Personalizado, la zona de duraciones crece 28 px.
    // Desplazamos todas las secciones que vienen después, incluidos los
    // botones y sus zonas táctiles. El lienzo crece para permitir scroll.
    final belowDurationShift = hasCustomDuration ? 28.0 : 0.0;
    final activity = _activity;
    final activityId = data.activity?.id;
    bool taskDone(String stepId) =>
        activityId != null &&
        (widget.taskCompletionStore?.isCompleted(activityId, stepId) ?? false);
    final pendingSteps = data.steps
        .where((step) => !taskDone(step.id))
        .toList();
    final completedSteps = data.steps
        .where((step) => taskDone(step.id))
        .toList();
    final orderedSteps = [...pendingSteps, ...completedSteps];
    final pendingCount = pendingSteps.length;
    final completedCount = completedSteps.length;
    final pendingLabel = pendingCount == 1
        ? '1 pendiente'
        : '$pendingCount pendientes';
    final completedLabel = completedCount == 1
        ? '1 completada'
        : '$completedCount completadas';
    return Column(
      key: const ValueKey('prepare_adaptive_content'),
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 330 + belowDurationShift,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: _background)),
              _at(
                17,
                26,
                22,
                22,
                SvgPicture.asset('${_assets}volver.svg', fit: BoxFit.contain),
              ),
              _at(
                9,
                12,
                43,
                48,
                _tap(_back, label: 'Volver a Elegir actividad'),
              ),
              _text('Preparar enfoque', 62, 26, 18, FontWeight.w600),
              _text(
                'Vuelve a tu intención. Tú decides.',
                62,
                51,
                11,
                FontWeight.w400,
                color: _secondary,
                width: 285,
              ),

              // Actividad u objetivo elegido en 02.1 (no fija en el widget).
              _at(19, 73, 320, 94, _panel()),
              _at(
                22,
                81,
                29,
                27,
                Image.asset(
                  '${_assets}opcion_objetivo.png',
                  fit: BoxFit.contain,
                ),
              ),
              _text(
                'Objetivo de esta sesión',
                53,
                88,
                11,
                FontWeight.w500,
                color: _green,
                width: 210,
              ),
              _text('Cambiar ›', 276, 88, 11, FontWeight.w500, color: _green),
              _at(
                267,
                75,
                72,
                40,
                _tap(_changeActivity, label: 'Cambiar objetivo'),
              ),
              _at(
                51,
                110,
                276,
                22,
                Tooltip(
                  message: data.title,
                  child: Text(
                    data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(16, FontWeight.w600),
                  ),
                ),
              ),
              _text(
                activity == null
                    ? 'Sin actividad de agenda'
                    : FocusLabels.category(activity.category),
                55,
                136,
                11,
                FontWeight.w400,
                color: _secondary,
                width: 255,
              ),

              // Los presets nunca cambian. La opción personalizada aparece debajo
              // únicamente después de guardar un tiempo a medida.
              _at(17, 176, 320, hasCustomDuration ? 156 : 128, _panel()),
              _text('Tiempo de sesión', 29, 188, 12, FontWeight.w600),
              _text(
                'Personalizar ›',
                253,
                188,
                11,
                FontWeight.w500,
                color: _green,
              ),
              _at(
                240,
                177,
                98,
                32,
                _tap(_customizeDuration, label: 'Personalizar duración'),
              ),
              _durationRow('Clásico', top: 211),
              _durationRow('Equilibrado', top: 239),
              _durationRow('Profundo', top: 267),
              if (hasCustomDuration) _durationRow('Personalizado', top: 295),
            ],
          ),
        ),
        // Desde aquí las alturas reales de cada tarjeta determinan la siguiente.
        _belowDurationContent(
          data: data,
          pendingCount: pendingCount,
          pendingLabel: pendingLabel,
          completedLabel: completedLabel,
          orderedSteps: orderedSteps,
          taskDone: taskDone,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _belowDurationContent({
    required FocusPreparation data,
    required int pendingCount,
    required String pendingLabel,
    required String completedLabel,
    required List<FocusStep> orderedSteps,
    required bool Function(String) taskDone,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // El texto de la recomendación puede ocupar más de una línea.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 65),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Eunora te sugiere:',
                        style: _style(12, FontWeight.w600),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${data.suggestedFocusMinutes} min de enfoque + '
                        '${data.suggestedBreakMinutes} min de descanso',
                        style: _style(13, FontWeight.w600),
                        softWrap: true,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.suggestionExplanation ??
                            'Sugerencia de duración para esta sesión.',
                        style: _style(10, FontWeight.w400, color: _secondary),
                        softWrap: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 50,
                  height: 49,
                  child: Image.asset(
                    '${_assets}preparar_aura.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // No hay divisores de ancho completo flotando sobre los módulos.
        // La tarjeta es una pieza autónoma y su altura se adapta al texto.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 19),
          child: Semantics(
            label: 'Preferencia de desactivar notificaciones',
            toggled: _preferQuiet,
            child: Material(
              color: const Color(0x33667980),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                key: const ValueKey('prepare_notifications_toggle'),
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() => _preferQuiet = !_preferQuiet);
                  _notice(
                    'Preferencia de demostración: todavía no cambia '
                    'las notificaciones de Android.',
                  );
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          '${_assets}preparar_campana.png',
                          width: 19,
                          height: 19,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '¿Desactivar notificaciones?',
                            softWrap: true,
                            style: _style(
                              11,
                              FontWeight.w400,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 68,
                          height: 25,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _preferQuiet
                                  ? const Color(0x9C667980)
                                  : const Color(0xFFCED9D7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: AnimatedAlign(
                              alignment: _preferQuiet
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              duration: const Duration(milliseconds: 160),
                              child: SizedBox(
                                width: 32,
                                height: 23,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: _background,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: _preferQuiet
                                      ? const Icon(
                                          Icons.check,
                                          color: _green,
                                          size: 16,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.only(left: 25, right: 14),
          child: Column(
            key: const ValueKey('prepare_tasks_section'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tareas de tu objetivo', style: _style(12, FontWeight.w600)),
              const SizedBox(height: 2),
              if (data.steps.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 1),
                  child: Text(
                    pendingCount == 0
                        ? 'Todas las tareas completadas'
                        : '$pendingLabel · $completedLabel',
                    style: _style(10, FontWeight.w400, color: _secondary),
                  ),
                )
              else
                const SizedBox(height: 12),
              const SizedBox(height: 9),
              Padding(
                padding: const EdgeInsets.only(left: 1),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: data.steps.isEmpty ? 0 : 100,
                  ),
                  child: data.steps.isEmpty
                      ? Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5, left: 2),
                            child: Text(
                              'No hay tareas registradas para esta sesión.',
                              style: _style(
                                11,
                                FontWeight.w400,
                                color: _secondary,
                              ),
                            ),
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (
                              var index = 0;
                              index < orderedSteps.length;
                              index++
                            )
                              _preparationStepRow(
                                orderedSteps[index],
                                index,
                                taskDone(orderedSteps[index].id),
                              ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 11),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 6),
          child: Container(
            key: const ValueKey('prepare_message_section'),
            constraints: const BoxConstraints(minHeight: 87),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: const AssetImage(
                  'assets/images/enfoque/preparar_mensaje_fondo.png',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mi mensaje', style: _style(11, FontWeight.w500)),
                  const SizedBox(height: 7),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _message?.trim().isNotEmpty == true
                              ? '“$_message”'
                              : 'Aún no tienes un mensaje.',
                          style: _style(12, FontWeight.w400, height: 1.25),
                          softWrap: true,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Semantics(
                        button: true,
                        label: 'Editar mi mensaje',
                        child: Material(
                          color: _background,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: _editMessage,
                            borderRadius: BorderRadius.circular(16),
                            child: const SizedBox(
                              width: 68,
                              height: 36,
                              child: Center(
                                child: Text(
                                  'Editar ›',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: _green,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 11),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 6),
          child: SizedBox(
            height: 54,
            child: Material(
              color: _green,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                key: const ValueKey('prepare_start_focus'),
                onTap: _startFocus,
                child: Center(
                  child: Text(
                    'Iniciar enfoque',
                    style: _style(14, FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _preparationStepRow(FocusStep step, int index, bool completed) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 21,
              height: 21,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFBFEBDD),
                ),
                child: Center(
                  child: completed
                      ? const Icon(Icons.check, size: 14, color: _green)
                      : Text(
                          '${index + 1}',
                          style: _style(10, FontWeight.w700, color: _green),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Tooltip(
                message: step.title,
                child: Text(
                  step.title,
                  key: ValueKey('prepare_step_${step.id}'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style:
                      _style(
                        11,
                        FontWeight.w400,
                        color: completed ? _secondary : _ink,
                      ).copyWith(
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _durationRow(String label, {required double top}) {
    final duration = label == 'Personalizado'
        ? _customDuration!
        : _presets[label]!;
    final focus = duration.$1;
    final rest = duration.$2;
    final active = label == _selectedPreset;

    return _at(
      23,
      top,
      313,
      26,
      Semantics(
        // Mantener una única etiqueta accesible estable para los tres presets.
        container: true,
        excludeSemantics: true,
        label: 'Duración $label',
        value: '$focus min de enfoque y $rest min de descanso',
        button: true,
        selected: active,
        onTap: () => _selectDuration(label),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _selectDuration(label),
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                SizedBox(
                  width: 82,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 7),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(
                        label == 'Personalizado' ? 10 : 11,
                        FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 23,
                    decoration: BoxDecoration(
                      color: active ? _green : _soft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        '$focus min + $rest min de descanso',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _style(
                          11,
                          active ? FontWeight.w600 : FontWeight.w500,
                          color: active ? Colors.white : _green,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _at(double x, double y, double w, double h, Widget child) =>
      Positioned(left: x, top: y, width: w, height: h, child: child);

  static Widget _panel() => DecoratedBox(
    decoration: BoxDecoration(
      color: _background,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(16),
    ),
  );

  static Widget _text(
    String value,
    double left,
    double top,
    double size,
    FontWeight weight, {
    Color color = _ink,
    double? width,
  }) => Positioned(
    left: left,
    top: top,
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
    double height = 1.17,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );

  static Widget _tap(VoidCallback callback, {String? label}) => Semantics(
    label: label,
    button: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(onTap: callback),
    ),
  );
}
