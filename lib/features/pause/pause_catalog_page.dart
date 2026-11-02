import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import 'pause_activity_page.dart';
import 'pause_breathing_page.dart';
import 'pause_meditation_page.dart';
import 'pause_mental_dump_page.dart';
import 'pause_models.dart';
import 'pause_sensory_page.dart';
import 'pause_screen_break_page.dart';
import 'pause_stretch_page.dart';
import 'pause_walk_page.dart';
import 'pause_environment_page.dart';
import 'pause_emotion_page.dart';
import 'pause_situation_page.dart';

class EunoraPauseCatalogPage extends StatelessWidget {
  const EunoraPauseCatalogPage({super.key});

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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.color,
    required this.items,
    required this.onOpen,
  });

  final String title;
  final Color color;
  final List<PauseKind> items;
  final ValueChanged<PauseKind> onOpen;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .82),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: EunoraTokens.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const SizedBox(width: 10),
              Expanded(
                child: _PauseCard(
                  spec: pauseSpecs[items[index].index],
                  onTap: () => onOpen(items[index]),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

class _PauseCard extends StatelessWidget {
  const _PauseCard({required this.spec, required this.onTap});

  final PauseSpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: spec.softColor,
              child: Icon(spec.icon, size: 18, color: spec.color),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spec.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EunoraTokens.ink,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '· ${spec.duration}',
                    style: const TextStyle(
                      color: EunoraTokens.muted,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: EunoraTokens.muted,
            ),
          ],
        ),
      ),
    ),
  );
}
