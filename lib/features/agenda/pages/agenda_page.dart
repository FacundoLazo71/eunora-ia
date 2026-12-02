import '../../../core/demo/ai_mockup.dart';
import '../../intentions/domain/intention_repository.dart';
import '../domain/contextual_agenda_plan.dart';
import '../domain/agenda_overload.dart';
import '../../wellbeing/data/mood_energy_store.dart';
import 'package:flutter/material.dart';

import '../../../core/api/api_agenda_store.dart';
import '../../habits/pages/agregar_habito_page.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../../goals/domain/goals_data.dart';
import '../../../shared/widgets/eunora_bottom_nav.dart';
import 'agenda_editor_page.dart';
import 'agenda_edit_page.dart';
import '../data/agenda_session_store.dart';
import '../domain/agenda_item.dart';
import 'agenda_replan_page.dart';
import 'agenda_server_replan_page.dart';
import '../widgets/agenda_shared_widgets.dart';
import '../../../core/theme/eunora_typography.dart';

part '../widgets/agenda_page_sections.dart';
part '../widgets/agenda_day_widgets.dart';
part '../widgets/agenda_item_widgets.dart';

// Recupera el ancho del viewport cuando los tests proporcionan un
// MediaQuery sin tamaño explícito.
double _agendaScreenWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width > 0) return width;
  final view = View.of(context);
  return view.physicalSize.width / view.devicePixelRatio;
}

/// 05.1 · Agenda · Mi día. Distribución basada en el frame Figma 82:10.
/// Los datos siguen viviendo en AgendaSessionStore: no se inventa persistencia.
class EunoraAgendaPage extends StatefulWidget {
  const EunoraAgendaPage({
    super.key,
    this.onTabSelected,
    this.store,
    this.goalsRepository,
    this.moodEnergyStore,
    this.intentionRepository,
    this.reviewRestOnOpen = false,
  });

  final ValueChanged<int>? onTabSelected;
  final AgendaSessionStore? store;
  final GoalsRepository? goalsRepository;
  final MoodEnergyStore? moodEnergyStore;
  final IntentionRepository? intentionRepository;
  final bool reviewRestOnOpen;

  @override
  State<EunoraAgendaPage> createState() => _EunoraAgendaPageState();
}

class _EunoraAgendaPageState extends State<EunoraAgendaPage> {
  static const _ink = Color(0xFF26385A);
  static const _subtle = Color(0xFF667980);

  bool scheduled = true;
  late final List<AgendaItem> _items;
  late final AgendaSessionStore _store;
  late DateTime _selectedDate;
  bool _loading = false;
  bool _busy = false;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();

