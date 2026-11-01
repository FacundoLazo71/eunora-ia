import 'package:flutter/material.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'domain/progress_data.dart';
import 'domain/goals_data.dart';
import 'habits/domain/habit_repository.dart';
import 'mis_habitos_page.dart';
import '../home/domain/home_repository.dart';
import 'analytics_goals_page.dart';
import 'analytics_advice_page.dart';
import 'analytics_messages_page.dart';
import 'analytics_interventions_page.dart';
import 'domain/messages_interventions.dart';
import 'data/demo_progress_repository.dart';
import 'data/goals_backed_progress_repository.dart';
import 'presentation/analytics_section_header.dart';

/// Figma 03.6 · Estadísticas · Progreso y objetivos.
/// Los valores llegan del repositorio: esta vista no inventa datos.
class EunoraAnalyticsProgressPage extends StatefulWidget {
  const EunoraAnalyticsProgressPage({
    super.key,
    required this.repository,
    required this.onTabSelected,
    this.goalsRepository,
    this.homeRepository,
    this.habitRepository,
    this.messagesInterventionsRepository,
    this.onSelectSection,
  });

  final ProgressRepository repository;
  final GoalsRepository? goalsRepository;
  final HomeRepository? homeRepository;
  final HabitRepository? habitRepository;
  final MessagesInterventionsRepository? messagesInterventionsRepository;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<String>? onSelectSection;

  @override
  State<EunoraAnalyticsProgressPage> createState() =>
      _EunoraAnalyticsProgressPageState();
}

