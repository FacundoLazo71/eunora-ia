part of '../pages/agenda_replan_page.dart';

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({
    required this.color,
    required this.border,
    required this.iconPath,
    required this.title,
    required this.subtitle,
  });

  final Color color;
  final Color border;
  final String iconPath;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: Colors.white,
          radius: 22,
          child: Image.asset(
            iconPath,
            width: 25,
            height: 25,
            fit: BoxFit.contain,
            color: EunoraTokens.coral600,
            errorBuilder: (_, _, _) => const Icon(
              Icons.event_note_outlined,
              color: EunoraTokens.coral600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: EunoraTypography.cardTitleStyle.copyWith(
                  color: EunoraTokens.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: EunoraTypography.captionStyle.copyWith(
                  color: EunoraTokens.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ReplanSection extends StatelessWidget {
  const _ReplanSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(16), border: Border.all(color: EunoraTokens.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: EunoraTypography.sectionTitleStyle.copyWith(color: EunoraTokens.ink)),
      const SizedBox(height: 8), ...children,
    ]),
  );
}

class _ContextLine extends StatelessWidget {
  const _ContextLine({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 20, color: EunoraTokens.purple600), const SizedBox(width: 10),
      Expanded(child: Text(text, style: EunoraTypography.bodyStyle.copyWith(color: EunoraTokens.ink))),
    ]));
}
