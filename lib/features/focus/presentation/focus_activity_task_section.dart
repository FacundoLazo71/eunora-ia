import 'package:flutter/material.dart';

/// Intrinsic text layout for the objective + current task area in 02.3/02.4.
/// Labels and the expansion control never have independent x/y coordinates.
/// Long titles wrap within the available height; the full text is available
/// via an accessible tooltip rather than overlapping another control.
class FocusActivityTaskSection extends StatelessWidget {
  const FocusActivityTaskSection({
    super.key,
    required this.activityTitle,
    required this.currentTaskRow,
  });

  final String activityTitle;
  final Widget currentTaskRow;

  static const _ink = Color(0xFF102A31);
  static const _green = Color(0xFF176B66);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Objetivo de esta sesión',
              style: TextStyle(fontFamily: 'Inter', fontSize: 10,
                  fontWeight: FontWeight.w500, color: _green)),
          const SizedBox(height: 2),
          Flexible(
            child: Align(
              alignment: Alignment.topLeft,
              child: Tooltip(
                message: activityTitle,
                child: Text(activityTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 14,
                        fontWeight: FontWeight.w600, height: 1.13,
                        color: _ink)),
              ),
            ),
          ),
          const SizedBox(height: 2),
          const Text('Tarea en progreso',
              style: TextStyle(fontFamily: 'Inter', fontSize: 10,
                  fontWeight: FontWeight.w500, color: _green)),
          SizedBox(height: 36, child: currentTaskRow),
        ],
      );
}
