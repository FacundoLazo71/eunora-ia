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
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF8F4FF), Color(0xFFF5FFFB)],
              ),
            ),
          ),
          Opacity(
            opacity: .16,
            child: Image.asset(
              'assets/images/onboarding/botanical.png',
              fit: BoxFit.cover,
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Pausa consciente',
                      style: TextStyle(
                        color: Color(0xFF102A31),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'Elige una pausa según cómo te sientas.',
                        style: TextStyle(
                          color: EunoraTokens.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Pequeñas pausas también cuentan.',
                        style: TextStyle(
                          color: EunoraTokens.muted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '¿Qué necesitas ahora?',
                  style: TextStyle(
                    color: EunoraTokens.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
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
        ],
      ),
    ),
  );
}