    _store = widget.store ?? AgendaSessionStore();
    _items = _store.items;
    _selectedDate = DateUtils.dateOnly(DateTime.now());
    _store.addListener(_storeChanged);
    widget.moodEnergyStore?.addListener(_storeChanged);
    AiMockup.changes.addListener(_storeChanged);
    if (_store.usesServerData) {
      _loadDay();
    } else if (widget.reviewRestOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && AiMockup.visibleRestRecommendation) _replan(null);
      });
    }
  }

  void _storeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _store.removeListener(_storeChanged);
    widget.moodEnergyStore?.removeListener(_storeChanged);
    AiMockup.changes.removeListener(_storeChanged);
    super.dispose();
  }

  Future<void> _loadDay() async {
    final day = _selectedDate;
    setState(() {
      _loading = true;
      _loadError = false;
    });
    try {
      await _store.loadDay(day);
    } catch (_) {
      if (mounted && day == _selectedDate) setState(() => _loadError = true);
    } finally {
      if (mounted && day == _selectedDate) setState(() => _loading = false);
    }
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
    });
    if (_store.usesServerData) _loadDay();
  }

  Future<void> _chooseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 5),
      helpText: 'Selecciona un día',
      cancelText: 'Cancelar',
      confirmText: 'Ver día',
    );

    if (selected != null && mounted) {
      _selectDate(selected);
    }
  }

  static const _weekdays = <String>[
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static const _months = <String>[
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String _formatSelectedDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    final capitalizedWeekday =
        '${weekday[0].toUpperCase()}${weekday.substring(1)}';
    return '$capitalizedWeekday, ${date.day} de $month';
  }

  String get _agendaListTitle =>
      DateUtils.isSameDay(_selectedDate, DateTime.now())
      ? 'Agenda de hoy'
      : 'Agenda del día';

  DateTime _dateOf(AgendaItem item) =>
      DateUtils.dateOnly(item.scheduledDate ?? DateTime.now());

  List<AgendaItem> get _dayItems => _items
      .where((item) => DateUtils.isSameDay(_dateOf(item), _selectedDate))
      .toList();

  List<AgendaItem> get _visible =>
      _dayItems
          .where((item) => scheduled ? item.time != null : item.time == null)
          .toList()
        ..sort((a, b) {
          final aMinutes = a.time == null
              ? 24 * 60
              : a.time!.hour * 60 + a.time!.minute;
          final bMinutes = b.time == null
              ? 24 * 60
              : b.time!.hour * 60 + b.time!.minute;
          return aMinutes.compareTo(bMinutes);
        });

  int get _planned => _dayItems.where((item) => item.time != null).length;

  int get _done =>
      _dayItems.where((item) => item.time != null && item.completed).length;

  double get _progress => _planned == 0 ? 0 : _done / _planned;

  // El diseño de referencia es de 360 px. A 320 px evitamos que el
  // contenido de las tarjetas se comprima verticalmente: la lista ya es
  // desplazable, por lo que puede crecer sin desbordar los RenderFlex.
  bool get _narrowScreen => _agendaScreenWidth(context) < 340;

  void _selectTab(int index) {
    Navigator.pop(context);
    widget.onTabSelected?.call(index);
  }

  Future<void> _add({bool unexpected = false}) async {
    if (_busy || _loading || _loadError) return;
    if (unexpected && _store is ApiAgendaStore) {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              EunoraAgendaServerReplanPage(store: _store, day: _selectedDate),
        ),
      );
      if (mounted) await _loadDay();
      return;
    }
    final item = await Navigator.push<AgendaItem>(
      context,
      MaterialPageRoute(
        builder: (_) => EunoraAgendaEditorPage(
          unexpected: unexpected,
          goalsRepository: widget.goalsRepository,
          selectedDate: _selectedDate,
          serverPlanning: _store.usesServerData,
          onSave: _store.usesServerData ? _store.add : null,
        ),
      ),
    );
    if (!mounted || item == null) return;
    if (_store.usesServerData) return;
    if (unexpected && _store.supportsLocalReplanning) {
      await _replan(item);
    } else {
      await _mutate(() => _store.add(item));
    }
  }

  Future<void> _edit(AgendaItem item) async {
    if (_busy || _loading) return;
    if (_store is ApiAgendaStore && item.habitId != null) {
      final remote = _store;
      await _mutate(() async {
        final habit = (await remote.habits.loadHabits())
            .where((h) => h.id == item.habitId)
            .firstOrNull;
        if (habit == null || !mounted) return;
        await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => EunoraAgregarHabitoPage(
              habitRepository: remote.habits,
              goalsRepository: widget.goalsRepository,
              habit: habit,
              onTabSelected: (_) {},
            ),
          ),
        );
        await remote.load();
      });
      return;
    }
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(
        builder: (_) => _store.usesServerData
            ? EunoraAgendaEditorPage(
                initial: item,
                goalsRepository: widget.goalsRepository,
                serverPlanning: true,
                onSave: _store.update,
              )
            : EunoraAgendaEditPage(
                initial: item,
                goalsRepository: widget.goalsRepository,
              ),
      ),
    );
    if (!mounted || result == null) return;
    if (result == 'delete') {
      await _mutate(() => _store.remove(item.id));
    } else if (result is AgendaItem) {
      if (_store.usesServerData) return;
      await _mutate(() => _store.update(result));
    }
  }

  Future<void> _toggle(AgendaItem item) async {
    if (_loading || _loadError) return;
    await _mutate(() => _store.toggleCompleted(item.id));
  }

  Future<void> _mutate(Future<void> Function() operation) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await operation();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No pudimos guardar el cambio de agenda. Intenta nuevamente.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openReplan() async {
    if (_busy || _loading || _loadError) return;
    if (_store.usesServerData) { await _add(unexpected: true); return; }
    final choice = await showModalBottomSheet<String>(
      context: context, showDragHandle: true,
      builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.auto_awesome, color: EunoraTokens.purple600),
          title: const Text('Ajustar mi planificación'), subtitle: const Text('Organizar mis tareas y descansos'),
          onTap: () => Navigator.pop(ctx, 'adjust')),
        ListTile(leading: const Icon(Icons.event_available, color: EunoraTokens.purple600),
          title: const Text('Agregar un imprevisto'), subtitle: const Text('Hacer espacio para una actividad nueva'),
          onTap: () => Navigator.pop(ctx, 'unexpected')),
      ])),
    );
    if (!mounted) return;
    if (choice == 'unexpected') await _add(unexpected: true);
    if (choice == 'adjust') await _replan(null);
  }

  AgendaPlanContext _contextFor(DateTime day, {IntentionSelection? intention, List<EunoraGoal> goals = const []}) {
    final today = DateUtils.isSameDay(day, DateTime.now());
    final persona = AiMockup.enabled ? AiMockup.persona : null;
    final entry = widget.moodEnergyStore?.latest;
    final energy = today ? (entry != null && DateUtils.isSameDay(entry.recordedAt.toLocal(), day)
        ? entry.energy : persona?.dailyEnergy.last) : null;
    return AgendaPlanContext(
      intention: intention?.title, category: intention?.categoryId,
      energy: energy, focusHour: persona?.focusHour,
      sleepMinutes: today && AiMockup.enabled && AiMockup.permissions.contains('Sueño') ? AiMockup.sleepMinutes : null,
      sleepAverageMinutes: today && AiMockup.enabled ? AiMockup.sleepAverageMinutes : null,
      goals: goals,
    );
  }

  AgendaOverload? get _visibleOverload {
    if (!AiMockup.enabled || !_store.supportsLocalReplanning || _store.usesServerData) return null;
    if (_loading || _loadError) return null;
    final assessment = AgendaOverload.assess(items: _dayItems, day: _selectedDate, context: _contextFor(_selectedDate));
    if (assessment == null || _store.isOverloadDismissed(assessment.signature(_dayItems, _selectedDate))) return null;
    return assessment;
  }

  void _dismissOverload(AgendaOverload assessment) {
    _store.dismissOverload(assessment.signature(_dayItems, _selectedDate));
  }

  Future<void> _replan(AgendaItem? item, {bool reviewOverload = false}) async {
    if (_busy || _loading || _loadError) return;
    final day = _selectedDate;
    IntentionSelection? intention;
    List<EunoraGoal> goals = const [];
    try { intention = await widget.intentionRepository?.loadSelection(); } catch (_) {}
    try { goals = await widget.goalsRepository?.loadGoals() ?? const []; } catch (_) {}
    if (!mounted || !DateUtils.isSameDay(day, _selectedDate)) return;
    final today = DateUtils.isSameDay(day, DateTime.now());
    final planContext = _contextFor(day, intention: intention, goals: goals);
    final overload = reviewOverload ? AgendaOverload.assess(items: _dayItems, day: day, context: planContext) : null;
    final recommendationKey = today && AiMockup.enabled
        ? AiMockup.restRecommendationKey(day: day) : null;
    final result = await Navigator.push<ContextualAgendaPlan>(context, MaterialPageRoute(
      builder: (_) => EunoraAgendaReplanPage(newItem: item, items: List.of(_items), day: day, planContext: planContext, overload: overload),
    ));
    if (!mounted || result == null || !result.canApply) return;
    final currentDay = _items.where((i) => DateUtils.isSameDay(_dateOf(i), day)).toList();
    if (currentDay.length != result.before.length || !result.before.every(currentDay.contains)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La agenda cambió. Revisa una nueva propuesta.')));
      return;
    }
    // Compare scheduling content rather than object identity: the planner may
    // recreate objects even when there is no effective change.
    final changed = result.before.length != result.after.length ||
        result.before.any((old) => !result.after.any((next) =>
            next.id == old.id && next.time == old.time &&
            next.durationMinutes == old.durationMinutes &&
            next.title == old.title && next.completed == old.completed));
    final restKey = changed && AiMockup.visibleRestRecommendation
        ? recommendationKey : null;
    final energyKey = changed && AiMockup.visibleEnergyRecommendation
        ? recommendationKey : null;
    var applied = false;
    await _mutate(() async {
      await _store.replaceLocalDay(day, result.after);
      applied = true;
      if (restKey != null) AiMockup.dismissRestRecommendation(key: restKey);
      if (energyKey != null) AiMockup.dismissEnergyRecommendation(energyKey);
    });
    if (!mounted || !applied) return;
    setState(() => scheduled = true);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Agenda actualizada'),
      action: SnackBarAction(label: 'Deshacer', onPressed: () {
        // Do not overwrite later edits if the plan has already changed.
        final current = _items.where((i) => DateUtils.isSameDay(_dateOf(i), day)).toList();
        if (current.length == result.after.length && result.after.every(current.contains)) {
          _mutate(() async {
            await _store.replaceLocalDay(day, result.before);
            if (restKey != null) AiMockup.restoreRestRecommendation(restKey);
            if (energyKey != null) AiMockup.restoreEnergyRecommendation(energyKey);
          });
        }
      }),
    ));
  }

  void _showScheduledActivities() => setState(() => scheduled = true);

  void _showFlexibleActivities() => setState(() => scheduled = false);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF9),
    body: AgendaBackground(
      flipHorizontally: false,
      child: SafeArea(
        child: Column(
          children: [
            AgendaHeader(
              title: 'Mi día',
              subtitle: _formatSelectedDate(_selectedDate),
              trailing: IconButton(
                key: const ValueKey('agenda_header_calendar'),
                tooltip: 'Seleccionar fecha',
                onPressed: _chooseDate,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),

                icon: Image.asset(
                  'assets/icons/navigation/calendar.png',
                  width: 23,
                  height: 23,
                  color: EunoraTokens.purple600,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.calendar_month_outlined,
                    color: EunoraTokens.purple600,
                    size: 23,
                  ),
                ),
              ),
            ),
            if (_loading || _busy) const LinearProgressIndicator(),
            if (_loadError)
              TextButton.icon(
                onPressed: _loadDay,
                icon: const Icon(Icons.refresh),
                label: const Text('No pudimos cargar este día. Reintentar'),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // En móviles compactos comprimimos solamente las separaciones,
                  // no las tarjetas ni la barra de navegación.
                  final compact = constraints.maxHeight < 650;
                  final shortGap = compact ? 5.0 : 12.0;
                  return SingleChildScrollView(
                    key: const ValueKey('agenda_scroll'),
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: _days(),
                        ),
                        SizedBox(height: compact ? 8 : 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: _tabs(),
                        ),
                        SizedBox(height: compact ? 6 : 14),
                        if (scheduled) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _summary(),
                          ),
                          SizedBox(height: shortGap),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _listHeader(),
                          ),
                        ] else ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Actividades sin horario',
                                  style: EunoraTypography.sectionTitleStyle
                                      .copyWith(color: _ink),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Elige cuándo hacerlas o complétalas cuando tengas un momento.',
                                  style: EunoraTypography.bodyStyle.copyWith(
                                    color: _subtle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: compact ? 3 : 6),
                        if (_visible.isEmpty)
                          _emptyState()
                        else
                          for (final item in _visible)
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                scheduled ? 19 : 18,
                                0,
                                18,
                                scheduled ? 5 : 8,
                              ),
                              child: scheduled
                                  ? _AgendaItemCard(
                                      key: ValueKey(
                                        'agenda_activity_${item.id}',
                                      ),
                                      item: item,
                                      scheduled: scheduled,
                                      onToggle: () => _toggle(item),
                                      onEdit: () => _edit(item),
                                    )
                                  : _AgendaFlexibleCard(
                                      key: ValueKey(
                                        'agenda_activity_${item.id}',
                                      ),
                                      item: item,
                                      onComplete: () => _toggle(item),
                                      onPlan: () => _edit(item),
                                    ),
                            ),
                        if (!scheduled && _visible.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 18),
                            child: _AgendaFlexibleNotice(),
                          ),
                          const SizedBox(height: 18),
                        ],
                        const SizedBox(height: 8),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
              child: _replanNotice(overload: scheduled ? _visibleOverload : null),
            ),
            EunoraBottomNav(
              selectedIndex: 0,
              onDestinationSelected: _selectTab,
            ),
          ],
        ),
      ),
    ),
  );
}
