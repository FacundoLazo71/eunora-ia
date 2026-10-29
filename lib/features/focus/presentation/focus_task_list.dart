import 'package:flutter/material.dart';

import '../domain/focus_session_progress.dart';

/// Lista visual compartida por Enfoque (02.3) y Descanso (02.4).
/// Las pendientes se priorizan y las completadas permanecen visibles con check.
class FocusTaskList extends StatelessWidget {
  const FocusTaskList({super.key, required this.progress});

  final FocusSessionProgress progress;

  @override
  Widget build(BuildContext context) {
    final steps = progress.orderedSteps;
    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      itemCount: steps.length,
      itemBuilder: (_, index) {
        final step = steps[index];
        final done = progress.isStepCompleted(step.id);
        return SizedBox(
          height: 19,
          child: Semantics(
            label: '${done ? 'Completada' : 'Pendiente'}: ${step.title}',
            child: Row(children: [
              Icon(
                done ? Icons.check_circle_outline : Icons.radio_button_unchecked,
                size: 12,
                color: done ? const Color(0xFF176B66) : const Color(0xFF667980),
              ),
              const SizedBox(width: 6),
              Expanded(child: Tooltip(message: step.title, child: Text(
                '${index + 1}. ${step.title}',
                key: ValueKey('focus_task_${step.id}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: done ? const Color(0xFF667980) : const Color(0xFF102A31),
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ))),
            ]),
          ),
        );
      },
    );
  }
}
