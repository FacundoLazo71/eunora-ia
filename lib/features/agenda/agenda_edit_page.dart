import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import '../analytics/domain/goals_data.dart';
import 'agenda_models.dart';
import 'agenda_widgets.dart';

/// Pantalla de edición independiente de 05.3 (crear actividad).
/// Retorna un AgendaItem actualizado, 'delete' o null si se cancela.
class EunoraAgendaEditPage extends StatefulWidget {
  const EunoraAgendaEditPage({
    super.key,
    required this.initial,
    this.goalsRepository,
  });

  final AgendaItem initial;
  final GoalsRepository? goalsRepository;

  @override
  State<EunoraAgendaEditPage> createState() => _EunoraAgendaEditPageState();
}

class _EunoraAgendaEditPageState extends State<EunoraAgendaEditPage> {
  late final TextEditingController _title;
  late AgendaActivityKind _kind;
  late TimeOfDay? _time;
  String? _goalId;
  List<EunoraGoal> _goals = const [];

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initial.title);
    _kind = widget.initial.kind;
    _time = widget.initial.time;
    _goalId = widget.initial.goalId;
    widget.goalsRepository?.addListener(_loadGoals);
    _loadGoals();
  }

  @override
  void dispose() {
    widget.goalsRepository?.removeListener(_loadGoals);
    _title.dispose();
    super.dispose();
  }

  Future<void> _loadGoals() async {
    final repo = widget.goalsRepository;
    if (repo == null) return;
    try {
      final goals = await repo.loadGoals();
      if (!mounted) return;
      setState(() => _goals = goals);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudieron cargar los objetivos.')),
        );
      }
    }
  }

  Future<void> _selectGoal() async {
    await _loadGoals();
    if (!mounted) return;
    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vincular a un objetivo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * .5,
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      title: const Text('Sin objetivo'),
                      leading: const Icon(Icons.link_off),
                      onTap: () => Navigator.pop(ctx, '__none__'),
                    ),
                    for (final goal in _goals)
                      ListTile(
                        key: ValueKey('agenda_edit_goal_${goal.id}'),
                        leading: const Icon(
                          Icons.track_changes_outlined,
                          color: EunoraTokens.amber600,
                        ),
                        title: Text(goal.title),
                        trailing: _goalId == goal.id
                            ? const Icon(
                                Icons.check,
                                color: EunoraTokens.purple600,
                              )
                            : null,
                        onTap: () => Navigator.pop(ctx, goal.id),
                      ),
                    if (_goals.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Aún no tienes objetivos. Puedes crearlos desde Analítica.',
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
    if (!mounted || result == null) return;
    setState(() => _goalId = result == '__none__' ? null : result);
  }

  Future<void> _changeTime() async {
    final next = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Cambiar horario',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (next != null && mounted) setState(() => _time = next);
  }

  Future<void> _editTitle() async {
    final edited = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        String newTitle = _title.text;

        return AlertDialog(
          title: const Text('Nombre de la actividad'),
          content: TextFormField(
            initialValue: _title.text,
            autofocus: true,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Actividad',
              hintText: 'Escribe el nombre de la actividad',
            ),
            onChanged: (value) {
              newTitle = value;
            },
            onFieldSubmitted: (value) {
              Navigator.of(dialogContext).pop(value.trim());
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(newTitle.trim());
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (!mounted || edited == null || edited.trim().isEmpty) {
      return;
    }

    setState(() {
      _title.text = edited.trim();
    });
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    Navigator.pop(
      context,
      AgendaItem(
        id: widget.initial.id,
        title: title,
        subtitle: widget.initial.subtitle,
        kind: _kind,
        time: _time,
        completed: widget.initial.completed,
        durationMinutes: widget.initial.durationMinutes,
        goalId: _goalId,
        scheduledDate: widget.initial.scheduledDate,
      ),
    );
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitar de la agenda'),
        content: const Text('¿Quieres quitar esta actividad de tu agenda?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Quitar',
              style: TextStyle(color: EunoraTokens.coral600),
            ),
          ),
        ],
      ),
    );
    if (yes == true && mounted) Navigator.pop(context, 'delete');
  }

  @override
  Widget build(BuildContext context) {
    final matches = _goals.where((goal) => goal.id == _goalId);
    final goalName = matches.isNotEmpty ? matches.first.title : null;
    return Scaffold(
      body: SafeArea(
        child: AgendaBackground(
          flipHorizontally: true,
          child: Column(
            children: [
              const AgendaHeader(
                title: 'Editar actividad',
                subtitle: 'Modifica o elimina una actividad',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _title.text,
                                  key: const ValueKey('agenda_edit_title'),
                                  maxLines: 2,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: EunoraTokens.ink,
                                  ),
                                ),
                              ),
                              IconButton(
                                key: const ValueKey('agenda_edit_rename'),
                                tooltip: 'Editar nombre',
                                onPressed: _editTitle,
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: EunoraTokens.muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 31),
                          _InfoCard(
                            key: const ValueKey('agenda_edit_schedule'),
                            background: EunoraTokens.blue100,
                            icon: Icons.access_time,
                            iconColor: EunoraTokens.blue700,
                            title: _time == null
                                ? 'Sin horario'
                                : 'Hoy · ${_time!.format(context)}',
                            onTap: _changeTime,
                          ),
                          const SizedBox(height: 14),
                          _InfoCard(
                            key: const ValueKey('agenda_edit_objective'),
                            background: EunoraTokens.amber100,
                            icon: Icons.track_changes_outlined,
                            iconColor: EunoraTokens.amber700,
                            title: goalName ?? 'Sin objetivo vinculado',
                            onTap: _selectGoal,
                          ),
                          const SizedBox(height: 32),
                          const _EditLabel('Categoría'),
                          const SizedBox(height: 7),
                          Container(
                            height: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: EunoraTokens.border),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const [
                                      EunoraTokens.purple100,
                                      EunoraTokens.blue100,
                                      EunoraTokens.pink100,
                                      EunoraTokens.teal100,
                                    ][_kind.index],
                                    borderRadius: BorderRadius.circular(32),
                                  ),
                                  child: Text(
                                    const [
                                      'Bienestar',
                                      'Estudio',
                                      'Personal',
                                      'Trabajo',
                                    ][_kind.index],
                                    style: const TextStyle(
                                      color: EunoraTokens.ink,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  key: const ValueKey('agenda_edit_category'),
                                  onPressed: () async {
                                    final kind =
                                        await showModalBottomSheet<
                                          AgendaActivityKind
                                        >(
                                          context: context,
                                          showDragHandle: true,
                                          builder: (ctx) => SafeArea(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  'Elegir categoría',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                for (final value
                                                    in AgendaActivityKind
                                                        .values)
                                                  ListTile(
                                                    title: Text(
                                                      const [
                                                        'Bienestar',
                                                        'Estudio',
                                                        'Personal',
                                                        'Trabajo',
                                                      ][value.index],
                                                    ),
                                                    trailing: _kind == value
                                                        ? const Icon(
                                                            Icons.check,
                                                          )
                                                        : null,
                                                    onTap: () => Navigator.pop(
                                                      ctx,
                                                      value,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                    if (kind != null && mounted) {
                                      setState(() => _kind = kind);
                                    }
                                  },
                                  child: const Text(
                                    'Editar',
                                    style: TextStyle(
                                      color: EunoraTokens.purple600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 48),
                          AgendaPrimaryButton(
                            label: 'Guardar cambios',
                            onPressed: _save,
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            key: const ValueKey('agenda_edit_delete'),
                            onPressed: _delete,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Quitar de la agenda'),
                            style: TextButton.styleFrom(
                              foregroundColor: EunoraTokens.coral600,
                            ),
                          ),
                          const SizedBox(height: 65),
                          const Text(
                            'Editar no cambia tu objetivo, solo tu plan para hoy.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: EunoraTokens.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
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

class _EditLabel extends StatelessWidget {
  const _EditLabel(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(
    value,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: EunoraTokens.ink,
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    super.key,
    required this.background,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });
  final Color background;
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: iconColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            Text('Cambiar', style: TextStyle(color: iconColor, fontSize: 12)),
          ],
        ),
      ),
    ),
  );
}
