import 'package:flutter/material.dart';

class EunoraOnboardingPermissionsPage extends StatelessWidget {
  const EunoraOnboardingPermissionsPage({super.key, this.onFinished, this.onBack});

  final void Function(BuildContext context)? onFinished;
  final VoidCallback? onBack;

  static const purple = Color(0xFF8A78C7);
  static const title = Color(0xFF26385A);
  static const secondary = Color(0xFF7C879A);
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
                final pad = constraints.maxWidth < 360 ? 18.0 : 24.0;
                final cardHeight = compact ? 88.0 : 105.0;
                final gap = compact ? 8.0 : 11.0;

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(pad, compact ? 4 : 10, pad, 4),
                    child: Column(
                      children: [
                        SizedBox(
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
                                      '$permissionsPath/permissions_back.png',
                                      width: 20,
                                      height: 20,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              const Text(
                                'Eunora',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  color: purple,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                            'Eunora puede pedir algunos permisos para acompañarte mejor. Puedes cambiarlos después.',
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
                        _Card(
                          height: cardHeight,
                          background: const Color(0xFFF3F7FD),
                          border: const Color(0xFFA9C8F2),
                          iconBackground: const Color(0xFFE6F0FD),
                          title: 'Uso de apps',
                          description: 'Compara tu tiempo en pantalla y tus momentos de foco.',
                          status: 'Concedido',
                          statusBackground: const Color(0xFFBFEDDD),
                          statusColor: const Color(0xFF146A5C),
                          icon: Image.asset(
                            '$permissionsPath/permissions_chart.png',
                            width: 23,
                            height: 20,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                          statusIcon: '$permissionsPath/status_granted.png',
                        ),
                        SizedBox(height: gap),
                        _Card(
                          height: cardHeight,
                          background: const Color(0xFFFFF9F0),
                          border: const Color(0xFFEBC879),
                          iconBackground: const Color(0xFFFFF4D8),
                          title: 'Notificaciones',
                          description: 'Recibe recordatorios y sugerencias suaves.',
                          status: 'Pendiente',
                          statusBackground: const Color(0xFFFFF4D8),
                          statusColor: const Color(0xFFCA9540),
                          icon: Image.asset(
                            '$permissionsPath/permissions_bell.png',
                            width: 23,
                            height: 23,
                            fit: BoxFit.contain,
                          ),
                          statusIcon: '$permissionsPath/status_pending.png',
                        ),
                        SizedBox(height: gap),
                        _Card(
                          height: cardHeight,
                          background: const Color(0xFFF7F5FF),
                          border: const Color(0xFFC8BFFF),
                          iconBackground: const Color(0xFFEEE8FF),
                          title: 'Calendario',
                          description: 'Ayuda a considerar tus actividades y adaptar tus sugerencias.',
                          status: 'No conectado',
                          statusBackground: const Color(0xFFFFD6DE),
                          statusColor: const Color(0xFFC96F73),
                          icon: Image.asset(
                            '$permissionsPath/permissions_calendar.png',
                            width: 22,
                            height: 21,
                            fit: BoxFit.contain,
                          ),
                          statusIcon: '$permissionsPath/status_not_connected.png',
                        ),
                        SizedBox(height: compact ? 10 : 14),
                        _Note(compact: compact),
                        SizedBox(height: compact ? 16 : 34),
                        SizedBox(
                          width: double.infinity,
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
                        SizedBox(height: compact ? 14 : 16),
                        const Text(
                          'Tus datos y permisos están bajo tu control.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: secondary,
                            fontSize: 11,
                          ),
                        ),
                        SizedBox(height: compact ? 4 : 6),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.height,
    required this.background,
    required this.border,
    required this.iconBackground,
    required this.title,
    required this.description,
    required this.status,
    required this.statusBackground,
    required this.statusColor,
    required this.icon,
    required this.statusIcon,
  });

  final double height;
  final Color background;
  final Color border;
  final Color iconBackground;
  final String title;
  final String description;
  final String status;
  final Color statusBackground;
  final Color statusColor;
  final Widget icon;
  final String statusIcon;

  @override
  Widget build(BuildContext context) {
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
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: icon,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraOnboardingPermissionsPage.title,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraOnboardingPermissionsPage.secondary,
                    fontSize: 12,
                    height: 1.05,
                  ),
                ),
                const Spacer(),
                _StatusPill(
                  label: status,
                  background: statusBackground,
                  color: statusColor,
                  iconPath: statusIcon,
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
  });

  final String label;
  final Color background;
  final Color color;
  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: 14,
            height: 14,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: color,
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 76 : 90,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(60, 12, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE4E9F0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Image.asset(
              'assets/images/onboarding/permissions/permissions_note.png',
              width: 22,
              height: 25,
              fit: BoxFit.contain,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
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
              const SizedBox(height: 4),
              const Text(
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
