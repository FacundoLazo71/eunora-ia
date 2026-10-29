import 'package:flutter/material.dart';

import '../domain/focus_session_progress.dart';

/// Lista compartida por Enfoque (02.3) y Descanso (02.4).
/// Las tareas pendientes se muestran primero y las completadas conservan
/// el tachado. Cada fila crece según el texto y la escala de fuente de Android;
/// la lista se desplaza dentro del espacio asignado por la pantalla.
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
        return Semantics(
          container: true,
          excludeSemantics: true,
          label: '${done ? 'Completada' : 'Pendiente'}: ${step.title}',
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    done
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    size: 14,
                    color: done
                        ? const Color(0xFF176B66)
                        : const Color(0xFF667980),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${index + 1}. ${step.title}',
                      key: ValueKey('focus_task_${step.id}'),
                      softWrap: true,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        color: done
                            ? const Color(0xFF667980)
                            : const Color(0xFF102A31),
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
