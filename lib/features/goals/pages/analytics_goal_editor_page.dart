import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../domain/goals_data.dart';

part '../widgets/analytics_goal_editor_page_widgets.dart';

class EunoraGoalEditorPage extends StatefulWidget {
  const EunoraGoalEditorPage({
    super.key,
    required this.repository,
    required this.onTabSelected,
    this.goal,
  });
  final GoalsRepository repository;
  final ValueChanged<int> onTabSelected;
  final EunoraGoal? goal;
  @override
  State<EunoraGoalEditorPage> createState() => _EditorState();
}

class _EditableStep {
  _EditableStep(this.id, String title, this.done)
    : text = TextEditingController(text: title);
  final String id;
  final TextEditingController text;
  bool done;
  void dispose() => text.dispose();
}

class _EditorState extends State<EunoraGoalEditorPage> {
  static const _assets = 'assets/images/analitica/';
  static const _ink = Color(0xFF26385A);
  static const _muted = Color(0xFF667980);
  static const _purple = Color(0xFF8A78C7);
  static const _border = Color(0xFFE4E9F0);
  late final TextEditingController _title;
  late final TextEditingController _message;
  late GoalCategory _category;
  late GoalDuration _duration;
  DateTime? _date;
  final List<_EditableStep> _steps = [];
  int _next = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _title = TextEditingController(text: goal?.title ?? '');
    _message = TextEditingController(text: goal?.supportMessage ?? '');
    _category = goal?.category ?? GoalCategory.study;
    _duration = goal?.duration ?? GoalDuration.thisMonth;
    _date = goal?.deadline;
    if (goal != null) {
      _steps.addAll(
        goal.steps.map(
          (step) => _EditableStep(step.id, step.title, step.completed),
        ),
      );
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  TextStyle _t(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = _ink,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    color: color,
    fontWeight: weight,
  );
  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  void _addStep() => setState(() {
    _next++;
    _steps.add(
      _EditableStep(
        '${widget.goal?.id ?? 'nuevo'}-${DateTime.now().microsecondsSinceEpoch}-$_next',
        '',
        false,
      ),
    );
  });

  void _selectCategory(GoalCategory category) =>
      setState(() => _category = category);

  void _selectDuration(GoalDuration duration) =>
      setState(() => _duration = duration);

  void _setStepDone(_EditableStep step, bool value) =>
      setState(() => step.done = value);

  void _removeStep(int index) => setState(() {
    final removed = _steps.removeAt(index);
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  });
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (date != null && mounted) {
      setState(() {
        _date = date;
        _duration = GoalDuration.date;
      });
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    if (_title.text.trim().isEmpty) {
      _toast('Escribe el nombre del objetivo.');
      return;
    }
    final steps = [
      for (final step in _steps)
        if (step.text.text.trim().isNotEmpty)
          GoalStep(
            id: step.id,
            title: step.text.text.trim(),
            completed: step.done,
          ),
    ];
    if (steps.isEmpty) {
      _toast('Agrega al menos una tarea o hábito.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.repository.saveGoal(
        EunoraGoal(
          id:
              widget.goal?.id ??
              'goal-${DateTime.now().microsecondsSinceEpoch}',
          title: _title.text.trim(),
          category: _category,
          duration: _duration,
          deadline: _duration == GoalDuration.date ? _date : null,
          steps: steps,
          supportMessage: _message.text.trim().isEmpty
              ? null
              : _message.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _toast('No se pudo guardar el objetivo.');
      }
    }
  }

  Future<void> _delete() async {
    final goal = widget.goal;
    if (goal == null || _busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar objetivo?'),
        content: Text('Se eliminará «${goal.title}» y sus tareas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    await widget.repository.deleteGoal(goal.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFBFCFA),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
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
                Column(
                  children: [
                    _header(),
                    Expanded(
                      child: SingleChildScrollView(
                        key: const ValueKey('goal_editor_scroll'),
                        physics: const ClampingScrollPhysics(),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final horizontalPadding =
                                    constraints.maxWidth < 360 ? 10.0 : 18.0;
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontalPadding,
                                    4,
                                    horizontalPadding,
                                    20,
                                  ),
                                  child: _body(),
                                );
                              },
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

}
