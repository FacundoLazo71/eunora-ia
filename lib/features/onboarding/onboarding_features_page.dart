import 'package:flutter/material.dart';
class EunoraOnboardingFeaturesPage extends StatelessWidget {
  const EunoraOnboardingFeaturesPage({super.key, this.onFinished, this.onBack});

  final void Function(BuildContext context)? onFinished;
  final VoidCallback? onBack;

  static const purple = Color(0xFF8A78C7);
  static const titleColor = Color(0xFF26385A);
  static const secondary = Color(0xFF7C879A);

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
                final pad = constraints.maxWidth < 360 ? 18.0 : 24.0;
                final cardHeight = compact ? 82.0 : 100.0;
                final gap = compact ? 14.0 : 20.0;
                final iconSize = compact ? 46.0 : 56.0;

                final footerBottom = compact ? 38.0 : 50.0;
                final contentBottomPadding = footerBottom + 48 + 20;

                return Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        pad,
                        0,
                        pad,
                        contentBottomPadding,
                      ),
                      child: Column(
                        children: [
                      SizedBox(height: compact ? 4 : 10),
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
                                    'assets/images/onboarding/permissions/permissions_back.png',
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
                                color: purple,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: compact ? 10 : 16),
                      const _OnboardingProgress(currentPage: 2),
                      SizedBox(height: compact ? 34 : 48),
                      const Text(
                        'Así puede acompañarte',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: EunoraOnboardingFeaturesPage.titleColor,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: compact ? 12 : 14),
                      const Center(
                        child: SizedBox(
                          width: 312,
                          child: Text(
                            'Pequeños cambios pueden ayudarte a recuperar tu tiempo, foco y bienestar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: EunoraOnboardingFeaturesPage.secondary,
                              fontSize: 15,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: compact ? 16 : 20),
                      Column(
                          children: [
                            _FeatureCard(
                              height: cardHeight,
                              iconSize: iconSize,
                              backgroundColor: const Color(0xFFF3F7FD),
                              borderColor: const Color(0xFFA9C8F2),
                              iconBackgroundColor: const Color(0xFFE6F0FD),
                              iconPath: 'assets/images/onboarding/time_focus_final.png',
                              iconScale: 0.62,
                              title: 'Entiende tu tiempo',
                              description: 'Compara tiempo en pantalla recreativa con tus momentos de enfoque.',
                            ),
                            SizedBox(height: gap),
                            _FeatureCard(
                              height: cardHeight,
                              iconSize: iconSize,
                              backgroundColor: const Color(0xFFF0FBF8),
                              borderColor: const Color(0xFF9ADAC8),
                              iconBackgroundColor: const Color(0xFFE3F7F0),
                              iconPath: 'assets/images/onboarding/objectives.png',
                              title: 'Avanza con intención',
                              description: 'Crea objetivos, tareas e intenciones personales.',
                            ),
                            SizedBox(height: gap),
                            _FeatureCard(
                              height: cardHeight,
                              iconSize: iconSize,
                              backgroundColor: const Color(0xFFFFF7FC),
                              borderColor: const Color(0xFFF1B7D8),
                              iconBackgroundColor: const Color(0xFFFDE8F3),
                              iconPath: 'assets/images/onboarding/wellbeing.png',
                              title: 'Cuida tu bienestar',
                              description: 'Registra emociones, hábitos e intervenciones para descubrir patrones.',
                            ),
                            SizedBox(height: gap),
                            _FeatureCard(
                              height: cardHeight,
                              iconSize: iconSize,
                              backgroundColor: const Color(0xFFF7F5FF),
                              borderColor: const Color(0xFFC8BFFF),
                              iconBackgroundColor: const Color(0xFFEEE8FF),
                              iconPath: 'assets/images/onboarding/privacy.png',
                              title: 'Tú decides qué se registra',
                              description: 'Apps como Eunora o Calculadora pueden quedar fuera del tiempo de distracción.',
                            ),
                        ],
                      ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: pad,
                      right: pad,
                      bottom: footerBottom,
                      child: SizedBox(
                        key: const Key('features-continue-button'),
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

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.height,
    required this.iconSize,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackgroundColor,
    required this.iconPath,
    this.iconScale = 0.8,
    required this.title,
    required this.description,
  });

  final double height;
  final double iconSize;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackgroundColor;
  final String iconPath;
  final double iconScale;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: height < 90 ? 12 : 20),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(color: iconBackgroundColor, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Image.asset(
              iconPath,
              width: iconSize * iconScale,
              height: iconSize * iconScale,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraOnboardingFeaturesPage.titleColor,
                    fontSize: height < 90 ? 14 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: height < 90 ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: EunoraOnboardingFeaturesPage.secondary,
                    fontSize: height < 90 ? 12 : 13,
                    height: 1.2,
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

class _OnboardingProgress extends StatelessWidget {
  const _OnboardingProgress({required this.currentPage});

  final int currentPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 1; index <= 5; index++) ...[
          Container(
            width: index == currentPage ? 20 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: index == currentPage ? EunoraOnboardingFeaturesPage.purple : const Color(0xFFE3E5E8),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          if (index < 5) const SizedBox(width: 4),
        ],
      ],
    );
  }
}

