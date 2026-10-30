import 'package:flutter/material.dart';

class EunoraOnboardingPermissionsPage extends StatelessWidget {
  const EunoraOnboardingPermissionsPage({
    super.key,
    this.onFinished,
    this.onBack,
  });

  final void Function(BuildContext context)? onFinished;
  final VoidCallback? onBack;

  static const purple = Color(0xFF8A78C7);
  static const title = Color(0xFF26385A);
  static const secondary = Color(0xFF7C879A);
  static const cardSecondary = Color(0xFF5F708F);
  static const permissionsPath = 'assets/images/onboarding/permissions';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/onboarding/background.png',
            fit: BoxFit.fill,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 700;
                final horizontalPadding =
                    constraints.maxWidth < 360 ? 18.0 : 24.0;
                final cardHeight = compact ? 88.0 : 105.0;
                final cardGap = compact ? 8.0 : 11.0;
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
                          _Header(onBack: onBack),
                          SizedBox(height: compact ? 10 : 16),
                          const _Progress(),
                          SizedBox(height: compact ? 20 : 30),
                          const Text(
                            'Tú tienes el control',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: title,
                              fontSize: 25,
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
                                fontSize: 14,
                                height: 1.1,
                              ),
                            ),
                          ),
                          SizedBox(height: compact ? 12 : 18),
                          _PermissionCard(
                            height: cardHeight,
                            background: const Color(0xFFF3F7FD),
                            border: const Color(0xFFA9C8F2),
                            title: 'Uso de apps',
                            description:
                                'Compara tu tiempo en pantalla y tus momentos de foco.',
                            status: 'Concedido',
                            statusBackground: const Color(0xFFBFEDDD),
                            statusColor: const Color(0xFF146A5C),
                            iconBackground: const Color(0xFFE7F0FC),
                            iconPath: '$permissionsPath/permissions_chart.png',
                            statusIconPath: '$permissionsPath/status_granted.png',
                          ),
                          SizedBox(height: cardGap),
                          _PermissionCard(
                            height: cardHeight,
                            background: const Color(0xFFFFF9F0),
                            border: const Color(0xFFEBC879),
                            title: 'Notificaciones',
                            description:
                                'Recibe recordatorios y sugerencias suaves.',
                            status: 'Pendiente',
                            statusBackground: const Color(0xFFFFF4D8),
                            statusColor: const Color(0xFFA8792F),
                            iconBackground: const Color(0xFFFFF0D4),
                            iconPath: '$permissionsPath/permissions_bell.png',
                            statusIconPath: '$permissionsPath/status_pending.png',
                          ),
                          SizedBox(height: cardGap),
                          _PermissionCard(
                            height: cardHeight,
                            background: const Color(0xFFF7F5FF),
                            border: const Color(0xFFC8BFFF),
                            title: 'Calendario',
                            description:
                                'Ayuda a considerar tus actividades y adaptar tus sugerencias.',
                            status: 'No conectado',
                            statusBackground: const Color(0xFFFFD6DE),
                            statusColor: const Color(0xFFB45F71),
                            iconBackground: const Color(0xFFEEE9FF),
                            iconColor: purple,
                            iconPath: '$permissionsPath/permissions_calendar.png',
                            statusIconPath:
                                '$permissionsPath/status_not_connected.png',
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
                          fontSize: 11,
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
                          onPressed: () => onFinished?.call(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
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
              fontSize: 14,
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
    required this.height,
    required this.background,
    required this.border,
    required this.title,
    required this.description,
    required this.status,
    required this.statusBackground,
    required this.statusColor,
    required this.iconBackground,
    this.iconColor,
    required this.iconPath,
    required this.statusIconPath,
  });

  final double height;
  final Color background;
  final Color border;
  final String title;
  final String description;
  final String status;
  final Color statusBackground;
  final Color statusColor;
  final Color iconBackground;
  final Color? iconColor;
  final String iconPath;
  final String statusIconPath;

  @override
  Widget build(BuildContext context) {
    final compact = height < 100;

    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Image.asset(
                    iconPath,
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                    color: iconColor,
                    colorBlendMode:
                        iconColor == null ? null : BlendMode.srcIn,
                    filterQuality: FilterQuality.high,
                  ),
                ],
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
                    fontSize: compact ? 13.5 : 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraOnboardingPermissionsPage.cardSecondary,
                    fontSize: compact ? 11.5 : 12.5,
                    height: 1.08,
                  ),
                ),
                _StatusPill(
                  label: status,
                  background: statusBackground,
                  color: statusColor,
                  iconPath: statusIconPath,
                  compact: compact,
                ),
              ],
            ),
          ),
        ],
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
      height: compact ? 22 : 26,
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
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Inter',
              color: color,
              fontSize: compact ? 9 : 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.1,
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
                    fontSize: 13,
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
                    fontSize: 11,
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
