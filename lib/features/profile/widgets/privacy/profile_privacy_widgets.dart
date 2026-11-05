part of '../../profile_pages.dart';

class _ControlRow extends StatelessWidget {
  const _ControlRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: EunoraTokens.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.ink,
                        fontSize: 14,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.muted,
                        fontSize: 12,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                actionLabel,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: danger
                      ? EunoraTokens.coral700
                      : EunoraTokens.brandPurple,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PermissionsCard extends StatelessWidget {
  const _PermissionsCard({
    required this.usagePermission,
    required this.notificationsPermission,
    required this.calendarPermission,
    required this.onUsageChanged,
    required this.onNotificationsChanged,
    required this.onCalendarChanged,
  });

  final bool usagePermission;
  final bool notificationsPermission;
  final bool calendarPermission;

  final ValueChanged<bool> onUsageChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onCalendarChanged;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: EunoraTokens.border),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Permisos del dispositivo',
          style: TextStyle(
            fontFamily: 'Inter',
            color: EunoraTokens.ink,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Eunora solo los usa para las funciones que eliges.',
          style: TextStyle(
            fontFamily: 'Inter',
            color: EunoraTokens.muted,
            fontSize: 13,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 14),
        _PermissionItem(
          title: 'Uso de apps',
          subtitle: 'Tiempo en pantalla y patrones',
          value: usagePermission,
          onChanged: onUsageChanged,
        ),
        const Divider(height: 1, color: EunoraTokens.border),
        _PermissionItem(
          title: 'Notificaciones',
          subtitle: 'Pausas y recordatorios suaves',
          value: notificationsPermission,
          onChanged: onNotificationsChanged,
        ),
        const Divider(height: 1, color: EunoraTokens.border),
        _PermissionItem(
          title: 'Calendario',
          subtitle: 'Solo para ajustar tu día',
          value: calendarPermission,
          onChanged: onCalendarChanged,
        ),
      ],
    ),
  );
}

class _PermissionItem extends StatelessWidget {
  const _PermissionItem({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 72,
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: EunoraTokens.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: EunoraTokens.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: EunoraTokens.brandTeal,
          activeTrackColor: EunoraTokens.teal200,
          inactiveThumbColor: EunoraTokens.neutral500,
          inactiveTrackColor: EunoraTokens.neutral200,
        ),
      ],
    ),
  );
}
