import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import '../../shared/state/eunora_user_store.dart';
import '../../shared/widgets/eunora_bottom_nav.dart';
import 'data/mood_energy_store.dart';
import 'domain/home_dashboard.dart';
import 'domain/home_repository.dart';
import 'presentation_formatters.dart';
import '../agenda/agenda_models.dart';

/// Figma: App Screens > 01 · Inicio / Mi día (nodo 1:329, 360×800).
/// Toda la información del usuario llega por [HomeRepository]. La UI no conoce
/// datos de demostración ni construye respuestas del backend.
class EunoraHomePage extends StatefulWidget {
  const EunoraHomePage({
    super.key,
    required this.repository,
    this.onTabSelected,
    this.onOpenHabits,
    this.onOpenFocusTimes,
    this.onOpenMoodEnergy,
    this.moodEnergyStore,
    this.userStore,
    this.onOpenConsciousUse,
    this.onOpenAgenda,
    this.onOpenPause,
    this.onOpenIntention,
    this.agendaStore,
  });

  final HomeRepository repository;
  final ValueChanged<int>? onTabSelected;
  final Future<void> Function()? onOpenHabits;
  final Future<void> Function()? onOpenFocusTimes;
  final Future<void> Function()? onOpenMoodEnergy;
  final MoodEnergyStore? moodEnergyStore;
  final EunoraUserStore? userStore;
  final Future<void> Function()? onOpenConsciousUse;
  final Future<void> Function()? onOpenAgenda;
  final Future<void> Function()? onOpenPause;
  final Future<void> Function()? onOpenIntention;
  final AgendaSessionStore? agendaStore;

  @override
  State<EunoraHomePage> createState() => _EunoraHomePageState();
}

