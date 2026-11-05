part of '../pages/agenda_replan_page.dart';

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({
    required this.color,
    required this.border,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final Color color;
  final Color border;
  final IconData icon;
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
          child: Icon(icon, color: EunoraTokens.coral600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: EunoraTokens.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: EunoraTokens.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ReplanOption extends StatelessWidget {
  const _ReplanOption({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? EunoraTokens.purple50 : Colors.white,
        border: Border.all(
          color: selected ? EunoraTokens.purple300 : EunoraTokens.border,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: selected
                ? EunoraTokens.purple200
                : EunoraTokens.neutral200,
            child: Icon(
              icon,
              color: selected ? EunoraTokens.purple700 : EunoraTokens.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: EunoraTokens.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: EunoraTokens.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: selected ? EunoraTokens.purple500 : EunoraTokens.neutral400,
          ),
        ],
      ),
    ),
  );
}
