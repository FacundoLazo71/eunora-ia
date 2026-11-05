part of '../../profile_pages.dart';

class _ProfileSubpage extends StatelessWidget {
  const _ProfileSubpage({
    required this.title,
    required this.subtitle,
    required this.child,
    this.onTabSelected,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final ValueChanged<int>? onTabSelected;

  void _selectTab(BuildContext context, int index) {
    if (index == 3) {
      Navigator.pop(context);
    } else if (onTabSelected != null) {
      Navigator.pop(context);
      onTabSelected!(index);
    }
  }

  @override
  Widget build(BuildContext context) => _ProfileShell(
    onTabSelected: (index) => _selectTab(context, index),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProfileHeader(
          title: title,
          subtitle: subtitle,
          onBack: () => Navigator.pop(context),
        ),
        const SizedBox(height: 17),
        child,
      ],
    ),
  );
}

class _ProfileShell extends StatelessWidget {
  const _ProfileShell({required this.child, required this.onTabSelected});

  final Widget child;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: EunoraTokens.background,
    body: LayoutBuilder(
      builder: (context, constraints) {
        // En teléfonos usa todo el ancho.
        // En tablets evita que el contenido se estire demasiado.
        final contentWidth = constraints.maxWidth > 480
            ? 480.0
            : constraints.maxWidth;

        // Inicio fue construido sobre una base de 360 px.
        // Este escalado hace que la barra de Perfil se vea igual.
        final navScale = constraints.maxWidth > 360
            ? (constraints.maxWidth / 360.0).clamp(1.0, 1.15).toDouble()
            : 1.0;

        final navHeight = 56.0 * navScale;

        final navigation = EunoraBottomNav(
          selectedIndex: 3,
          onDestinationSelected: onTabSelected,
        );

        return Column(
          children: [
            Expanded(
              child: _ProfileBackground(
                child: SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: contentWidth,
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ColoredBox(
              color: const Color(0xF9F7FAF9),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: navHeight,
                  child: navScale == 1.0
                      ? navigation
                      : FittedBox(
                          fit: BoxFit.fill,
                          child: SizedBox(
                            width: 360,
                            height: 56,
                            child: navigation,
                          ),
                        ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: trailing == null ? 54 : 61,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          top: 7,
          width: 44,
          height: 44,
          child: IconButton(
            key: const Key('profile-back'),
            onPressed: onBack,
            padding: EdgeInsets.zero,
            alignment: Alignment.topLeft,
            icon: Image.asset(
              _back,
              width: 22,
              height: 22,
              fit: BoxFit.contain,
            ),
          ),
        ),
        Positioned(
          left: 45,
          top: 7,
          right: 0,
          child: _PageHeading(title: title, subtitle: subtitle),
        ),
        if (trailing != null) Positioned(right: 0, bottom: 0, child: trailing!),
      ],
    ),
  );
}

class _ProfileBackground extends StatelessWidget {
  const _ProfileBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: EunoraTokens.background),
      Opacity(
        opacity: 0.16,
        child: Image.asset(
          _background,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => Image.asset(
            _fallbackBackground,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
      child,
    ],
  );
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Inter',
          color: EunoraTokens.ink,
          fontSize: 20,
          height: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Inter',
          color: EunoraTokens.muted,
          fontSize: 14,
          height: 1.25,
        ),
      ),
    ],
  );
}
