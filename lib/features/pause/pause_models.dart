import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';

enum PauseKind {
  breathing,
  meditation,
  sensory,
  mentalDump,
  stretch,
  walk,
  emotion,
  situation,
  screenBreak,
  environment,
}

class PauseSpec {
  const PauseSpec({
    required this.kind,
    required this.title,
    required this.duration,
    required this.headline,
    required this.description,
    required this.color,
    required this.softColor,
    required this.icon,
    required this.backgroundAsset,
  });

  final PauseKind kind;
  final String title;
  final String duration;
  final String headline;
  final String description;
  final Color color;
  final Color softColor;
  final IconData icon;
  final String backgroundAsset;
}

const pauseSpecs = <PauseSpec>[
  PauseSpec(
    kind: PauseKind.breathing,
    title: 'Respiración guiada',
    duration: '2 min',
    headline: 'Inhala lentamente',
    description: 'Por la nariz, sin apurarte',
    color: EunoraTokens.purple700,
    softColor: EunoraTokens.purple100,
    icon: Icons.air,
    backgroundAsset: 'assets/images/pause/pause_purple.png',
  ),
  PauseSpec(
    kind: PauseKind.meditation,
    title: 'Meditación breve',
    duration: '5 min',
    headline: 'Observa tu respiración',
    description: 'Deja pasar los pensamientos sin perseguirlos',
    color: EunoraTokens.purple700,
    softColor: EunoraTokens.purple100,
    icon: Icons.self_improvement,
    backgroundAsset: 'assets/images/pause/pause_purple.png',
  ),
  PauseSpec(
    kind: PauseKind.sensory,
    title: 'Pausa sensorial',
    duration: '3 min',
    headline: 'Vuelve al presente',
    description: 'Observa tu entorno sin apurarte.',
    color: EunoraTokens.teal700,
    softColor: EunoraTokens.teal100,
    icon: Icons.visibility_outlined,
    backgroundAsset: 'assets/images/pause/pause_teal.png',
  ),
  PauseSpec(
    kind: PauseKind.mentalDump,
    title: 'Descarga mental',
    duration: '3 min',
    headline: 'Suelta lo que tienes en mente',
    description: 'Escribe sin ordenar. Solo tú verás esto.',
    color: EunoraTokens.teal700,
    softColor: EunoraTokens.teal100,
    icon: Icons.edit_note,
    backgroundAsset: 'assets/images/pause/pause_teal.png',
  ),
  PauseSpec(
    kind: PauseKind.stretch,
    title: 'Estiramiento suave',
    duration: '3 min',
    headline: 'Suelta los hombros',
    description: 'Inhala, sube los hombros y suéltalos despacio al exhalar.',
    color: EunoraTokens.blue700,
    softColor: EunoraTokens.blue100,
    icon: Icons.accessibility_new,
    backgroundAsset: 'assets/images/pause/pause_blue.png',
  ),
  PauseSpec(
    kind: PauseKind.walk,
    title: 'Caminar conscientemente',
    duration: '10 min',
    headline: 'Siente cada paso',
    description: 'Nota el contacto de tus pies con el suelo y mira suavemente a tu alrededor.',
    color: EunoraTokens.blue700,
    softColor: EunoraTokens.blue100,
    icon: Icons.directions_walk,
    backgroundAsset: 'assets/images/pause/pause_blue.png',
  ),
  PauseSpec(
    kind: PauseKind.emotion,
    title: 'Identificar mi emoción',
    duration: '1 min',
    headline: '¿Dónde lo notas?',
    description: 'Puedes elegir una o varias zonas.',
    color: EunoraTokens.pink700,
    softColor: EunoraTokens.pink100,
    icon: Icons.sentiment_satisfied_alt,
    backgroundAsset: 'assets/images/pause/pause_pink.png',
  ),
  PauseSpec(
    kind: PauseKind.situation,
    title: 'Entender la situación',
    duration: '3 min',
    headline: '¿Qué ocurrió?',
    description: 'Cuéntalo como si lo hubiera visto una cámara: solo lo que pasó, sin explicar por qué.',
    color: EunoraTokens.pink700,
    softColor: EunoraTokens.pink100,
    icon: Icons.psychology_alt_outlined,
    backgroundAsset: 'assets/images/pause/pause_pink.png',
  ),
  PauseSpec(
    kind: PauseKind.screenBreak,
    title: 'Pausa sin pantalla',
    duration: '5 min',
    headline: 'Aleja la mirada de la pantalla',
    description: 'Respira y vuelve cuando te sientas listo.',
    color: EunoraTokens.coral700,
    softColor: EunoraTokens.coral100,
    icon: Icons.phone_android,
    backgroundAsset: 'assets/images/pause/pause_coral.png',
  ),
  PauseSpec(
    kind: PauseKind.environment,
    title: 'Cambiar de ambiente',
    duration: '5 min',
    headline: 'Prueba un cambio pequeño',
    description:
        'Moverte a otro espacio puede ayudar a cortar el piloto automático.',
    color: EunoraTokens.coral700,
    softColor: EunoraTokens.coral100,
    icon: Icons.door_front_door_outlined,
    backgroundAsset: 'assets/images/pause/pause_coral.png',
  ),
];
