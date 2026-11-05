part of '../profile_pages.dart';

class EunoraFocusRemindersPage extends StatefulWidget {
  const EunoraFocusRemindersPage({super.key, this.onTabSelected});

  final ValueChanged<int>? onTabSelected;

  @override
  State<EunoraFocusRemindersPage> createState() =>
      _EunoraFocusRemindersPageState();
}

class _EunoraFocusRemindersPageState extends State<EunoraFocusRemindersPage> {
  // Estado local de los recordatorios.
  bool enabled = _ProfileDefaults.focusRemindersEnabled;
  bool postponedSession = _ProfileDefaults.postponedSessionReminder;
  bool afterPause = _ProfileDefaults.afterPauseReminder;
  String frequency = _ProfileDefaults.focusReminderFrequency;
  int activityLeadMinutes = _ProfileDefaults.activityLeadMinutes;

  // Datos derivados del estado.
  String get _activityLeadLabel => activityLeadMinutes == 0
      ? 'Al comenzar la actividad'
      : activityLeadMinutes == 60
      ? '1 hora antes'
      : '$activityLeadMinutes minutos antes';

  // Acciones del usuario.
  Future<void> _chooseActivityLeadTime() async {
    const options = <int>[0, 5, 10, 15, 30, 60];
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '¿Cuándo quieres que te recordemos?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: EunoraTokens.blue700,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Elige con cuánta anticipación quieres recibir el aviso.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: EunoraTokens.muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              for (final minutes in options)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(
                    minutes == 0
                        ? 'Al comenzar'
                        : minutes == 60
                        ? '1 hora antes'
                        : '$minutes minutos antes',
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                  ),
                  trailing: minutes == activityLeadMinutes
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: EunoraTokens.brandTeal,
                        )
                      : null,
                  onTap: () => Navigator.pop(sheetContext, minutes),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => activityLeadMinutes = selected);
    }
  }

  void _setEnabled(bool value) {
    setState(() => enabled = value);
  }

  void _setPostponedSession(bool value) {
    setState(() => postponedSession = value);
  }

  void _setAfterPause(bool value) {
    setState(() => afterPause = value);
  }

  void _setFrequency(String value) {
    setState(() => frequency = value);
  }

  // Composición visual de la página.
  @override
  Widget build(BuildContext context) => _ProfileSubpage(
    title: 'Recordatorios de foco',
    subtitle: 'Apoyo suave para empezar y retomar.',
    onTabSelected: widget.onTabSelected,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Interruptor principal.
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 74),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: EunoraTokens.border),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const _FocusIconCircle(
                icon: Icons.schedule_rounded,
                backgroundColor: EunoraTokens.blue50,
                iconColor: EunoraTokens.blue700,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Usar recordatorios de foco',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.blue700,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Activados',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                onChanged: _setEnabled,
                activeThumbColor: Colors.white,
                activeTrackColor: EunoraTokens.brandTeal,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: EunoraTokens.neutral200,
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        const _SectionTitle('Cuándo recordarme'),
        const SizedBox(height: 8),

        // Antes de una actividad: solo lleva flecha.
        _FocusReminderRow(
          icon: Icons.calendar_month_outlined,
          iconBackground: EunoraTokens.blue50,
          iconColor: EunoraTokens.blue700,
          title: 'Antes de una actividad',
          subtitle: _activityLeadLabel,
          onTap: enabled ? _chooseActivityLeadTime : null,
        ),

        const SizedBox(height: 2),

        // Sesión postergada: lleva interruptor.
        _FocusReminderRow(
          icon: Icons.play_circle_outline_rounded,
          iconBackground: EunoraTokens.teal50,
          iconColor: EunoraTokens.teal700,
          title: 'Si postergo una sesión',
          subtitle: 'Recordar una sola vez',
          switchValue: postponedSession && enabled,
          onSwitchChanged: enabled ? _setPostponedSession : null,
        ),

        const SizedBox(height: 2),

        // Después de una pausa: lleva interruptor.
        _FocusReminderRow(
          icon: Icons.pause_rounded,
          iconBackground: EunoraTokens.purple50,
          iconColor: EunoraTokens.purple700,
          title: 'Después de una pausa',
          subtitle: 'Preguntar si quiero retomar',
          switchValue: afterPause && enabled,
          onSwitchChanged: enabled ? _setAfterPause : null,
        ),

        const SizedBox(height: 18),
        const _SectionTitle('Frecuencia'),
        const SizedBox(height: 10),

        // Botones de frecuencia.
        Row(
          children: [
            Expanded(
              child: _FrequencyButton(
                label: 'Suave',
                selected: frequency == 'Suave',
                onPressed: () => _setFrequency('Suave'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FrequencyButton(
                label: 'Equilibrada',
                selected: frequency == 'Equilibrada',
                onPressed: () => _setFrequency('Equilibrada'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FrequencyButton(
                label: 'Frecuente',
                selected: frequency == 'Frecuente',
                onPressed: () => _setFrequency('Frecuente'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),
        Text(
          switch (frequency) {
            'Suave' =>
              'Pocos recordatorios, solo en los momentos más importantes.',
            'Frecuente' => 'Más apoyo durante el día, respetando siempre tus momentos de silencio.',
            _ =>
              'Un equilibrio entre acompañarte y dejarte avanzar a tu ritmo.',
          },
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: EunoraTokens.muted,
            fontSize: 11,
            height: 1.25,
          ),
        ),

        const SizedBox(height: 16),

        // Tarjeta informativa inferior.
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: EunoraTokens.purple50,
            border: Border.all(color: EunoraTokens.purple300),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(_privacyIcon, fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Tus recordatorios se adaptan a tus actividades, no crean obligaciones.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraTokens.purple700,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
