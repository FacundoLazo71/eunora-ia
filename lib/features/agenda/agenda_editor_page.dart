import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import '../analytics/domain/goals_data.dart';
import 'agenda_models.dart';
import 'agenda_widgets.dart';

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

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final title = widget.unexpected
        ? 'Agregar actividad inesperada'
        : editing
        ? 'Editar actividad'
        : 'Nueva actividad';
    final subtitle = widget.unexpected
        ? 'Añade lo que apareció en tu día'
        : editing
        ? 'Modifica o elimina una actividad'
        : 'Agrega algo que quieras cuidar hoy';
    final selectedGoal = _goals.where((goal) => goal.id == _goalId);
    final goalTitle = selectedGoal.isEmpty
        ? 'Seleccionar un objetivo'
        : selectedGoal.first.title;

    return Scaffold(
      body: SafeArea(
        child: AgendaBackground(
          flipHorizontally: true,
          child: Column(
            children: [
              AgendaHeader(title: title, subtitle: subtitle),
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('agenda_editor_scroll'),
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _Label('¿Qué quieres hacer?'),
                          const SizedBox(height: 7),
                          TextField(
                            key: const ValueKey('agenda_activity_title'),
                            controller: _title,
                            decoration: InputDecoration(
                              hintText: 'Leer un libro',
                              suffixIcon: const Icon(Icons.edit_outlined),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 15,
                                horizontal: 14,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: EunoraTokens.border,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: EunoraTokens.purple600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          const _Label('¿Qué tipo de actividad es?'),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              for (final kind in AgendaActivityKind.values) ...[
                                if (kind != AgendaActivityKind.values.first)
                                  const SizedBox(width: 8),
                                Expanded(
                                  child: AgendaChoiceChip(
                                    key: ValueKey('agenda_kind_${kind.name}'),
                                    label: const [
                                      'Bienestar',
                                      'Estudio',
                                      'Personal',
                                      'Trabajo',
                                    ][kind.index],
                                    selected: _kind == kind,
                                    selectedColor: const [
                                      EunoraTokens.purple100,
                                      EunoraTokens.blue100,
                                      EunoraTokens.pink100,
                                      EunoraTokens.teal100,
                                    ][kind.index],
                                    alwaysColored: true,
                                    onTap: () => setState(() => _kind = kind),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 25),
                          const _Label('¿Cuándo quieres hacerlo?'),
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              Expanded(
                                child: _TimeOption(
                                  key: const ValueKey('agenda_choose_time'),
                                  label:
                                      _time?.format(context) ??
                                      'Elegir horario',
                                  icon: Icons.schedule_outlined,
                                  backgroundColor: Colors.white,
                                  selected: _time != null,
                                  onTap: _chooseTime,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _TimeOption(
                                  key: const ValueKey('agenda_no_time'),
                                  label: 'Sin horario',
                                  backgroundColor: EunoraTokens.teal100,
                                  selected: _time == null,
                                  onTap: () => setState(() => _time = null),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 29),
                          const _Label('Duración estimada'),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              for (final value in const [15, 30, 45, 60]) ...[
                                if (value != 15) const SizedBox(width: 10),
                                Expanded(
                                  child: AgendaChoiceChip(
                                    key: ValueKey('agenda_duration_$value'),
                                    label: value == 60 ? 'Otra' : '$value min',
                                    selected: _duration == value,
                                    selectedColor: EunoraTokens.blue100,
                                    onTap: () =>
                                        setState(() => _duration = value),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 28),
                          const _Label('Vincular a un objetivo'),
                          const SizedBox(height: 8),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              key: const ValueKey('agenda_select_goal'),
                              onTap: _chooseGoal,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 54,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: EunoraTokens.border,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/analitica/objetivos.png',
                                      width: 32,
                                      height: 32,
                                      fit: BoxFit.contain,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        goalTitle,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: EunoraTokens.ink,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: EunoraTokens.muted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (widget.unexpected) ...[
                            const SizedBox(height: 22),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: EunoraTokens.blue50,
                                border: Border.all(color: EunoraTokens.blue300),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: EunoraTokens.blue100,
                                    child: Icon(
                                      Icons.event_repeat,
                                      color: EunoraTokens.blue700,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Los imprevistos también son parte del día. Tu plan puede adaptarse sin perder lo importante.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: EunoraTokens.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 15),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AgendaPrimaryButton(
                          label: widget.unexpected
                              ? 'Reorganizar mi día'
                              : editing
                              ? 'Guardar cambios'
                              : 'Guardar actividad',
                          onPressed: _save,
                        ),
                        if (!editing) ...[
                          const SizedBox(height: 6),
                          TextButton(
                            key: const ValueKey('agenda_cancel'),
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: EunoraTokens.purple600,
                            ),
                            child: const Text('Cancelar'),
                          ),
                        ] else ...[
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: () => Navigator.pop(context, 'delete'),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Quitar de la agenda'),
                            style: TextButton.styleFrom(
                              foregroundColor: EunoraTokens.coral600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeOption extends StatelessWidget {
  const _TimeOption({
    super.key,
    required this.label,
    required this.selected,
    required this.backgroundColor,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color backgroundColor;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected ? EunoraTokens.ink : EunoraTokens.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: EunoraTokens.teal700),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 13,
                      color: EunoraTokens.teal700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: EunoraTokens.ink,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  );
}