class _EunoraAnalyticsProgressPageState
    extends State<EunoraAnalyticsProgressPage> {
  static const _assets = 'assets/images/analitica/';
  static const _ink = Color(0xFF102A31);
  static const _muted = Color(0xFF667980);
  static const _teal = Color(0xFF176B66);
  static const _border = Color(0xFFD7E4E0);

  ProgressOverview? _overview;
  bool _loading = true;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant EunoraAnalyticsProgressPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _load();
    }
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final overview = await widget.repository.loadOverview();
      if (!mounted || request != _request) {
        return;
      }
      setState(() {
        _overview = overview;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) {
        return;
      }
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  TextStyle _style(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = _ink,
    FontStyle fontStyle = FontStyle.normal,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    fontStyle: fontStyle,
  );

  void _openTab(String tab) {
    if (widget.onSelectSection != null) {
      widget.onSelectSection!(tab);
    } else if (tab == 'Resumen') {
      Navigator.of(context).maybePop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$tab: navegación no conectada.')));
    }
  }

  Future<void> _openGoals({String? initialGoalId}) async {
    final repository = widget.goalsRepository;
    if (repository == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsGoalsPage(
          repository: repository,
          homeRepository: widget.homeRepository,
          initialGoalId: initialGoalId,
          onTabSelected: (index) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            widget.onTabSelected(index);
          },
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _openHabits(ProgressOverview progress) async {
    final repository = widget.habitRepository;
    if (repository == null) {
      _openDetails(
        title: 'Mis hábitos',
        child: _emptyText(
          'Hábitos completados hoy: ${_fraction(progress.habitsCompletedToday, progress.habitsPlannedToday)}.',
        ),
      );
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => EunoraMisHabitosPage(
          repository: repository,
          goalsRepository: widget.goalsRepository,
          onTabSelected: (index) {
            Navigator.of(pageContext).popUntil((route) => route.isFirst);
            widget.onTabSelected(index);
          },
          onBack: () => Navigator.of(pageContext).pop(),
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _openMessages() async {
    final repository = widget.messagesInterventionsRepository;
    final homeRepository = widget.homeRepository;
    final goalsRepository = widget.goalsRepository;

    if (repository == null ||
        homeRepository == null ||
        goalsRepository == null) {
      _showNavigationUnavailable('Mis mensajes');
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsMessagesPage(
          repository: repository,
          homeRepository: homeRepository,
          goalsRepository: goalsRepository,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _openInterventions() async {
    final repository = widget.messagesInterventionsRepository;
    if (repository == null) {
      _showNavigationUnavailable('Intervenciones');
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsInterventionsPage(
          repository: repository,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );
    if (mounted) await _load();
  }

  void _showNavigationUnavailable(String destination) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('No se pudo abrir $destination: faltan dependencias.'),
        ),
      );
  }

  void _openDetails({required String title, required Widget child}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF7FAF9),
      builder: (_) => SafeArea(
        child: FractionallySizedBox(
          heightFactor: .65,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: _style(17, weight: FontWeight.w600)),
                const SizedBox(height: 12),
                Expanded(child: SingleChildScrollView(child: child)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF9),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: .20,
                      child: Image.asset(
                        '${_assets}resumen_fondo.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    EunoraAnalyticsSectionHeader(
                      title: 'Progreso y objetivos',
                      subtitle: 'Tus objetivos, hábitos e intervenciones.',
                      selectedTab: 'Progreso',
                      keyPrefix: 'progress_tab',
                      backKey: const ValueKey('progress_back'),
                      backIconAsset: '${_assets}volver.svg',
                      onBack: () => Navigator.of(context).maybePop(),
                      onSelectTab: _openTab,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: const ValueKey('progress_scroll'),
                        physics: const ClampingScrollPhysics(),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                              child: _body(),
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
          SizedBox(
            height: 56,
            child: EunoraBottomNav(
              selectedIndex: 2,
              onDestinationSelected: widget.onTabSelected,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _body() {
    final progress = _overview;
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 76),
        child: Center(child: CircularProgressIndicator(color: _teal)),
      );
    }
    if (_failed) {
      return _messageState(
        'No pudimos cargar tu progreso.',
        action: 'Reintentar',
        onPressed: _load,
      );
    }
    if (progress == null || !progress.hasData) {
      return _messageState(
        'Aún no hay registros de objetivos, hábitos o intervenciones.',
        action: widget.goalsRepository == null
            ? null
            : 'Crear mi primer objetivo',
        onPressed: widget.goalsRepository == null ? null : () => _openGoals(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _kpi(
                key: const ValueKey('progress_goals_kpi'),
                title: 'Objetivos cumplidos',
                value: _fraction(
                  progress.goalsCompletedThisWeek,
                  progress.goalsPlannedThisWeek,
                ),
                detail: widget.goalsRepository == null
                    ? 'esta semana'
                    : 'objetivos actuales',
                background: const Color(0xFFFFF9F0),
                border: const Color(0xFFEBC879),
                foreground: const Color(0xFF7E581F),
                asset: '${_assets}objetivos.png',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _kpi(
                key: const ValueKey('progress_breaks_kpi'),
                title: 'Vuelta a ti mismo',
                value: progress.breaksAndInterventions?.toString() ?? '—',
                detail: 'intervenciones o pausas tomadas',
                background: const Color(0xFFF7F5FF),
                border: const Color(0xFFC8BFFF),
                foreground: const Color(0xFF574B96),
                asset: '${_assets}loto.png',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _habits(progress),
        const SizedBox(height: 11),
        _sectionHeading(
          'Mis objetivos',
          'Ver todos',
          const ValueKey('progress_all_goals'),
          widget.goalsRepository != null
              ? () => _openGoals()
              : () => _openDetails(
                  title: 'Mis objetivos',
                  child: progress.goals.isEmpty
                      ? _emptyText('Todavía no tienes objetivos registrados.')
                      : Column(
                          children: [
                            for (final goal in progress.goals) ...[
                              _goalCard(goal, inSheet: true),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                ),
        ),
        const SizedBox(height: 5),
        if (progress.goals.isEmpty)
          _emptyText('Aún no hay objetivos registrados.')
        else
          for (final goal in progress.goals.take(2)) ...[
            _goalCard(goal),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 4),
        _sectionHeading(
          'Intervenciones',
          'Ver todas',
          const ValueKey('progress_all_interventions'),
          _openInterventions,
        ),
        const SizedBox(height: 5),
        _interventions(progress),
        const SizedBox(height: 10),
        _sectionHeading(
          'Mis mensajes',
          'Ver todos',
          const ValueKey('progress_all_messages'),
          _openMessages,
        ),
        const SizedBox(height: 5),
        if (progress.messages.isEmpty)
          _emptyText('Aún no hay mensajes registrados.')
        else
          _message(progress.messages.first),
        const SizedBox(height: 7),
        _sectionHeading(
          'Eunora te sugiere',
          'Más consejos',
          const ValueKey('progress_more_tips'),
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EunoraAnalyticsAdvicePage(
                advices:
                    (widget.repository is DemoProgressRepository ||
                        (widget.repository is GoalsBackedProgressRepository &&
                            (widget.repository as GoalsBackedProgressRepository)
                                .isDemo))
                    ? eunoraDemoAdvices
                    : const <EunoraAdvice>[],
                onTabSelected: (index) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  widget.onTabSelected(index);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        if (progress.suggestions.isEmpty)
          _emptyText('Aún no hay sugerencias disponibles.')
        else
          _suggestion(progress.suggestions.first),
      ],
    );
  }

  String _fraction(int? numerator, int? denominator) =>
      numerator == null || denominator == null
      ? '—'
      : '$numerator/$denominator';

  Widget _kpi({
    required Key key,
    required String title,
    required String value,
    required String detail,
    required Color background,
    required Color border,
    required Color foreground,
    required String asset,
  }) => Container(
    key: key,
    constraints: const BoxConstraints(minHeight: 74),
    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
    decoration: BoxDecoration(
      color: background,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                style: _style(9, weight: FontWeight.w600, color: foreground),
              ),
              Text(
                value,
                style: _style(19, weight: FontWeight.bold, color: foreground),
              ),
              Text(detail, style: _style(9, color: _muted)),
            ],
          ),
        ),
        Image.asset(
          asset,
          width: 40,
          height: 42,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox(width: 40),
        ),
      ],
    ),
  );

  Widget _habits(ProgressOverview progress) => Material(
    color: const Color(0xFFF0FBF8),
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Color(0xFF9ADAC8)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: InkWell(
      key: const ValueKey('progress_habits'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => _openHabits(progress),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Image.asset(
              '${_assets}progress_habit.png',
              width: 34,
              height: 30,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.autorenew, size: 29, color: _teal),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Mis hábitos',
                    style: _style(9, weight: FontWeight.w600, color: _teal),
                  ),
                  Text(
                    '${_fraction(progress.habitsCompletedToday, progress.habitsPlannedToday)} completados hoy',
                    style: _style(9, color: _muted),
                  ),
                ],
              ),
            ),
            Text('Ver todos', style: _style(10, color: _teal)),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 19, color: _teal),
          ],
        ),
      ),
    ),
  );

  Widget _sectionHeading(
    String title, [
    String? link,
    Key? key,
    VoidCallback? onPressed,
  ]) => Row(
    children: [
      Expanded(
        child: Text(title, style: _style(12, weight: FontWeight.w600)),
      ),
      if (link != null && onPressed != null)
        TextButton(
          key: key,
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 24),
            padding: const EdgeInsets.symmetric(horizontal: 2),
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(link, style: _style(10, color: _teal)),
        ),
    ],
  );

  Widget _goalCard(ProgressGoal goal, {bool inSheet = false}) {
    final isStudy = goal.kind == ProgressGoalKind.study;
    final bg = isStudy ? const Color(0xFFF3F7FD) : const Color(0xFFF7F5FF);
    final border = isStudy ? const Color(0xFFA9C8F2) : const Color(0xFFC8BFFF);
    final tone = isStudy ? const Color(0xFF5F92DA) : const Color(0xFF8B7ED8);
    final barBg = isStudy ? const Color(0xFFCFE1FA) : const Color(0xFFDED6FF);
    final icon = isStudy
        ? '${_assets}progress_goal_clipboard.png'
        : '${_assets}progress_goal_leaves.png';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey(
          inSheet
              ? 'progress_sheet_goal_${goal.id}'
              : 'progress_goal_${goal.id}',
        ),
        borderRadius: BorderRadius.circular(10),
        onTap: inSheet
            ? null
            : widget.goalsRepository == null
            ? () => _openDetails(
                title: goal.title,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Categoría: ${goal.category}',
                      style: _style(12, color: _muted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tareas completadas: ${_fraction(goal.completedTasks, goal.totalTasks)}',
                      style: _style(13),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: LinearProgressIndicator(
                        value: goal.completion,
                        minHeight: 9,
                        backgroundColor: barBg,
                        valueColor: AlwaysStoppedAnimation<Color>(tone),
                      ),
                    ),
                  ],
                ),
              )
            : () => _openGoals(initialGoalId: goal.id),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.fromLTRB(11, 7, 8, 7),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isStudy
                      ? const Color(0xFFE5F0FF)
                      : const Color(0xFFEEE9FF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  icon,
                  width: 26,
                  height: 26,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    isStudy
                        ? Icons.assignment_turned_in_outlined
                        : Icons.spa_outlined,
                    color: tone,
                    size: 23,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            goal.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _style(11, weight: FontWeight.w600),
                          ),
                        ),
                        if (!inSheet) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: barBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              goal.category,
                              maxLines: 1,
                              style: _style(
                                8,
                                color: isStudy
                                    ? const Color(0xFF2E446B)
                                    : const Color(0xFF574B96),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '${goal.completedTasks} de ${goal.totalTasks} tareas',
                      style: _style(10, color: _muted),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: goal.completion,
                        minHeight: 9,
                        backgroundColor: barBg,
                        valueColor: AlwaysStoppedAnimation<Color>(tone),
                      ),
                    ),
                  ],
                ),
              ),
              if (!inSheet) Icon(Icons.chevron_right, size: 18, color: tone),
            ],
          ),
        ),
      ),
    );
  }

  Widget _interventions(ProgressOverview progress) => Material(
    color: const Color(0xFFF7F5FF),
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Color(0xFFC8BFFF)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: InkWell(
      key: const ValueKey('progress_interventions'),
      borderRadius: BorderRadius.circular(14),
      onTap: _openInterventions,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Container(
              height: 35,
              width: 35,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFEEE9FF),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                '${_assets}progress_intervention.png',
                width: 22,
                height: 20,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 19,
                  color: Color(0xFF8B7ED8),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${progress.interventionsTaken?.toString() ?? '—'} intervenciones · ${progress.pausesTaken?.toString() ?? '—'} pausa${progress.pausesTaken == 1 ? '' : 's'}',
                    style: _style(
                      11,
                      weight: FontWeight.w600,
                      color: const Color(0xFF574B96),
                    ),
                  ),
                  Text(
                    'Consideraste ${progress.helpfulInterventions?.toString() ?? '—'} útiles',
                    style: _style(9, color: _muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: Color(0xFF574B96)),
          ],
        ),
      ),
    ),
  );

  Widget _message(String message) => Container(
    key: ValueKey('progress_message_$message'),
    constraints: const BoxConstraints(minHeight: 55),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF6F7),
      border: Border.all(color: const Color(0xFFEFAFBE)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Container(
          height: 40,
          width: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFFBE0E6),
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            '${_assets}pattern_mood.png',
            width: 25,
            height: 25,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.favorite_border, color: Color(0xFFC16A83)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            message,
            style: _style(
              10,
              color: const Color(0xFF8F4655),
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _suggestion(String suggestion) => Container(
    key: ValueKey('progress_suggestion_$suggestion'),
    constraints: const BoxConstraints(minHeight: 77),
    padding: const EdgeInsets.fromLTRB(17, 14, 17, 14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3CE),
      image: const DecorationImage(
        image: AssetImage('${_assets}progress_suggestion_banner.png'),
        fit: BoxFit.fill,
      ),
      border: Border.all(color: const Color(0xFFFECF79)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Text(
          suggestion,
          textAlign: TextAlign.center,
          style: _style(12, weight: FontWeight.w500, color: Colors.black),
        ),
      ),
    ),
  );

  Widget _messageState(
    String text, {
    String? action,
    VoidCallback? onPressed,
  }) => Container(
    key: const ValueKey('progress_empty'),
    padding: const EdgeInsets.all(22),
    margin: const EdgeInsets.only(top: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Text(
          text,
          style: _style(12, color: _muted),
          textAlign: TextAlign.center,
        ),
        if (action != null && onPressed != null) ...[
          const SizedBox(height: 9),
          TextButton(onPressed: onPressed, child: Text(action)),
        ],
      ],
    ),
  );

  Widget _emptyText(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: _style(11, color: _muted),
    ),
  );
}
