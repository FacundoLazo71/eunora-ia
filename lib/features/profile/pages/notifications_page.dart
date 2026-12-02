part of '../profile.dart';

class EunoraNotificationsPage extends StatefulWidget {
  const EunoraNotificationsPage({super.key, this.onTabSelected, this.onSimulateIntervention});

  final ValueChanged<int>? onTabSelected;
  final Future<void> Function()? onSimulateIntervention;

  @override
  State<EunoraNotificationsPage> createState() =>
      _EunoraNotificationsPageState();
}

class _EunoraNotificationsPageState extends State<EunoraNotificationsPage> {
  // Estado local de las preferencias.
  bool enabled = _ProfileDefaults.notificationsEnabled;
  bool interventions = _ProfileDefaults.interventionNotifications;
  bool habits = _ProfileDefaults.habitNotifications;
  bool weeklySummary = _ProfileDefaults.weeklySummaryNotifications;
  bool silentHours = _ProfileDefaults.silentHoursEnabled;
  TimeOfDay silentFrom = const TimeOfDay(
    hour: _ProfileDefaults.silentFromHour,
    minute: 0,
  );
  TimeOfDay silentUntil = const TimeOfDay(
    hour: _ProfileDefaults.silentUntilHour,
    minute: 0,
  );

  // Acciones del usuario.
  Future<void> _setNotificationsEnabled(bool value) async {
    if (!value) {
      setState(() => enabled = false);
      return;
    }
    final allowed = await _requestSimulatedPermission(
      context,
      title: 'Permitir notificaciones',
      text: 'Eunora usará avisos solo para los recordatorios que elijas.',
    );
    if (allowed && mounted) setState(() => enabled = true);
  }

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

  // Composición visual de la página.
  @override
  Widget build(BuildContext context) => _ProfileSubpage(
    title: 'Notificaciones',
    subtitle: 'Recordatorios y pausas suaves.',
    onTabSelected: widget.onTabSelected,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MasterPreference(
          iconPath: _notificationIcon,
          title: 'Permitir notificaciones',
          value: enabled,
          onChanged: _setNotificationsEnabled,
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Qué quieres recibir'),
        const SizedBox(height: 8),
        _ToggleRow(
          iconPath: _lotusIcon,
          title: 'Intervenciones',
          subtitle: 'Pausas cuando podrían ayudarte',
          value: interventions && enabled,
          onChanged: (value) => setState(() => interventions = value),
        ),
        _ToggleRow(
          iconPath: _habitIcon,
          title: 'Hábitos y actividades',
          subtitle: 'Avisos de lo que elegiste hacer',
          value: habits && enabled,
          onChanged: (value) => setState(() => habits = value),
        ),
        _ToggleRow(
          iconPath: _analyticIcon,
          title: 'Resumen semanal',
          subtitle: 'Un vistazo a tus avances',
          value: weeklySummary && enabled,
          onChanged: (value) => setState(() => weeklySummary = value),
        ),
        const SizedBox(height: 10),
        const _SectionTitle('Momentos de silencio'),
        const SizedBox(height: 8),
        _SilentHoursRow(
          iconPath: _moonIcon,
          subtitle: silentHours
              ? '${silentFrom.format(context)} a ${silentUntil.format(context)}'
              : 'Desactivado',
          value: silentHours && enabled,
          onChanged: enabled
              ? (value) => setState(() => silentHours = value)
              : null,
          onEdit: enabled ? _chooseSilentHours : null,
        ),
        if (widget.onSimulateIntervention != null) ...[
          const SizedBox(height: 18),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: EunoraTokens.brandTeal, shape: const StadiumBorder()),
            onPressed: enabled && interventions ? widget.onSimulateIntervention : null,
            icon: const Icon(Icons.notifications_active_outlined, size: 18),
            label: const Text('Simular intervención'),
          ),
        ],
        const SizedBox(height: 12),
        _InfoCard(
          iconPath: _alertIcon,
          text: 'Eunora no enviará avisos fuera de lo que elijas.',
          textAlign: TextAlign.center,
          color: EunoraTokens.purple50,
          borderColor: EunoraTokens.purple300,
          iconBackground: Colors.white,
        ),
      ],
    ),
  );
}
