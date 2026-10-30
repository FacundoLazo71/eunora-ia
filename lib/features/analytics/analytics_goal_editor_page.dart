import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'domain/goals_data.dart';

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

  Widget _header() => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              height: 36,
              child: InkWell(
                key: const ValueKey('goal_editor_back'),
                onTap: () => Navigator.of(context).maybePop(),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SvgPicture.asset(
                    '${_assets}volver.svg',
                    width: 22,
                    height: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 17),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.goal == null ? 'Nuevo objetivo' : 'Editar objetivo',
                    style: _t(16, weight: FontWeight.w600),
                  ),
                  Text(
                    'Agrega algo que quieras cuidar hoy',
                    style: _t(11, color: _muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _body() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label('¿Qué quieres hacer?'),
      const SizedBox(height: 7),
      _field(
        _title,
        'Trabajo proyecto',
        key: const ValueKey('goal_title_field'),
      ),
      const SizedBox(height: 12),
      _label('¿Qué tipo de actividad es?'),
      const SizedBox(height: 7),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final c in GoalCategory.values)
            _chip(
              key: ValueKey('goal_category_${c.name}'),
              text: switch (c) {
                GoalCategory.wellbeing => 'Bienestar',
                GoalCategory.study => 'Estudio',
                GoalCategory.personal => 'Personal',
                GoalCategory.work => 'Trabajo',
                GoalCategory.other => 'Otro',
              },
              color: switch (c) {
                GoalCategory.wellbeing => const Color(0xFFEEE9FF),
                GoalCategory.study => const Color(0xFFE7F0FC),
                GoalCategory.personal => const Color(0xFFFCEAF5),
                GoalCategory.work => const Color(0xFFDDF4EC),
                GoalCategory.other => const Color(0xFFF1F4F6),
              },
              selected: _category == c,
              onTap: () => setState(() => _category = c),
            ),
        ],
      ),
      const SizedBox(height: 16),
      _label('Duración'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final d in GoalDuration.values)
            SizedBox(
              width: 60,
              height: 48,
              child: Material(
                color: _duration == d ? const Color(0xFFE7F0FC) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                  side: BorderSide(
                    color: _duration == d ? const Color(0xFFA9C8F2) : _border,
                  ),
                ),
                child: InkWell(
                  key: ValueKey('goal_duration_${d.name}'),
                  onTap: d == GoalDuration.date
                      ? _pickDate
                      : () => setState(() => _duration = d),
                  borderRadius: BorderRadius.circular(13),
                  child: Center(
                    child: Text(
                      switch (d) {
                        GoalDuration.thisWeek => 'Esta\nsemana',
                        GoalDuration.thisMonth => 'Este\nmes',
                        GoalDuration.date => 'Elegir\nfecha',
                        GoalDuration.noDate => 'Sin\nfecha',
                        GoalDuration.continuous => 'Continuo',
                      },
                      textAlign: TextAlign.center,
                      style: _t(
                        11,
                        weight: _duration == d
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      if (_duration == GoalDuration.date && _date != null)
        Text(
          'Fecha: ${_date!.day}/${_date!.month}/${_date!.year}',
          style: _t(10, color: _muted),
        ),
      const SizedBox(height: 7),
      Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: const Color(0xFFEEE9FF),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, size: 20, color: _purple),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Los objetivos continuos no necesitan una fecha final.',
                style: _t(10),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 17),
      _label('Pasos para lograrlo'),
      Text(
        'Convierte tu objetivo en acciones pequeñas',
        style: _t(9, color: _muted),
      ),
      const SizedBox(height: 8),
      for (var i = 0; i < _steps.length; i++) ...[
        _stepRow(_steps[i], i),
        const SizedBox(height: 7),
      ],
      _wideButton(
        'Agregar tarea o hábito',
        key: const ValueKey('goal_add_step'),
        onTap: _addStep,
        bg: const Color(0xFFF0FBF8),
        border: const Color(0xFF9ADAC8),
      ),
      const SizedBox(height: 17),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 7,
        children: [
          _label('Apoyo emocional'),
          Text('· Opcional', style: _t(9, color: _muted)),
        ],
      ),
      Text(
        'Elige una intención o un mensaje que te acompañe.',
        style: _t(9, color: _muted),
      ),
      const SizedBox(height: 7),
      _field(
        _message,
        'Avanzar con calma, no con perfección',
        key: const ValueKey('goal_message_field'),
      ),
      const SizedBox(height: 7),
      _wideButton(
        'Agregar o vincular mensaje',
        key: const ValueKey('goal_link_message'),
        onTap: () => _toast('Puedes escribir el mensaje en el campo superior.'),
        bg: const Color(0xFFFFF7FC),
        border: const Color(0xFFF1B7D8),
      ),
      const SizedBox(height: 18),
      FilledButton(
        key: const ValueKey('goal_save'),
        onPressed: _busy ? null : _save,
        style: FilledButton.styleFrom(
          backgroundColor: _purple,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Text(
          _busy ? 'Guardando...' : 'Guardar actividad',
          style: _t(15, weight: FontWeight.w600, color: Colors.white),
        ),
      ),
      if (widget.goal != null) ...[
        const SizedBox(height: 6),
        TextButton(
          key: const ValueKey('goal_delete'),
          onPressed: _busy ? null : _delete,
          child: const Text(
            'Eliminar objetivo',
            style: TextStyle(color: Color(0xFFB6538F)),
          ),
        ),
      ],
    ],
  );

  Widget _label(String text) =>
      Text(text, style: _t(13, weight: FontWeight.w600));
  Widget _field(TextEditingController controller, String hint, {Key? key}) =>
      TextField(
        key: key,
        controller: controller,
        maxLines: 1,
        style: _t(13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: _t(12, color: _muted),
          suffixIcon: const Icon(Icons.edit_outlined, color: _purple, size: 20),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _purple),
          ),
        ),
      );
  Widget _chip({
    required Key key,
    required String text,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) => Material(
    color: color,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, size: 12),
              const SizedBox(width: 4),
            ],
            Text(
              text,
              style: _t(
                11,
                weight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _stepRow(_EditableStep step, int index) => Container(
    key: ValueKey('goal_step_${step.id}'),
    constraints: const BoxConstraints(minHeight: 41),
    padding: const EdgeInsets.only(left: 7, right: 2),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border),
    ),
    child: Row(
      children: [
        Checkbox(
          key: ValueKey('goal_step_check_${step.id}'),
          value: step.done,
          onChanged: (v) => setState(() => step.done = v ?? false),
          activeColor: const Color(0xFF176B66),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        Expanded(
          child: TextField(
            key: ValueKey('goal_step_input_${step.id}'),
            controller: step.text,
            style: _t(12),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Escribe una tarea pequeña',
            ),
          ),
        ),
        IconButton(
          key: ValueKey('goal_step_remove_${step.id}'),
          tooltip: 'Eliminar paso',
          icon: const Icon(Icons.close, size: 17, color: _muted),
          onPressed: () => setState(() {
            final removed = _steps.removeAt(index);
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => removed.dispose(),
            );
          }),
        ),
      ],
    ),
  );
  Widget _wideButton(
    String text, {
    required Key key,
    required VoidCallback onTap,
    required Color bg,
    required Color border,
  }) => Material(
    color: bg,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: border),
    ),
    child: InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 41,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 19, color: Color(0xFF176B66)),
              const SizedBox(width: 7),
              Flexible(child: Text(text, style: _t(12))),
            ],
          ),
        ),
      ),
    ),
  );
}
