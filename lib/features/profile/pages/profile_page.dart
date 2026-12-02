part of '../profile.dart';

class EunoraProfilePage extends StatefulWidget {
  const EunoraProfilePage({
    super.key,
    required this.onTabSelected,
    this.userStore,
    this.onOpenInterventionsHistory,
    this.onSimulateIntervention,
    this.sessions,
    this.api,
    this.usageCapture,
    this.historyRepository,
  });

  final ValueChanged<int> onTabSelected;
  final EunoraUserStore? userStore;
  final Future<void> Function()? onOpenInterventionsHistory;
  final Future<void> Function()? onSimulateIntervention;
  final AnonymousSessions? sessions;
  final ApiClient? api;
  final UsageCaptureController? usageCapture;
  final AnalyticsHistoryRepository? historyRepository;

  @override
  State<EunoraProfilePage> createState() => _EunoraProfilePageState();
}

class _EunoraProfilePageState extends State<EunoraProfilePage> {
  AnalyticsReportData? _report;
  bool _statsFailed = false;
  Future<void> _loadStats() async {
    if (widget.historyRepository == null) return;
    try {
      final report = await widget.historyRepository!.loadReport();
      if (mounted) {
        setState(() {
          _report = report;
          _statsFailed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _statsFailed = true);
    }
  }

  // Estado y datos derivados.
  late final EunoraUserStore _userStore;

  String get name => _userStore.displayName;

  // Ciclo de vida.
  @override
  void initState() {
    super.initState();
    _userStore = widget.userStore ?? EunoraUserStore.shared;
    _userStore.addListener(_handleUserChanged);
    _loadStats();
  }

  @override
  void dispose() {
    _userStore.removeListener(_handleUserChanged);
    super.dispose();
  }

  void _handleUserChanged() {
    if (mounted) setState(() {});
  }

  // Navegación y acciones del usuario.
  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: name);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar nombre'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(
            labelText: 'Nombre visible',
            hintText: 'Ejemplo: Alex',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              controller.text.trim().isEmpty ? name : controller.text.trim(),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      _userStore.setDisplayName(result);
      if (widget.api == null && _userStore.hasAccount) {
        await LocalAccountStore.shared.updateDisplayName(_userStore.displayName);
      } else if (widget.api == null && !_userStore.hasAccount) {
        await LocalAnonymousSessionStore.save(_userStore.displayName);
      }
    }
  }

  // Composición visual de la página.
  @override
  Widget build(BuildContext context) => _ProfileShell(
    onTabSelected: widget.onTabSelected,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProfileHeader(
          title: 'Perfil',
          subtitle: 'Tu espacio de control y bienestar.',
          onBack: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              widget.onTabSelected(0);
            }
          },
          trailing: TextButton(
            onPressed: _editName,
            style: TextButton.styleFrom(
              foregroundColor: EunoraTokens.brandPurple,
              minimumSize: const Size(44, 28),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              'Editar',
              style: EunoraTypography.captionStyle.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        _ProfileHero(
          name: name,
          onTap: _editName,
          hasAccount: _userStore.hasAccount,
        ),
        const SizedBox(height: 9),
        const _SectionTitle('Tu recorrido'),
        const SizedBox(height: 11),
        _JourneyStats(
          report: _report,
          apiMode: widget.api != null,
          hasHistory: LocalAccountStore.shared.activeAccount?.isPrepared ?? false,
          persona: DemoPersona.forEmail(LocalAccountStore.shared.activeEmail),
        ),
        if (_statsFailed)
          TextButton(
            onPressed: _loadStats,
            child: const Text('No pudimos cargar las estadísticas. Reintentar'),
          ),
        const SizedBox(height: 17),
        const _SectionTitle('Privacidad y control'),
        const SizedBox(height: 9),
        _SummaryRow(
          iconPath: _securityIcon,
          title: widget.api == null
              ? 'Permisos del dispositivo'
              : 'Privacidad y consentimientos',
          subtitle: 'Revisa qué puede usar Eunora',
          value: widget.api == null
              ? _ProfileDefaults.activePermissions
              : 'Revisar',
          onTap: () => _open(
            widget.api != null
                ? EunoraApiSettingsPage(
                    settings: ApiSettings(widget.api!),
                    section: ApiSettingsSection.privacy,
                    usageCapture: widget.usageCapture,
                  )
                : EunoraPrivacyPage(
                    usagePermission: true,
                    onUsagePermissionChanged: (_) {},
                    onTabSelected: widget.onTabSelected,
                  ),
          ),
        ),
        if (AiMockup.enabled && widget.api == null && LocalAccountStore.shared.activeEmail != null)
          ValueListenableBuilder<int>(valueListenable: AiMockup.changes, builder: (context, _, child) => _SummaryRow(
            iconPath: _moonIcon, title: 'Dispositivos y datos de salud', subtitle: 'Gestiona tu conexión y permisos',
            value: AiMockup.connected ? 'Conectado' : 'Sin conexión',
            onTap: () => _open(EunoraHealthPage(onTabSelected: widget.onTabSelected)),
          )),
        _SummaryRow(
          iconPath: _eunoraknowledgeIcon,
          title: 'Lo que Eunora conoce',
          subtitle: 'Datos y patrones guardados',
          value: _ProfileDefaults.dataStatus,
          onTap: () =>
              _open(EunoraDataPage(onTabSelected: widget.onTabSelected)),
        ),
        _SummaryRow(
          iconPath: _accessIcon,
          title: 'Cuenta y acceso',
          subtitle: widget.sessions == null
              ? LocalAccountStore.shared.activeEmail ?? 'Acceso solo con nombre'
              : 'Sesión en este dispositivo',
          value: widget.sessions == null
              ? (_userStore.hasAccount ? 'Activa' : 'Sin cuenta')
              : 'Activa',
          onTap: () => _open(
            EunoraAccountPage(
              onTabSelected: widget.onTabSelected,
              userStore: _userStore,
              sessions: widget.sessions,
            ),
          ),
        ),
        const SizedBox(height: 11),
        const _SectionTitle('Preferencias'),
        const SizedBox(height: 9),
        _SummaryRow(
          iconPath: _notificationIcon,
          title: 'Notificaciones',
          subtitle: 'Recordatorios y pausas suaves',
          value: widget.api == null
              ? _ProfileDefaults.notificationsStatus
              : 'Preferencia',
          onTap: () => _open(
            widget.api != null
                ? EunoraApiSettingsPage(
                    settings: ApiSettings(widget.api!),
                    section: ApiSettingsSection.notifications,
                  )
                : EunoraNotificationsPage(onTabSelected: widget.onTabSelected, onSimulateIntervention: widget.onSimulateIntervention),
          ),
        ),
        _SummaryRow(
          iconPath: _focusreminderIcon,
          title: 'Recordatorios de foco',
          subtitle: 'Según tus objetivos',
          value: widget.api == null
              ? _ProfileDefaults.focusRemindersStatus
              : 'Pendiente',
          onTap: () => _open(
            widget.api != null
                ? EunoraApiSettingsPage(
                    settings: ApiSettings(widget.api!),
                    section: ApiSettingsSection.notifications,
                  )
                : EunoraFocusRemindersPage(onTabSelected: widget.onTabSelected),
          ),
        ),
        _SummaryRow(
          iconPath: _interventionIcon,
          title: 'Intervenciones y sugerencias',
          subtitle: 'Según tus preferencias',
          value: _ProfileDefaults.interventionsStatus,
          onTap: () => _open(
            widget.api != null
                ? EunoraApiSettingsPage(
                    settings: ApiSettings(widget.api!),
                    onOpenHistory: widget.onOpenInterventionsHistory,
                  )
                : EunoraInterventionsPage(
                    onTabSelected: widget.onTabSelected,
                    onOpenHistory: widget.onOpenInterventionsHistory,
                  ),
          ),
        ),
      ],
    ),
  );
}
