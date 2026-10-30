import 'package:flutter/material.dart';

enum EunoraPermissionType { appUsage, notifications, calendar }

enum EunoraPermissionStatus { granted, pending, notConnected }

typedef EunoraPermissionRequester =
    Future<EunoraPermissionStatus?> Function(
      EunoraPermissionType permission,
      EunoraPermissionStatus currentStatus,
    );

typedef EunoraPermissionStatusChanged =
    void Function(
      EunoraPermissionType permission,
      EunoraPermissionStatus status,
    );

class EunoraOnboardingPermissionsPage extends StatefulWidget {
  const EunoraOnboardingPermissionsPage({
    super.key,
    this.onFinished,
    this.onBack,
    this.onPermissionRequested,
    this.onPermissionStatusChanged,
  });

  final void Function(BuildContext context)? onFinished;
  final VoidCallback? onBack;
  final EunoraPermissionRequester? onPermissionRequested;
  final EunoraPermissionStatusChanged? onPermissionStatusChanged;

  static const purple = Color(0xFF8A78C7);
  static const title = Color(0xFF26385A);
  static const secondary = Color(0xFF7C879A);
  static const cardSecondary = Color(0xFF5F708F);
  static const permissionsPath = 'assets/images/onboarding/permissions';

  @override
  State<EunoraOnboardingPermissionsPage> createState() =>
      _EunoraOnboardingPermissionsPageState();
}

