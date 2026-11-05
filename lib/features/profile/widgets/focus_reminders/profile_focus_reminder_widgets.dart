part of '../../profile_pages.dart';

class _FocusReminderRow extends StatelessWidget {
  const _FocusReminderRow({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.switchValue,
    this.onSwitchChanged,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: switchValue == null ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: double.infinity,
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: EunoraTokens.border),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              _FocusIconCircle(
                icon: icon,
                backgroundColor: iconBackground,
                iconColor: iconColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.blue700,
                        fontSize: 14,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.muted,
                        fontSize: 11,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (switchValue != null)
                Switch(
                  value: switchValue!,
                  onChanged: onSwitchChanged,
                  activeThumbColor: Colors.white,
                  activeTrackColor: EunoraTokens.brandTeal,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: EunoraTokens.neutral200,
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: EunoraTokens.blue500,
                  size: 27,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _FocusIconCircle extends StatelessWidget {
  const _FocusIconCircle({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
    child: Icon(icon, color: iconColor, size: 26),
  );
}

class _FrequencyButton extends StatelessWidget {
  const _FrequencyButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 36,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? Colors.white : EunoraTokens.brandPurple,
        backgroundColor: selected ? EunoraTokens.brandPurple : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        side: const BorderSide(color: EunoraTokens.purple300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
