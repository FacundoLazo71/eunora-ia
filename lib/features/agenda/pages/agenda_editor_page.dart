import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../../goals/domain/goals_data.dart';
import '../domain/agenda_item.dart';
import '../widgets/agenda_shared_widgets.dart';

part '../widgets/agenda_editor_page_widgets.dart';

/// 05.3 · Crear y editar una actividad.
/// Los objetivos se obtienen del mismo repositorio que utiliza Analítica.
class EunoraAgendaEditorPage extends StatefulWidget {
  const EunoraAgendaEditorPage({
    super.key,
    this.initial,
    this.unexpected = false,
    this.goalsRepository,
    this.selectedDate,
  });

  final AgendaItem? initial;
  final bool unexpected;
  final GoalsRepository? goalsRepository;
  final DateTime? selectedDate;

  @override
  State<EunoraAgendaEditorPage> createState() => _EunoraAgendaEditorPageState();
}

class _EunoraAgendaEditorPageState extends State<EunoraAgendaEditorPage> {
  late final TextEditingController _title;
  late AgendaActivityKind _kind;
  TimeOfDay? _time;
  int _duration = 30;
  String? _goalId;
  List<EunoraGoal> _goals = const [];

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(
      text:
          widget.initial?.title ??
          (widget.unexpected ? 'Reunión inesperada' : ''),
    );
    _kind = widget.initial?.kind ?? AgendaActivityKind.wellbeing;
    _time = widget.initial?.time;
    _duration = widget.initial?.durationMinutes ?? 30;
    _goalId = widget.initial?.goalId;
    widget.goalsRepository?.addListener(_loadGoals);
    _loadGoals();
  }

  @override
  void didUpdateWidget(covariant EunoraAgendaEditorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.goalsRepository != widget.goalsRepository) {
      oldWidget.goalsRepository?.removeListener(_loadGoals);
      widget.goalsRepository?.addListener(_loadGoals);
      _loadGoals();
    }
  }

  @override
  void dispose() {
    widget.goalsRepository?.removeListener(_loadGoals);
    _title.dispose();
    super.dispose();
  }

  Future<void> _loadGoals() async {
    final repository = widget.goalsRepository;
    if (repository == null) return;
    try {
      final goals = await repository.loadGoals();
      if (!mounted || widget.goalsRepository != repository) return;
      setState(() {
        _goals = goals;
        // Un objetivo eliminado ya no debe mantenerse vinculado.
        if (_goalId != null && !goals.any((goal) => goal.id == _goalId)) {
          _goalId = null;
        }
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudieron cargar los objetivos.')),
        );
      }
    }
  }

  Future<void> _chooseGoal() async {
    final repository = widget.goalsRepository;
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Los objetivos no están disponibles.')),
      );
      return;
    }
    // Se consulta nuevamente al abrir para incluir objetivos recién creados.
    try {
      final goals = await repository.loadGoals();
      if (!mounted) return;
      setState(() => _goals = goals);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudieron cargar los objetivos.')),
        );
      }
      return;
    }

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFBFCFA),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vincular a un objetivo',
                style: TextStyle(
                  fontSize: 18,
                  color: EunoraTokens.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Elige uno de tus objetivos. Puedes cambiarlo después.',
                style: TextStyle(fontSize: 12, color: EunoraTokens.muted),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * .52,
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      key: const ValueKey('agenda_goal_none'),
                      leading: const Icon(Icons.link_off_outlined),
                      title: const Text('Sin objetivo'),
                      trailing: _goalId == null
                          ? const Icon(
                              Icons.check_circle,
                              color: EunoraTokens.purple600,
                            )
                          : null,
                      onTap: () => Navigator.pop(sheetContext, '__none__'),
                    ),
                    for (final goal in _goals)
                      ListTile(
                        key: ValueKey('agenda_goal_${goal.id}'),
                        leading: const Icon(
                          Icons.track_changes_outlined,
                          color: EunoraTokens.amber600,
                        ),
                        title: Text(goal.title),
                        trailing: goal.id == _goalId
                            ? const Icon(
                                Icons.check_circle,
                                color: EunoraTokens.purple600,
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(sheetContext, goal.id),
                      ),
                    if (_goals.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Aún no tienes objetivos. Puedes crearlos en Analítica > Progreso > Mis objetivos.',
                          style: TextStyle(
                            color: EunoraTokens.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => _goalId = selected == '__none__' ? null : selected);
  }

  Future<void> _chooseTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Elegir horario',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (result != null && mounted) setState(() => _time = result);
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe el nombre de la actividad.')),
      );
      return;
    }
    Navigator.pop(
      context,
      AgendaItem(
        id:
            widget.initial?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        subtitle: widget.unexpected ? 'Personal' : '$_duration min',
        kind: _kind,
        time: _time,
        completed: widget.initial?.completed ?? false,
        durationMinutes: _duration,
        goalId: _goalId,
        scheduledDate:
            widget.initial?.scheduledDate ??
            widget.selectedDate ??
            DateUtils.dateOnly(DateTime.now()),
      ),
    );
  }

  void _selectKind(AgendaActivityKind kind) => setState(() => _kind = kind);

  void _clearTime() => setState(() => _time = null);

  void _selectDuration(int value) => setState(() => _duration = value);

  @override
  Widget build(BuildContext context) => _buildEditorPage(context);
}
