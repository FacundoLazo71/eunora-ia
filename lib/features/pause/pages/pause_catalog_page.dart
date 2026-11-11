import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../data/pause_catalog_data.dart';
import '../models/pause_models.dart';
import 'pause_activity_page.dart';
import 'pause_breathing_page.dart';
import 'pause_emotion_page.dart';
import 'pause_environment_page.dart';
import 'pause_meditation_page.dart';
import 'pause_mental_dump_page.dart';
import 'pause_screen_break_page.dart';
import 'pause_sensory_page.dart';
import 'pause_situation_page.dart';
import 'pause_stretch_page.dart';
import 'pause_walk_page.dart';
import '../../../core/theme/eunora_typography.dart';

part '../widgets/catalog/pause_catalog_widgets.dart';

class EunoraPauseCatalogPage extends StatelessWidget {
  const EunoraPauseCatalogPage({super.key});

  // Navegación hacia la pausa seleccionada.
  void _open(BuildContext context, PauseKind kind) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) {
          if (kind == PauseKind.breathing) {
            return const EunoraPauseBreathingPage();
          }
          if (kind == PauseKind.meditation) {
            return const EunoraPauseMeditationPage();
          }
          if (kind == PauseKind.sensory) {
            return const EunoraPauseSensoryPage();
          }
          if (kind == PauseKind.mentalDump) {
            return const EunoraPauseMentalDumpPage();
          }
          if (kind == PauseKind.stretch) {
            return const EunoraPauseStretchPage();
          }
          if (kind == PauseKind.walk) {
            return const EunoraPauseWalkPage();
          }
          if (kind == PauseKind.screenBreak) {
            return const EunoraPauseScreenBreakPage();
          }
          if (kind == PauseKind.environment) {
            return const EunoraPauseEnvironmentPage();
          }
          if (kind == PauseKind.emotion) {
            return const EunoraPauseEmotionPage();
          }
          if (kind == PauseKind.situation) {
            return const EunoraPauseSituationPage();
          }
          return EunoraPauseActivityPage(kind: kind);
        },
      ),
    );
  }

  // Catálogo visual en el mismo orden que aparece en pantalla.
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF9),
    body: Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFFF7FAF9)),

        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.5,
              child: Image.asset(
                'assets/images/backgrounds/05_botanical_background_aura_pause.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),

        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.55, 0.85, 1.0],
                  colors: [
                    const Color(0xFFF7FAF9).withValues(alpha: 0.10),
                    const Color(0xFFF7FAF9).withValues(alpha: 0.0),
                    const Color(0xFFF7FAF9).withValues(alpha: 0.85),
                    const Color(0xFFF7FAF9),
                  ],
                ),
              ),
            ),
          ),
        ),

        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF2E446B),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Pausa consciente',
                      style: EunoraTypography.pageTitleStyle.copyWith(
                        color: const Color(0xFF102A31),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Elige una pausa según cómo te sientas.',
                        textAlign: TextAlign.center,
                        style: EunoraTypography.bodyStyle.copyWith(
                          color: EunoraTokens.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pequeñas pausas también cuentan.',
                        textAlign: TextAlign.center,
                        style: EunoraTypography.captionStyle.copyWith(
                          color: EunoraTokens.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '¿Qué necesitas ahora?',
                  style: EunoraTypography.sectionTitleStyle.copyWith(
                    color: EunoraTokens.ink,
                  ),
                ),
                const SizedBox(height: 10),
                _CategoryCard(
                  title: 'Calmarme',
                  color: EunoraTokens.purple100,
                  items: const [PauseKind.breathing, PauseKind.meditation],
                  onOpen: (kind) => _open(context, kind),
                ),
                _CategoryCard(
                  title: 'Despejar mi mente',
                  color: EunoraTokens.teal100,
                  items: const [PauseKind.sensory, PauseKind.mentalDump],
                  onOpen: (kind) => _open(context, kind),
                ),
                _CategoryCard(
                  title: 'Moverme un poco',
                  color: EunoraTokens.blue100,
                  items: const [PauseKind.stretch, PauseKind.walk],
                  onOpen: (kind) => _open(context, kind),
                ),
                _CategoryCard(
                  title: 'Entender lo que siento',
                  color: EunoraTokens.pink100,
                  items: const [PauseKind.emotion, PauseKind.situation],
                  onOpen: (kind) => _open(context, kind),
                ),
                _CategoryCard(
                  title: 'Desconectarme',
                  color: EunoraTokens.coral100,
                  items: const [PauseKind.screenBreak, PauseKind.environment],
                  onOpen: (kind) => _open(context, kind),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
