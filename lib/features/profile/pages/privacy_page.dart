part of '../profile.dart';

class EunoraPrivacyPage extends StatefulWidget {
  const EunoraPrivacyPage({
    super.key,
    required this.usagePermission,
    required this.onUsagePermissionChanged,
    this.onTabSelected,
  });

  final bool usagePermission;
  final ValueChanged<bool> onUsagePermissionChanged;
  final ValueChanged<int>? onTabSelected;

  @override
  State<EunoraPrivacyPage> createState() => _EunoraPrivacyPageState();
}

class _EunoraPrivacyPageState extends State<EunoraPrivacyPage> {
  // Estado local de los permisos.
  late bool usagePermission;
  bool notificationsPermission = _ProfileDefaults.notificationsPermission;
  bool calendarPermission = _ProfileDefaults.calendarPermission;

  // Ciclo de vida.
  @override
  void initState() {
    super.initState();
    usagePermission = widget.usagePermission;
  }

  // Acciones del usuario.
  Future<void> _setUsagePermission(bool value) async {
    final accepted =
        !value ||
        await _requestSimulatedPermission(
          context,
          title: 'Permitir uso de apps',
          text: 'Eunora podrá considerar tiempo en pantalla y patrones, pero nunca leerá el contenido de tus aplicaciones.',
        );
    if (!accepted || !mounted) return;
    setState(() => usagePermission = value);
    widget.onUsagePermissionChanged(value);
  }

  Future<void> _setNotificationsPermission(bool value) async {
    final accepted =
        !value ||
        await _requestSimulatedPermission(
          context,
          title: 'Permitir notificaciones',
          text:
              'Eunora podrá mostrar pausas y recordatorios que tú configures.',
        );
    if (!accepted || !mounted) return;
    setState(() => notificationsPermission = value);
  }

  Future<void> _setCalendarPermission(bool value) async {
    final accepted =
        !value ||
        await _requestSimulatedPermission(
          context,
          title: 'Permitir calendario',
          text: 'Eunora usará horarios para ayudarte a planificar, sin modificar eventos sin tu confirmación.',
        );
    if (!accepted || !mounted) return;
    setState(() => calendarPermission = value);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar datos locales?'),
        content: const Text(
          'Esta acción quitará los datos guardados en este dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: EunoraTokens.attention,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (result == true && context.mounted) {
      await _showMessage(
        context,
        'Acción no disponible',
        'La eliminación completa del historial requiere la sincronización de datos.',
      );
    }
  }

  void _openHealthPermissions() {
    final navigator = Navigator.of(context);
    navigator.push<void>(MaterialPageRoute(
      builder: (_) => EunoraHealthPage(
        onTabSelected: (index) {
          navigator.popUntil((route) => route.isFirst);
          widget.onTabSelected?.call(index);
        },
      ),
    ));
  }

  // Composición visual de la página.
  @override
  Widget build(BuildContext context) => _ProfileSubpage(
    title: 'Privacidad y permisos',
    subtitle: 'Tú decides qué comparte tu dispositivo.',
    onTabSelected: widget.onTabSelected,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PermissionsCard(
          usagePermission: usagePermission,
          notificationsPermission: notificationsPermission,
          calendarPermission: calendarPermission,
          onUsageChanged: _setUsagePermission,
          onNotificationsChanged: _setNotificationsPermission,
          onCalendarChanged: _setCalendarPermission,
        ),
        if (AiMockup.enabled && AiMockup.hasAccount) ...[
          const SizedBox(height: 12),
          _HealthPrivacyCard(onManage: _openHealthPermissions),
        ],
        const SizedBox(height: 12),
        const _SectionTitle('Control de tus datos'),
        const SizedBox(height: 8),
        _ControlRow(
          iconPath: _pauseIcon,
          iconColor: const Color(0xFFD5A638),
          title: 'Pausar recolección',
          subtitle: 'Detén temporalmente el registro',
          actionLabel: 'Pausar',
          onTap: () => _showMessage(
            context,
            'Pausar recolección',
            'El registro se puede detener temporalmente cuando lo necesites.',
          ),
        ),
        _ControlRow(
          iconPath: _downloadIcon,
          iconColor: const Color(0xFF6EA9BF),
          title: 'Descargar una copia',
          subtitle: 'Lleva tus datos contigo',
          actionLabel: 'Exportar',
          onTap: () => _showMessage(
            context,
            'Descargar mis datos',
            'La exportación de datos todavía no está disponible en este dispositivo.',
          ),
        ),
        _ControlRow(
          iconPath: _trashIcon,
          iconColor: const Color(0xFFB56E78),
          title: 'Borrar datos del dispositivo',
          subtitle: 'Elimina tu historial local',
          actionLabel: 'Borrar',
          danger: true,
          onTap: () => _confirmDelete(context),
        ),
        const SizedBox(height: 10),
        const _InfoCard(
          iconPath: _sparklesIcon,
          title: 'Eunora no lee el contenido',
          text: 'No accedemos a tus mensajes, contraseñas ni contenido de tus aplicaciones.',
          color: EunoraTokens.purple50,
          borderColor: EunoraTokens.purple300,
        ),
      ],
    ),
  );
}
