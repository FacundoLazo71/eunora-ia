part of '../profile_pages.dart';

class EunoraNotificationsPage extends StatefulWidget {
  const EunoraNotificationsPage({super.key, this.onTabSelected});

  final ValueChanged<int>? onTabSelected;

  @override
  State<EunoraNotificationsPage> createState() =>
      _EunoraNotificationsPageState();
}

class _EunoraNotificationsPageState extends State<EunoraNotificationsPage> {
  bool enabled = true;
  bool interventions = true;
  bool habits = true;
  bool weeklySummary = true;
  bool silentHours = true;
  TimeOfDay silentFrom = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay silentUntil = const TimeOfDay(hour: 8, minute: 0);

  @override
  Widget build(BuildContext context) => _ProfileSubpage(
    title: 'Notificaciones',
    subtitle: 'Recordatorios y pausas suaves.',
    onTabSelected: widget.onTabSelected,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MasterPreference(
          iconPath: _wellbeingIcon,
          title: 'Permitir notificaciones',
          value: enabled,
          onChanged: (value) async {
            if (!value) {
              setState(() => enabled = false);
              return;
            }
            final allowed = await _requestSimulatedPermission(
              context,
              title: 'Permitir notificaciones',
              text: 'Eunora usará avisos solo para los recordatorios que elijas. Este permiso está simulado por ahora.',
            );
            if (allowed && mounted) setState(() => enabled = true);
          },
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Qué quieres recibir'),
        const SizedBox(height: 8),
        _ToggleRow(
          iconPath: _intentIcon,
          title: 'Intervenciones',
          subtitle: 'Pausas cuando podrían ayudarte',
          value: interventions && enabled,
          onChanged: (value) => setState(() => interventions = value),
        ),
        _ToggleRow(
          iconPath: _wellbeingIcon,
          title: 'Hábitos y actividades',
          subtitle: 'Avisos de lo que elegiste hacer',
          value: habits && enabled,
          onChanged: (value) => setState(() => habits = value),
        ),
        _ToggleRow(
          iconPath: _focusIcon,
          title: 'Resumen semanal',
          subtitle: 'Un vistazo a tus avances',
          value: weeklySummary && enabled,
          onChanged: (value) => setState(() => weeklySummary = value),
        ),
        const SizedBox(height: 10),
        const _SectionTitle('Momentos de silencio'),
        const SizedBox(height: 8),
        _SilentHoursRow(
          iconPath: _privacyIcon,
          subtitle: silentHours
              ? '${silentFrom.format(context)} a ${silentUntil.format(context)}'
              : 'Desactivado',
          value: silentHours && enabled,
          onChanged: enabled
              ? (value) => setState(() => silentHours = value)
              : null,
          onEdit: enabled ? _chooseSilentHours : null,
        ),
        const SizedBox(height: 12),
        _InfoCard(
          iconPath: _privacyIcon,
          text: 'Eunora no enviará avisos fuera de lo que elijas.',
          textAlign: TextAlign.center,
          color: EunoraTokens.purple50,
          borderColor: EunoraTokens.purple300,
          iconBackground: Colors.white,
        ),
      ],
    ),
  );

  Future<void> _chooseSilentHours() async {
    final from = await showTimePicker(
      context: context,
      initialTime: silentFrom,
      helpText: 'Comenzar silencio',
    );
    if (from == null || !mounted) return;
    final until = await showTimePicker(
      context: context,
      initialTime: silentUntil,
      helpText: 'Finalizar silencio',
    );
    if (until == null || !mounted) return;
    setState(() {
      silentFrom = from;
      silentUntil = until;
      silentHours = true;
    });
  }
}

class _SilentHoursRow extends StatelessWidget {
  const _SilentHoursRow({
    required this.iconPath,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.onEdit,
  });

  final String iconPath;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 72),
    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: EunoraTokens.border),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        _AssetIcon(path: iconPath, background: EunoraTokens.purple50),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'No molestar',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: EunoraTokens.blue700,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: EunoraTokens.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: EunoraTokens.brandTeal,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: EunoraTokens.neutral200,
        ),
      ],
    ),
  );
}