class _EunoraOnboardingPermissionsPageState
    extends State<EunoraOnboardingPermissionsPage> {
  static const purple = EunoraOnboardingPermissionsPage.purple;
  static const title = EunoraOnboardingPermissionsPage.title;
  static const secondary = EunoraOnboardingPermissionsPage.secondary;
  static const permissionsPath =
      EunoraOnboardingPermissionsPage.permissionsPath;

  final Map<EunoraPermissionType, EunoraPermissionStatus> _statuses = {
    EunoraPermissionType.appUsage: EunoraPermissionStatus.granted,
    EunoraPermissionType.notifications: EunoraPermissionStatus.pending,
    EunoraPermissionType.calendar: EunoraPermissionStatus.notConnected,
  };

  EunoraPermissionType? _requestingPermission;

  Future<void> _requestPermission(EunoraPermissionType permission) async {
    if (_requestingPermission != null) return;

    final currentStatus = _statuses[permission]!;
    final requester = widget.onPermissionRequested;
    EunoraPermissionStatus? newStatus;

    if (requester == null) {
      newStatus = await _showPermissionDecision(permission);
    } else {
      setState(() => _requestingPermission = permission);
      try {
        newStatus = await requester(permission, currentStatus);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'No pudimos actualizar este permiso. Inténtalo nuevamente.',
                ),
              ),
            );
        }
        return;
      } finally {
        if (mounted) setState(() => _requestingPermission = null);
      }
    }

    final resolvedStatus = newStatus;
    if (!mounted ||
        resolvedStatus == null ||
        resolvedStatus == currentStatus) {
      return;
    }

    setState(() => _statuses[permission] = resolvedStatus);
    widget.onPermissionStatusChanged?.call(permission, resolvedStatus);
  }

  Future<EunoraPermissionStatus?> _showPermissionDecision(
    EunoraPermissionType permission,
  ) {
    final details = _permissionDetails(permission);

    return showModalBottomSheet<EunoraPermissionStatus>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD8DDE6),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: details.iconBackground,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                details.iconPath,
                fit: BoxFit.contain,
                color: details.iconColor,
                colorBlendMode:
                    details.iconColor == null ? null : BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              details.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: title,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              details.prompt,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: secondary,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Por ahora esta elección es simulada y puedes cambiarla cuando quieras.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                color: Color(0xFF9AA4B5),
                fontSize: 12,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                key: const Key('permission-allow-button'),
                onPressed: () => Navigator.of(sheetContext).pop(
                  EunoraPermissionStatus.granted,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Permitir',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: TextButton(
                key: const Key('permission-deny-button'),
                onPressed: () => Navigator.of(sheetContext).pop(
                  EunoraPermissionStatus.notConnected,
                ),
                style: TextButton.styleFrom(foregroundColor: secondary),
                child: const Text(
                  'No permitir',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/onboarding/background_subtle_3x.png',
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 700;
                final horizontalPadding =
                    constraints.maxWidth < 360 ? 18.0 : 24.0;
                final cardHeight = compact ? 88.0 : 105.0;
                final cardGap = compact ? 14.0 : 20.0;
                final footerBottom = compact ? 38.0 : 50.0;
                final privacyBottom = footerBottom + 48 + 8;
                final contentBottomPadding = privacyBottom + 28;

                return Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        compact ? 4 : 10,
                        horizontalPadding,
                        contentBottomPadding,
                      ),
                      child: Column(
                        children: [
                          _Header(onBack: widget.onBack),
                          SizedBox(height: compact ? 10 : 16),
                          const _Progress(),
                          SizedBox(height: compact ? 20 : 30),
                          const Text(
                            'Tú tienes el control',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: title,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: compact ? 8 : 10),
                          const SizedBox(
                            width: 312,
                            child: Text(
                              'Eunora puede pedir algunos permisos para acompañarte mejor.\n'
                              'Puedes cambiarlos después.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: secondary,
                                fontSize: 15,
                                height: 1.1,
                              ),
                            ),
                          ),
                          SizedBox(height: compact ? 12 : 18),
                          _PermissionCard(
                            permission: EunoraPermissionType.appUsage,
                            height: cardHeight,
                            background: const Color(0xFFF3F7FD),
                            border: const Color(0xFFA9C8F2),
                            title: 'Uso de apps',
                            description:
                                'Compara tu tiempo en pantalla y tus momentos de foco.',
                            status: _statuses[EunoraPermissionType.appUsage]!,
                            iconBackground: const Color(0xFFE7F0FC),
                            iconPath: '$permissionsPath/permissions_chart.png',
                            isBusy: _requestingPermission ==
                                EunoraPermissionType.appUsage,
                            onPressed: () => _requestPermission(
                              EunoraPermissionType.appUsage,
                            ),
                          ),
                          SizedBox(height: cardGap),
                          _PermissionCard(
                            permission: EunoraPermissionType.notifications,
                            height: cardHeight,
                            background: const Color(0xFFFFF9F0),
                            border: const Color(0xFFEBC879),
                            title: 'Notificaciones',
                            description:
                                'Recibe recordatorios y sugerencias suaves.',
                            status:
                                _statuses[EunoraPermissionType.notifications]!,
                            iconBackground: const Color(0xFFFFF0D4),
                            iconPath: '$permissionsPath/permissions_bell.png',
                            isBusy: _requestingPermission ==
                                EunoraPermissionType.notifications,
                            onPressed: () => _requestPermission(
                              EunoraPermissionType.notifications,
                            ),
                          ),
                          SizedBox(height: cardGap),
                          _PermissionCard(
                            permission: EunoraPermissionType.calendar,
                            height: cardHeight,
                            background: const Color(0xFFF7F5FF),
                            border: const Color(0xFFC8BFFF),
                            title: 'Calendario',
                            description:
                                'Ayuda a considerar tus actividades y adaptar tus sugerencias.',
                            status: _statuses[EunoraPermissionType.calendar]!,
                            iconBackground: const Color(0xFFEEE9FF),
                            iconColor: purple,
                            iconPath: '$permissionsPath/permissions_calendar.png',
                            isBusy: _requestingPermission ==
                                EunoraPermissionType.calendar,
                            onPressed: () => _requestPermission(
                              EunoraPermissionType.calendar,
                            ),
                          ),
                          SizedBox(height: compact ? 10 : 14),
                          _PermissionNote(compact: compact),
                        ],
                      ),
                    ),
                    Positioned(
                      left: horizontalPadding,
                      right: horizontalPadding,
                      bottom: privacyBottom,
                      child: const Text(
                        'Tus datos y permisos están bajo tu control.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: secondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Positioned(
                      left: horizontalPadding,
                      right: horizontalPadding,
                      bottom: footerBottom,
                      child: SizedBox(
                        key: const Key('permissions-continue-button'),
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => widget.onFinished?.call(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Continuar'),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionDetails {
  const _PermissionDetails({
    required this.title,
    required this.prompt,
    required this.iconBackground,
    required this.iconPath,
    this.iconColor,
  });

  final String title;
  final String prompt;
  final Color iconBackground;
  final String iconPath;
  final Color? iconColor;
}

_PermissionDetails _permissionDetails(EunoraPermissionType permission) {
  return switch (permission) {
    EunoraPermissionType.appUsage => const _PermissionDetails(
        title: 'Uso de apps',
        prompt:
            '¿Quieres permitir que Eunora compare tu tiempo en pantalla con tus momentos de foco?',
        iconBackground: Color(0xFFE7F0FC),
        iconPath:
            'assets/images/onboarding/permissions/permissions_chart.png',
      ),
    EunoraPermissionType.notifications => const _PermissionDetails(
        title: 'Notificaciones',
        prompt:
            '¿Quieres recibir recordatorios y sugerencias suaves de Eunora?',
        iconBackground: Color(0xFFFFF0D4),
        iconPath: 'assets/images/onboarding/permissions/permissions_bell.png',
      ),
    EunoraPermissionType.calendar => const _PermissionDetails(
        title: 'Calendario',
        prompt:
            '¿Quieres permitir que Eunora considere tus actividades para adaptar sus sugerencias?',
        iconBackground: Color(0xFFEEE9FF),
        iconPath:
            'assets/images/onboarding/permissions/permissions_calendar.png',
        iconColor: EunoraOnboardingPermissionsPage.purple,
      ),
  };
}

class _PermissionStatusStyle {
  const _PermissionStatusStyle({
    required this.label,
    required this.background,
    required this.color,
    required this.iconPath,
  });

  final String label;
  final Color background;
  final Color color;
  final String iconPath;
}

_PermissionStatusStyle _permissionStatusStyle(
  EunoraPermissionStatus status,
) {
  return switch (status) {
    EunoraPermissionStatus.granted => const _PermissionStatusStyle(
        label: 'Concedido',
        background: Color(0xFFBFEDDD),
        color: Color(0xFF146A5C),
        iconPath: 'assets/images/onboarding/permissions/status_granted.png',
      ),
    EunoraPermissionStatus.pending => const _PermissionStatusStyle(
        label: 'Pendiente',
        background: Color(0xFFFFF4D8),
        color: Color(0xFFA8792F),
        iconPath: 'assets/images/onboarding/permissions/status_pending.png',
      ),
    EunoraPermissionStatus.notConnected => const _PermissionStatusStyle(
        label: 'No conectado',
        background: Color(0xFFFFD6DE),
        color: Color(0xFFB45F71),
        iconPath:
            'assets/images/onboarding/permissions/status_not_connected.png',
      ),
  };
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 22,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: const Offset(-10, 0),
              child: IconButton(
                onPressed: onBack,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 22,
                  minHeight: 22,
                ),
                icon: Image.asset(
                  '${EunoraOnboardingPermissionsPage.permissionsPath}/permissions_back.png',
                  width: 22,
                  height: 22,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const Text(
            'Eunora',
            style: TextStyle(
              fontFamily: 'Inter',
              color: EunoraOnboardingPermissionsPage.purple,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.permission,
    required this.height,
    required this.background,
    required this.border,
    required this.title,
    required this.description,
    required this.status,
    required this.iconBackground,
    this.iconColor,
    required this.iconPath,
    required this.isBusy,
    required this.onPressed,
  });

  final EunoraPermissionType permission;
  final double height;
  final Color background;
  final Color border;
  final String title;
  final String description;
  final EunoraPermissionStatus status;
  final Color iconBackground;
  final Color? iconColor;
  final String iconPath;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final compact = height < 100;
    final statusStyle = _permissionStatusStyle(status);
    final actionLabel = status == EunoraPermissionStatus.granted
        ? 'Cambiar'
        : 'Permitir';

    return Semantics(
      button: true,
      label: '$title. ${statusStyle.label}. $actionLabel permiso.',
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: border),
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('permission-card-${permission.name}'),
          onTap: isBusy ? null : onPressed,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        iconPath,
                        width: 28,
                        height: 28,
                        fit: BoxFit.contain,
                        color: iconColor,
                        colorBlendMode:
                            iconColor == null ? null : BlendMode.srcIn,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: EunoraOnboardingPermissionsPage.title,
                            fontSize: compact ? 14 : 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color:
                                EunoraOnboardingPermissionsPage.cardSecondary,
                            fontSize: compact ? 12 : 13,
                            height: 1.08,
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: _StatusPill(
                                  label: statusStyle.label,
                                  background: statusStyle.background,
                                  color: statusStyle.color,
                                  iconPath: statusStyle.iconPath,
                                  compact: compact,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: compact ? 68 : 80,
                              ),
                              child: Text(
                                isBusy ? 'Procesando…' : '$actionLabel ›',
                                key: Key(
                                  'permission-action-${permission.name}',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  color:
                                      EunoraOnboardingPermissionsPage.title,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.background,
    required this.color,
    required this.iconPath,
    required this.compact,
  });

  final String label;
  final Color background;
  final Color color;
  final String iconPath;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 24 : 27,
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: compact ? 17 : 20,
            height: compact ? 17 : 20,
            fit: BoxFit.contain,
            color: color,
            colorBlendMode: BlendMode.srcIn,
            filterQuality: FilterQuality.high,
          ),
          SizedBox(width: compact ? 4 : 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionNote extends StatelessWidget {
  const _PermissionNote({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('permissions-note'),
      height: compact ? 76 : 94,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE4E9F0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: Image.asset(
              '${EunoraOnboardingPermissionsPage.permissionsPath}/permissions_note.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Algunas funciones dependen de estos permisos',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraOnboardingPermissionsPage.title,
                    fontSize: 14,
                    height: 1.05,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'La analítica automática y personalización serán limitadas si no hay permisos.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraOnboardingPermissionsPage.secondary,
                    fontSize: 12,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 1; index <= 5; index++) ...[
          Container(
            width: index == 3 ? 20 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: index == 3
                  ? EunoraOnboardingPermissionsPage.purple
                  : const Color(0xFFE3E5E8),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          if (index < 5) const SizedBox(width: 4),
        ],
      ],
    );
  }
}
