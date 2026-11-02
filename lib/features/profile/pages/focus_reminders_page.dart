part of '../profile_pages.dart';

class EunoraFocusRemindersPage extends StatefulWidget {
  const EunoraFocusRemindersPage({super.key, this.onTabSelected});

  final ValueChanged<int>? onTabSelected;

  @override
  State<EunoraFocusRemindersPage> createState() =>
      _EunoraFocusRemindersPageState();
}

class _EunoraFocusRemindersPageState extends State<EunoraFocusRemindersPage> {
  bool enabled = true;
  bool postponedSession = true;
  bool afterPause = true;
  String frequency = 'Equilibrada';
  int activityLeadMinutes = 10;

  String get _activityLeadLabel => activityLeadMinutes == 0
      ? 'Al comenzar la actividad'
      : activityLeadMinutes == 60
      ? '1 hora antes'
      : '$activityLeadMinutes minutos antes';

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
                onChanged: (value) {
                  setState(() => enabled = value);
                },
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
          onSwitchChanged: enabled
              ? (value) {
                  setState(() => postponedSession = value);
                }
              : null,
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
          onSwitchChanged: enabled
              ? (value) {
                  setState(() => afterPause = value);
                }
              : null,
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
                onPressed: () {
                  setState(() => frequency = 'Suave');
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FrequencyButton(
                label: 'Equilibrada',
                selected: frequency == 'Equilibrada',
                onPressed: () {
                  setState(() => frequency = 'Equilibrada');
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FrequencyButton(
                label: 'Frecuente',
                selected: frequency == 'Frecuente',
                onPressed: () {
                  setState(() => frequency = 'Frecuente');
                },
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
