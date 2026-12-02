part of '../../profile.dart';

class _ControlRow extends StatelessWidget {
  const _ControlRow({
    required this.iconPath,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    this.danger = false,
  });

  final String iconPath;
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
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  iconPath,
                  width: 22,
                  height: 22,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      Icon(Icons.shield_outlined, size: 22, color: iconColor),
                ),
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
                      style: EunoraTypography.bodyStyle.copyWith(
                        color: EunoraTokens.ink,

                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EunoraTypography.captionStyle.copyWith(
                        color: EunoraTokens.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                actionLabel,
                style: EunoraTypography.captionStyle.copyWith(
                  color: danger
                      ? EunoraTokens.coral700
                      : EunoraTokens.brandPurple,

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
        Text(
          'Permisos del dispositivo',
          style: EunoraTypography.pageTitleStyle.copyWith(
            color: EunoraTokens.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Eunora solo los usa para las funciones que eliges.',
          style: EunoraTypography.secondaryStyle.copyWith(
            color: EunoraTokens.muted,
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
                style: EunoraTypography.sectionTitleStyle.copyWith(
                  color: EunoraTokens.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EunoraTypography.secondaryStyle.copyWith(
                  color: EunoraTokens.muted,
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


/// Read-only summary of the same account-scoped consent used by HealthPage.
/// Keep permission changes in one place, rather than maintaining a second copy.
class _HealthPrivacyCard extends StatelessWidget {
  const _HealthPrivacyCard({required this.onManage});

  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: AiMockup.changes,
    builder: (context, _, child) {
      final permissions = AiMockup.permissions;
      return _TappableCard(
        child: Column(
          key: const ValueKey('privacy_health_card'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const _AssetIcon(
                path: _healthWatchIcon,
                background: EunoraTokens.teal100,
              ),
              const SizedBox(width: 10),
              Expanded(child: _CardText(
                title: 'Datos de salud',
                subtitle: AiMockup.connected
                    ? 'Health Connect · Conectado'
                    : 'Health Connect · Sin conexión',
              )),
            ]),
            const SizedBox(height: 8),
            for (final type in AiMockup.healthTypes) ...[
              const Divider(height: 1, color: EunoraTokens.border),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(children: [
                  _CompactAssetIcon(path: _healthIcon(type)),
                  const SizedBox(width: 9),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(type, style: EunoraTypography.cardTitleStyle.copyWith(
                        color: EunoraTokens.ink,
                      )),
                      const SizedBox(height: 3),
                      Text(switch (type) {
                        'Sueño' => 'Adaptar enfoque, agenda y descansos.',
                        'Actividad física' => 'Mostrar tus pasos diarios.',
                        _ => 'Mostrar tu pulso en reposo.',
                      }, style: EunoraTypography.captionStyle.copyWith(
                        color: EunoraTokens.textSecondary,
                      )),
                      const SizedBox(height: 3),
                      Text(
                        permissions.contains(type) ? 'Autorizado' : 'No autorizado',
                        key: ValueKey('privacy_health_status_$type'),
                        style: EunoraTypography.captionStyle.copyWith(
                          color: permissions.contains(type)
                              ? EunoraTokens.brandTeal : EunoraTokens.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )),
                  Icon(
                    permissions.contains(type) ? Icons.check_circle_outline : Icons.lock_outline,
                    color: permissions.contains(type)
                        ? EunoraTokens.brandTeal : EunoraTokens.muted,
                    size: 19,
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 6),
            OutlinedButton(
              key: const ValueKey('privacy_manage_health'),
              style: OutlinedButton.styleFrom(
                foregroundColor: EunoraTokens.brandTeal,
                side: const BorderSide(color: EunoraTokens.teal300),
                minimumSize: const Size.fromHeight(44),
                shape: const StadiumBorder(),
                textStyle: EunoraTypography.cardTitleStyle,
              ),
              onPressed: onManage,
              child: const Text('Gestionar permisos de salud'),
            ),
            const SizedBox(height: 4),
            Text('Puedes retirar el acceso en cualquier momento.',
              style: EunoraTypography.captionStyle.copyWith(
                color: EunoraTokens.muted,
              ),
            ),
          ],
        ),
      );
    },
  );
}
