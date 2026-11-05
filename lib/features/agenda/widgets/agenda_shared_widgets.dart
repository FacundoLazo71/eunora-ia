import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';

class AgendaBackground extends StatelessWidget {
  const AgendaBackground({
    super.key,
    required this.child,
    this.flipHorizontally = false,
  });

  final Widget child;
  final bool flipHorizontally;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: Color(0xFFFBFCFA)),
      Opacity(
        opacity: .20,
        child: Transform.flip(
          flipX: flipHorizontally,
          child: Image.asset(
            'assets/images/onboarding/profile_background.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
      ),
      child,
    ],
  );
}

class AgendaHeader extends StatelessWidget {
  const AgendaHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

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
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 12, right: 4),
            child: trailing!,
          ),
        ],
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
    this.alwaysColored = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;

  /// Las categorías mantienen su color incluso sin seleccionar.
  final bool alwaysColored;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(50),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected || alwaysColored ? selectedColor : Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(
              color: selected ? EunoraTokens.ink : EunoraTokens.border,
              width: selected ? 2 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: EunoraTokens.ink,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
