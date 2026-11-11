import 'package:flutter/material.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../../home/domain/home_repository.dart';
import '../../goals/domain/goals_data.dart';
import '../domain/messages_interventions.dart';

/// Figma 03.13 · Estadísticas · Crear mensaje.
class EunoraAnalyticsMessageEditorPage extends StatefulWidget {
  const EunoraAnalyticsMessageEditorPage({
    super.key,
    required this.repository,
    required this.homeRepository,
    required this.goalsRepository,
    required this.onTabSelected,
    this.message,
  });
  final MessagesInterventionsRepository repository;
  final HomeRepository homeRepository;
  final GoalsRepository goalsRepository;
  final ValueChanged<int> onTabSelected;
  final EunoraMessage? message;
  @override
  State<EunoraAnalyticsMessageEditorPage> createState() =>
      _EunoraAnalyticsMessageEditorPageState();
}

class _EunoraAnalyticsMessageEditorPageState
    extends State<EunoraAnalyticsMessageEditorPage> {
  static const ink = Color(0xFF26385A),
      muted = Color(0xFF5F708F),
      teal = Color(0xFF176B66),
      purple = Color(0xFF8A78C7);
  late final TextEditingController controller;
  final Set<EunoraMessageTrigger> triggers = {};
  List<EunoraGoal> goals = [];
  String? goalId, goalTitle, intentionId, intentionTitle;
  bool loading = true, saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final m = widget.message;
    controller = TextEditingController(text: m?.text ?? '');
    if (m != null) {
      triggers.addAll(m.triggers);
      goalId = m.goalId;
      goalTitle = m.goalTitle;
      intentionId = m.intentionId;
      intentionTitle = m.intentionTitle;
    } else {
      triggers.add(EunoraMessageTrigger.home);
    }
    _load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final home = await widget.homeRepository.loadToday();
      final loaded = await widget.goalsRepository.loadGoals();
      if (!mounted) return;
      setState(() {
        goals = loaded;
        intentionId ??= home.currentIntention?.id;
        intentionTitle ??= home.currentIntention?.title;
        final matching = goals.where((g) => g.id == goalId);
        goalTitle ??= matching.isEmpty ? null : matching.first.title;
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _selectGoal() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Objetivo relacionado')),
            ListTile(
              title: const Text('Sin objetivo'),
              onTap: () => Navigator.pop(c, ''),
            ),
            for (final g in goals)
              ListTile(
                title: Text(g.title),
                onTap: () => Navigator.pop(c, g.id),
              ),
          ],
        ),
      ),
    );
    // null significa que el usuario cerró el selector sin elegir.
    // La cadena vacía es la acción explícita «Sin objetivo».
    if (!mounted || picked == null) return;
    setState(() {
      if (picked.isEmpty) {
        goalId = null;
        goalTitle = null;
      } else {
        final selected = goals.where((goal) => goal.id == picked);
        if (selected.isNotEmpty) {
          goalId = selected.first.id;
          goalTitle = selected.first.title;
        }
      }
    });
  }

  void _trigger(EunoraMessageTrigger t, bool v) => setState(() {
    if (v) {
      triggers.add(t);
    } else {
      triggers.remove(t);
    }
  });
  Future<void> _save() async {
    if (controller.text.trim().isEmpty || triggers.isEmpty) {
      setState(() => error = 'Escribe un mensaje y elige al menos un momento.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final old = widget.message;
      await widget.repository.saveMessage(
        EunoraMessage(
          id: old?.id ?? 'message-${DateTime.now().microsecondsSinceEpoch}',
          text: controller.text.trim(),
          triggers: Set.unmodifiable(triggers),
          active: old?.active ?? true,
          intentionId: intentionId,
          intentionTitle: intentionTitle,
          goalId: goalId,
          goalTitle: goalTitle,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = 'No pudimos guardar el mensaje.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFCFA),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xFFFBFCFA)),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: .2,
                        child: Image.asset(
                          'assets/images/analitica/resumen_fondo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      _header(),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _messageField(),
                                  const SizedBox(height: 16),
                                  _label('Intención relacionada'),
                                  const SizedBox(height: 8),
                                  _selection(
                                    intentionTitle ??
                                        (loading
                                            ? 'Cargando intención…'
                                            : 'Sin intención activa'),
                                    Icons.explore_outlined,
                                    teal,
                                    null,
                                  ),
                                  const SizedBox(height: 16),
                                  _label(
                                    'Objetivo relacionado',
                                    optional: true,
                                  ),
                                  const SizedBox(height: 8),
                                  _selection(
                                    goalTitle ??
                                        (loading
                                            ? 'Cargando objetivos…'
                                            : 'Seleccionar objetivo'),
                                    Icons.track_changes_outlined,
                                    const Color(0xFF9B8548),
                                    _selectGoal,
                                    amber: true,
                                  ),
                                  const SizedBox(height: 18),
                                  _label('¿Cuándo puede aparecer?'),
                                  const SizedBox(height: 8),
                                  _triggerRow(
                                    EunoraMessageTrigger.home,
                                    'En Inicio y al preparar enfoque',
                                    Icons.home_outlined,
                                  ),
                                  const SizedBox(height: 8),
                                  _triggerRow(
                                    EunoraMessageTrigger.intentionDrift,
                                    'Al desviarme de mi intención',
                                    Icons.explore_outlined,
                                  ),
                                  const SizedBox(height: 8),
                                  _triggerRow(
                                    EunoraMessageTrigger.intervention,
                                    'Durante una intervención',
                                    Icons.chat_bubble_outline,
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7F5FF),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Puedes activar más de un momento. '
                                      'El mensaje solo aparecerá cuando '
                                      'corresponda.',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                  if (error != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Text(
                                        error!,
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 18),
                                  SizedBox(
                                    height: 48,
                                    child: FilledButton(
                                      key: const ValueKey('message_save'),
                                      onPressed: saving ? null : _save,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: purple,
                                        shape: const StadiumBorder(),
                                      ),
                                      child: saving
                                          ? const CircularProgressIndicator(
                                              color: Colors.white,
                                            )
                                          : Text(
                                              widget.message == null
                                                  ? 'Guardar mensaje'
                                                  : 'Guardar cambios',
                                            ),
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
                ],
              ),
            ),
            SizedBox(
              height: 56,
              child: EunoraBottomNav(
                selectedIndex: 2,
                onDestinationSelected: (index) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  widget.onTabSelected(index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
    child: Row(
      children: [
        InkWell(
          key: const ValueKey('message_editor_back'),
          onTap: () => Navigator.maybePop(context),
          child: const SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.arrow_back, color: ink),
          ),
        ),
        const SizedBox(width: 17),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.message == null ? 'Crear mensaje' : 'Editar mensaje',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Una frase que quieras recordar',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget _messageField() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7FC),
      border: Border.all(color: const Color(0xFFF8D5EA)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: TextField(
      key: const ValueKey('message_text'),
      controller: controller,
      minLines: 2,
      maxLines: 3,
      maxLength: 120,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        hintText: 'Escribe una frase que quieras recordar…',
        border: InputBorder.none,
        counterText: '',
      ),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
    ),
  );
  Widget _label(String t, {bool optional = false}) => Row(
    children: [
      Expanded(
        child: Text(
          t,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ),
      if (optional)
        Text('Opcional', style: TextStyle(fontSize: 10, color: muted)),
    ],
  );
  Widget _selection(
    String title,
    IconData icon,
    Color tone,
    VoidCallback? tap, {
    bool amber = false,
  }) => Material(
    color: amber ? const Color(0xFFFFF9F0) : const Color(0xFFF0FBF8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: amber ? const Color(0xFFEBC879) : const Color(0xFF9ADAC8),
      ),
    ),
    child: InkWell(
      onTap: tap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            Icon(icon, size: 28, color: tone),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tone,
                ),
              ),
            ),
            if (tap != null) const Icon(Icons.keyboard_arrow_down),
          ],
        ),
      ),
    ),
  );
  Widget _triggerRow(EunoraMessageTrigger t, String label, IconData icon) {
    final on = triggers.contains(t);
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: on ? const Color(0xFF9ADAC8) : const Color(0xFFE4E9F0),
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 25, color: teal),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: ink),
            ),
          ),
          Switch(
            key: ValueKey('message_trigger_${t.name}'),
            value: on,
            activeTrackColor: teal,
            onChanged: (v) => _trigger(t, v),
          ),
        ],
      ),
    );
  }
}
