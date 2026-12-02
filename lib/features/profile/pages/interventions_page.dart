part of '../profile.dart';

class EunoraInterventionsPage extends StatefulWidget {
  const EunoraInterventionsPage({
    super.key,
    this.onTabSelected,
    this.onOpenHistory,
  });

  final ValueChanged<int>? onTabSelected;
  final Future<void> Function()? onOpenHistory;

  @override
  State<EunoraInterventionsPage> createState() =>
      _EunoraInterventionsPageState();
}

class _EunoraInterventionsPageState extends State<EunoraInterventionsPage> {
  // Estado local de las preferencias.
  bool enabled = _ProfileDefaults.interventionsEnabled;
  bool intentionDeviation = _ProfileDefaults.intentionDeviation;
  bool longSession = _ProfileDefaults.longSession;
  bool helpfulPattern = _ProfileDefaults.helpfulPattern;
  final selectedSupport = <String>{..._ProfileDefaults.selectedSupport};

  LocalSupportPreferences? get _localSupport {
    final account = LocalAccountStore.shared.activeEmail;
    return AiMockup.enabled && account != null
        ? LocalSupportPreferences.forAccount(account) : null;
  }

  @override
  void initState() {
    super.initState();
    final saved = _localSupport?.selected;
    if (saved != null) {
      selectedSupport
        ..clear()
        ..addAll(saved.map((kind) => kind.label));
    }
  }

  // Acciones del usuario.
  void _toggleSupport(String value) {
    setState(() {
      if (selectedSupport.contains(value)) {
        selectedSupport.remove(value);
      } else {
        selectedSupport.add(value);
      }
    });
    _localSupport?.choose(LocalSupportKind.values
        .where((kind) => selectedSupport.contains(kind.label)).toSet());
    if (_localSupport != null) AiMockup.changes.value++;
  }

  Future<void> _openInterventionsHistory() async {
    final openHistory = widget.onOpenHistory;
    if (openHistory == null) {
      _showMessage(
        context,
        'Historial de intervenciones',
        'El historial estará disponible al conectar Analítica.',
      );
      return;
    }
    await openHistory();
    if (!mounted) return;
    final saved = _localSupport?.selected;
    if (saved != null) {
      setState(() {
        selectedSupport
          ..clear()
          ..addAll(saved.map((kind) => kind.label));
      });
    }
  }

  // Composición visual de la página.
  @override
  Widget build(BuildContext context) => _ProfileSubpage(
    title: 'Intervenciones y sugerencias',
    subtitle: 'Tú decides cuándo puede acompañarte Eunora.',
    onTabSelected: widget.onTabSelected,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MasterPreference(
          iconPath: _sparklesIcon,
          title: 'Permitir sugerencias',
          value: enabled,
          onChanged: (value) => setState(() => enabled = value),
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Cuándo sugerir una pausa'),
        const SizedBox(height: 8),
        _ToggleRow(
          iconPath: _compassIcon,
          title: 'Al desviarme de mi intención',
          subtitle: 'Según el límite que elegiste',
          value: intentionDeviation && enabled,
          onChanged: (value) => setState(() => intentionDeviation = value),
        ),
        _ToggleRow(
          iconPath: _focusreminderIcon,
          title: 'Después de mucho tiempo seguido',
          subtitle: 'Cuando llevas un rato sin descansar',
          value: longSession && enabled,
          onChanged: (value) => setState(() => longSession = value),
        ),
        _ToggleRow(
          iconPath: _analyticIcon,
          title: 'Si noto un patrón que puede ayudarte',
          subtitle: 'Basado en tus registros',
          value: helpfulPattern && enabled,
          onChanged: (value) => setState(() => helpfulPattern = value),
        ),
        const SizedBox(height: 18),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionTitle('Qué tipo de apoyo prefieres'),
              const SizedBox(height: 10),

              // Opciones centradas.
              _ChoiceGroup(
                options: const [
                  'Calmarme',
                  'Despejarme',
                  'Moverme',
                  'Entenderme',
                  'Desconectarme',
                ],
                selected: selectedSupport,
                multiSelect: true,
                onSelected: _toggleSupport,
              ),

              const SizedBox(height: 16),

              // Botón como aparece en Figma.
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _openInterventionsHistory,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: EunoraTokens.brandPurple,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    side: const BorderSide(
                      color: EunoraTokens.purple300,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 28),
                      Expanded(
                        child: Text(
                          'Ver mis intervenciones',
                          textAlign: TextAlign.center,
                          style: EunoraTypography.secondaryStyle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 28,
                        color: EunoraTokens.brandPurple,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Tarjeta informativa inferior.
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 70),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: EunoraTokens.purple50,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: Image.asset(
                        _alertIcon,
                        width: 22,
                        height: 22,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Siempre puedes posponer o descartar una sugerencia.',
                        style: EunoraTypography.secondaryStyle.copyWith(
                          color: EunoraTokens.blue700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