class _EunoraHomePageState extends State<EunoraHomePage>
    with WidgetsBindingObserver {
  static const _ink = Color(0xFF102A31);
  static const _secondary = Color(0xFF667980);
  static const _green = Color(0xFF176B66);
  static const _border = Color(0xFFE4E9F0);
  static const _imageDir = 'assets/images/inicio/';

  HomeDashboard? _dashboard;
  bool _loading = true;
  bool _loadFailed = false;
  int _requestVersion = 0;
  final Set<String> _savingActivityIds = <String>{};

  String _homeIdForAgendaId(String id) {
    return switch (id) {
      'morning' => 'demo-rutina',
      'project' => 'demo-proyecto',
      'meeting' => 'demo-reunion',
      'lunch' => 'demo-almuerzo',
      _ => id,
    };
  }

  String _agendaIdForHomeId(String id) {
    return switch (id) {
      'demo-rutina' => 'morning',
      'demo-proyecto' => 'project',
      'demo-reunion' => 'meeting',
      'demo-almuerzo' => 'lunch',
      _ => id,
    };
  }

  List<AgendaActivity> _activitiesForHome(HomeDashboard dashboard) {
    final store = widget.agendaStore;

    if (store == null) {
      return [...dashboard.activities]
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    }

    const initialDemoIds = {
      'morning',
      'project',
      'meeting',
      'lunch',
      'book',
      'room',
      'walk',
    };

    final dashboardIds = dashboard.activities
        .map((activity) => activity.id)
        .toSet();

    final day = DateUtils.dateOnly(dashboard.date);

    // Inicio muestra únicamente actividades cuya fecha corresponde
    // al día actual del dashboard. Los registros antiguos sin fecha
    // se consideran del día de hoy para mantener compatibilidad.

    final selectedDayItems = store.items.where((item) {
      final itemDate = DateUtils.dateOnly(item.scheduledDate ?? dashboard.date);

      // Las actividades demo deben respetar la fecha
      // del HomeRepository, aunque tengan otra fecha inicial.
      final isInitialDemo =
          initialDemoIds.contains(item.id) &&
          dashboardIds.contains(_homeIdForAgendaId(item.id));

      return DateUtils.isSameDay(itemDate, day) || isInitialDemo;
    });

    // Solo mostrar las actividades iniciales que también
    // existen en HomeRepository, o actividades creadas por el usuario.
    final visibleItems = selectedDayItems.where((item) {
      final homeId = _homeIdForAgendaId(item.id);

      return dashboardIds.contains(homeId) || !initialDemoIds.contains(item.id);
    });

    final agendaActivities = visibleItems.map((item) {
      final time = item.time;

      final startsAt = time == null
          ? DateTime(day.year, day.month, day.day, 23, 59)
          : DateTime(day.year, day.month, day.day, time.hour, time.minute);

      return AgendaActivity(
        id: _homeIdForAgendaId(item.id),
        startsAt: startsAt,
        title: item.title,
        category: switch (item.kind) {
          AgendaActivityKind.personal => AgendaCategory.personal,
          AgendaActivityKind.study => AgendaCategory.study,
          AgendaActivityKind.wellbeing => AgendaCategory.wellbeing,
          AgendaActivityKind.work => AgendaCategory.other,
        },
        completed: item.completed,
        hasFixedTime: time != null,
      );
    }).toList();

    final habits = dashboard.activities
        .where((activity) => activity.id.startsWith('habit:'))
        .toList();

    return [...agendaActivities, ...habits]
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.userStore?.addListener(_handleUserChanged);
    widget.agendaStore?.addListener(_handleAgendaChanged);
    _loadToday(showLoading: false);
  }

  @override
  void dispose() {
    widget.userStore?.removeListener(_handleUserChanged);
    widget.agendaStore?.removeListener(_handleAgendaChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadToday(showLoading: false);
    }
  }

  @override
  void didUpdateWidget(covariant EunoraHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userStore != widget.userStore) {
      oldWidget.userStore?.removeListener(_handleUserChanged);
      widget.userStore?.addListener(_handleUserChanged);
    }
    if (oldWidget.repository != widget.repository) {
      _dashboard = null;
      _loading = true;
      _loadFailed = false;
      _loadToday(showLoading: false);
    }
    if (oldWidget.agendaStore != widget.agendaStore) {
      oldWidget.agendaStore?.removeListener(_handleAgendaChanged);
      widget.agendaStore?.addListener(_handleAgendaChanged);
    }
  }

  void _handleUserChanged() {
    if (mounted) setState(() {});
  }

  void _handleAgendaChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadToday({bool showLoading = true}) async {
    final requestVersion = ++_requestVersion;
    final repository = widget.repository;
    if (showLoading) {
      setState(() {
        _loading = true;
        _loadFailed = false;
      });
    }
    try {
      final dashboard = await repository.loadToday();
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _dashboard = dashboard;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _openHabits() async {
    final open = widget.onOpenHabits;
    if (open == null) return;
    await open();
    if (!mounted) return;
    await _loadToday(showLoading: false);
  }

  // Al regresar de las pantallas de Analítica, también se recuperan los
  // cambios de hábitos hechos desde Progreso -> Mis hábitos.
  Future<void> _openFocusTimes() async {
    final open = widget.onOpenFocusTimes;
    if (open == null) return;
    await open();
    if (!mounted) return;
    await _loadToday(showLoading: false);
  }

  Future<void> _openConsciousUse() async {
    final open = widget.onOpenConsciousUse;
    if (open == null) return;
    await open();
    if (!mounted) return;
    await _loadToday(showLoading: false);
  }

  Future<void> _openMoodEnergy() async {
    final open = widget.onOpenMoodEnergy;
    if (open == null) return;
    await open();
    // El mismo Home vuelve a renderizar el último registro tras cerrar
    // la pantalla de valoración; no depende del texto estático del demo.
    if (mounted) setState(() {});
  }

  Future<void> _openAgenda() async {
    await widget.onOpenAgenda?.call();
    if (mounted) await _loadToday(showLoading: false);
  }

  Future<void> _openIntention() async {
    final open = widget.onOpenIntention;
    if (open == null) return;
    await open();
    if (mounted) await _loadToday(showLoading: false);
  }

  Future<void> _openPause() async {
    await widget.onOpenPause?.call();
  }

  Future<void> _toggleActivity(AgendaActivity activity) async {
    if (_savingActivityIds.contains(activity.id)) return;

    setState(() {
      _savingActivityIds.add(activity.id);
    });

    try {
      // Obtener el estado actualizado del día actual.
      final current = await widget.repository.loadToday();

      if (!mounted) return;

      final matching = current.activities
          .where((candidate) => candidate.id == activity.id)
          .toList();

      // Buscar también la actividad en Agenda.
      final store = widget.agendaStore;
      final agendaId = _agendaIdForHomeId(activity.id);

      AgendaItem? agendaItem;

      if (store != null) {
        for (final item in store.items) {
          if (item.id == agendaId) {
            agendaItem = item;
            break;
          }
        }
      }

      // Si no existe en ninguno de los dos repositorios,
      // no hay nada que actualizar.
      if (matching.isEmpty && agendaItem == null) return;

      // Determinar el nuevo estado utilizando los datos actuales.
      late final bool nextCompleted;

      if (matching.isNotEmpty) {
        nextCompleted = !matching.first.completed;
      } else if (agendaItem != null) {
        nextCompleted = !agendaItem.completed;
      } else {
        return;
      }

      // Actualizar HomeRepository.
      if (matching.isNotEmpty) {
        await widget.repository.setActivityCompleted(
          activityId: activity.id,
          completed: nextCompleted,
        );
      }

      if (!mounted) return;

      // Actualizar AgendaSessionStore.
      if (store != null && agendaItem != null) {
        await store.update(agendaItem.copyWith(completed: nextCompleted));
      }

      // Recargar Inicio con los datos actualizados.
      final updated = await widget.repository.loadToday();

      if (!mounted) return;

      setState(() {
        _dashboard = updated;
      });
    } catch (_) {
      if (!mounted) return;

      _notice('No fue posible actualizar esta actividad.');
    } finally {
      if (mounted) {
        setState(() {
          _savingActivityIds.remove(activity.id);
        });
      }
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _unavailable(String screen) =>
      _notice('$screen: pantalla por implementar en la siguiente etapa.');

  void _selectTab(int index) {
    if (widget.onTabSelected != null) {
      widget.onTabSelected!(index);
    } else if (index != 0) {
      _unavailable(['Inicio', 'Enfoque', 'Analítica', 'Perfil'][index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _dashboard == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF7FAF9),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: _green),
                SizedBox(height: 16),
                Text('Cargando tu día...'),
              ],
            ),
          ),
        ),
      );
    }

    if (_loadFailed) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7FAF9),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No pudimos cargar tu día.'),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _loadToday(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dashboard = _dashboard;
    if (dashboard == null) return const SizedBox.shrink();
    final activities = _activitiesForHome(dashboard);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF9),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = width / 360;
            final canvasHeight = activities.isEmpty
                ? 549.0
                : 445.0 + activities.length * 54.0 + 22.0;
            return Stack(
              fit: StackFit.expand,
              children: [
                // Mismo fondo ilustrado y opacidad del frame original de Figma.
                Positioned.fill(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: .22,
                      child: Image.asset(
                        '${_imageDir}inicio_fondo.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: SizedBox(
                          width: width,
                          height: canvasHeight * scale,
                          child: FittedBox(
                            fit: BoxFit.fill,
                            child: SizedBox(
                              width: 360,
                              height: canvasHeight,
                              child: _homeCanvas(dashboard, activities),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 56,
                      child: EunoraBottomNav(
                        selectedIndex: 0,
                        onDestinationSelected: _selectTab,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _homeCanvas(HomeDashboard dashboard, List<AgendaActivity> activities) {
    final intention = dashboard.currentIntention;
    final metrics = dashboard.metrics;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Encabezado del diseño original; el nombre puede ser anónimo.
        _at(10, 24, 40, 40, Image.asset('${_imageDir}logo_eunora.png')),
        _text(
          HomeFormatters.greeting(
            widget.userStore?.savedDisplayName ?? dashboard.displayName,
          ),
          57,
          26,
          18,
          FontWeight.w600,
          width: 285,
        ),
        _text(
          'Hoy es un buen día para elegir.',
          57,
          46,
          11,
          FontWeight.w400,
          color: _secondary,
        ),

        // Intención activa. Una ausencia real muestra un estado vacío.
        _at(17, 72, 324, 96, _card(radius: 18)),
        _at(30, 89, 38, 38, _circle(const Color(0xFFDDF4EC), radius: 19)),
        _at(37, 97, 25, 25, Image.asset('${_imageDir}intencion_brujula.png')),
        _text(
          'Tu intención actual',
          78,
          87,
          11,
          FontWeight.w500,
          color: _green,
        ),
        _text(
          intention?.title ?? 'Aún no tienes una intención',
          78,
          103,
          14,
          FontWeight.w600,
          width: 245,
        ),
        _text(
          HomeFormatters.labelOrEmpty(intention?.supportingMessage) == '—'
              ? (intention == null
                    ? 'Puedes crear una cuando quieras'
                    : 'Tu intención te acompaña durante el día')
              : intention!.supportingMessage!.trim(),
          78,
          121,
          12,
          FontWeight.w400,
          color: _secondary,
          width: 246,
          maxLines: 2,
          height: 1.15,
        ),
        _at(
          17,
          72,
          324,
          96,
          KeyedSubtree(
            key: const ValueKey('home_current_intention'),
            child: _hitTarget(_openIntention),
          ),
        ),

        _text(
          'Menos prisa.\nMás intención.',
          17,
          181,
          22,
          FontWeight.w600,
          height: 1.13,
        ),

        _metric(
          8,
          243,
          HomeFormatters.habits(metrics),
          'Hábitos clave',
          'indicador_habitos.png',
          iconX: 12,
          iconY: 14,
          iconW: 22,
          iconH: 20,
          onTap: _openHabits,
        ),
        _metric(
          184,
          243,
          HomeFormatters.focus(metrics),
          'Enfoque total',
          'indicador_tiempo.png',
          iconX: 13,
          iconY: 14,
          iconW: 20,
          iconH: 20,
          onTap: _openFocusTimes,
          tapKey: const ValueKey('home_metric_focus_total'),
        ),
        _metric(
          8,
          301,
          widget.moodEnergyStore?.latest == null
              ? HomeFormatters.labelOrEmpty(metrics.energyLabel)
              : MoodEnergyStore.moodLabel(widget.moodEnergyStore!.latest!.mood),
          'Ánimo y energía',
          'indicador_energia.png',
          iconX: 14,
          iconY: 15,
          iconW: 18,
          iconH: 18,
          onTap: _openMoodEnergy,
          tapKey: const ValueKey('home_metric_mood_energy'),
        ),
        _metric(
          184,
          301,
          HomeFormatters.labelOrEmpty(metrics.consciousUseLabel),
          'Uso consciente',
          'indicador_uso_consciente.png',
          iconX: 12,
          iconY: 13,
          iconW: 23,
          iconH: 22,
          textX: 45,
          onTap: _openConsciousUse,
          tapKey: const ValueKey('home_metric_conscious_use'),
        ),

        _at(
          8,
          359,
          341,
          50,
          _card(
            background: EunoraTokens.purple50,
            border: EunoraTokens.purple300,
            radius: 14,
          ),
        ),
        _at(17, 369, 28, 28, _circle(EunoraTokens.purple100, radius: 14)),
        _at(20, 372, 22, 22, Image.asset('${_imageDir}loto_pausa.png')),
        _text('Pausa consciente', 55, 367, 14, FontWeight.w600),
        _text(
          '¿Necesitas un momento?',
          55,
          386,
          10,
          FontWeight.w400,
          color: _secondary,
        ),
        _at(
          218,
          372,
          113,
          22,
          DecoratedBox(
            decoration: BoxDecoration(
              color: EunoraTokens.purple200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        _text(
          'Reconectar contigo',
          228,
          377,
          10,
          FontWeight.w400,
          color: EunoraTokens.purple700,
        ),
        _at(8, 359, 341, 50, _hitTarget(_openPause)),

        _text('Mi agenda de hoy', 17, 421, 14, FontWeight.w600),
        _text('Ver todo', 289, 422, 11, FontWeight.w500, color: _green),
        _at(279, 415, 68, 27, _hitTarget(_openAgenda)),
        if (activities.isEmpty)
          _at(
            17,
            445,
            324,
            86,
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: _border),
              ),
              child: const Center(
                child: Text(
                  'No tienes actividades programadas para hoy',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: _secondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        for (var i = 0; i < activities.length; i++)
          _agendaRow(activities[i], 445 + i * 54.0),
      ],
    );
  }

  Widget _metric(
    double x,
    double y,
    String value,
    String label,
    String iconName, {
    required double iconX,
    required double iconY,
    required double iconW,
    required double iconH,
    double textX = 47,
    VoidCallback? onTap,
    Key? tapKey,
  }) => Positioned(
    left: x,
    top: y,
    width: 165,
    height: 50,
    child: Stack(
      children: [
        Positioned.fill(child: _card(radius: 14)),
        Positioned(
          left: 9,
          top: 10,
          child: _circle(const Color(0xFFDDF4EC), radius: 14),
        ),
        Positioned(
          left: iconX,
          top: iconY,
          width: iconW,
          height: iconH,
          child: Image.asset('$_imageDir$iconName', fit: BoxFit.fill),
        ),
        Positioned(
          left: textX,
          top: value == 'En equilibrio' ? 10 : 8,
          width: 165 - textX - 5,
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(14, FontWeight.w600),
          ),
        ),
        Positioned(
          left: textX,
          top: 27,
          width: 165 - textX - 5,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(10, FontWeight.w400, color: _secondary),
          ),
        ),
        if (onTap != null)
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: tapKey,
                onTap: onTap,
                borderRadius: BorderRadius.circular(14),
                child: const SizedBox.expand(),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _agendaRow(AgendaActivity activity, double top) {
    final busy = _savingActivityIds.contains(activity.id);
    return Stack(
      children: [
        _text(
          activity.hasFixedTime
              ? HomeFormatters.time(activity.startsAt)
              : 'Sin hora',
          15,
          top + 8,
          activity.hasFixedTime ? 11 : 9,
          FontWeight.w500,
          color: _secondary,
          width: 45,
          maxLines: 1,
        ),
        _at(
          61,
          top,
          280,
          48,
          Material(
            color: Colors.white,
            shape: const RoundedRectangleBorder(
              side: BorderSide(color: _border),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: InkWell(
              key: ValueKey('home_activity_${activity.id}'),
              onTap: busy ? null : () => _toggleActivity(activity),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 4,
                    child: ColoredBox(color: _stripeColor(activity.category)),
                  ),
                  Positioned(
                    left: 13,
                    top: 7,
                    width: 221,
                    child: Text(
                      activity.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(12, FontWeight.w600),
                    ),
                  ),
                  Positioned(
                    left: 13,
                    top: 25,
                    width: 221,
                    child: Text(
                      HomeFormatters.category(activity.category),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(10, FontWeight.w400, color: _secondary),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 13,
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: _green, width: 1),
                        ),
                        child: busy
                            ? const Padding(
                                padding: EdgeInsets.all(3),
                                child: CircularProgressIndicator(
                                  strokeWidth: 1,
                                  color: _green,
                                ),
                              )
                            : activity.completed
                            ? const Icon(Icons.check, size: 14, color: _green)
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Color _stripeColor(AgendaCategory category) => switch (category) {
    AgendaCategory.personal => EunoraTokens.pink300,
    AgendaCategory.study => EunoraTokens.blue400,
    AgendaCategory.wellbeing => const Color(0xFFA9A1F6),
    AgendaCategory.habits => EunoraTokens.teal400,
    AgendaCategory.other => EunoraTokens.neutral400,
  };

  static Widget _at(
    double left,
    double top,
    double width,
    double height,
    Widget child,
  ) => Positioned(
    left: left,
    top: top,
    width: width,
    height: height,
    child: child,
  );

  static Widget _text(
    String text,
    double left,
    double top,
    double size,
    FontWeight weight, {
    Color color = _ink,
    double height = 1.17,
    double? width,
    int? maxLines,
  }) => Positioned(
    left: left,
    top: top,
    width: width,
    child: Text(
      text,
      maxLines: maxLines,
      overflow: width == null ? null : TextOverflow.ellipsis,
      style: _style(size, weight, color: color, height: height),
    ),
  );

  static TextStyle _style(
    double size,
    FontWeight weight, {
    Color color = _ink,
    double height = 1.17,
  }) => TextStyle(
    color: color,
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    height: height,
  );

  static Widget _card({
    Color background = Colors.white,
    Color border = _border,
    double radius = 14,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      border: Border.all(color: border, width: 1),
      borderRadius: BorderRadius.circular(radius),
    ),
  );

  static Widget _circle(Color color, {double radius = 14}) => SizedBox(
    height: radius * 2,
    width: radius * 2,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );

  static Widget _hitTarget(VoidCallback onTap) => Material(
    color: Colors.transparent,
    child: InkWell(onTap: onTap),
  );
}
