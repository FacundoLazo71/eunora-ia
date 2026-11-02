import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';

class AgendaBackground extends StatelessWidget {
  const AgendaBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: Color(0xFFFBFCFA)),
      Opacity(
        opacity: .20,
        child: Image.asset(
          'assets/images/onboarding/profile_background.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
      child,
    ],
  );
}

class AgendaHeader extends StatelessWidget {
  const AgendaHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 18, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          key: const ValueKey('agenda_back'),
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF26385A)),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF102A31),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: EunoraTokens.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class AgendaPrimaryButton extends StatelessWidget {
  const AgendaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = const Color(0xFF8066C8),
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class AgendaChoiceChip extends StatelessWidget {
  const AgendaChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor = EunoraTokens.blue100,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    showCheckmark: false,
    selectedColor: selectedColor,
    backgroundColor: Colors.white,
    side: const BorderSide(color: EunoraTokens.border),
    shape: const StadiumBorder(),
    labelStyle: const TextStyle(color: EunoraTokens.ink, fontSize: 11),
  );
}
