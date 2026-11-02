import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import 'pause_models.dart';

class EunoraPauseActivityPage extends StatefulWidget {
  const EunoraPauseActivityPage({super.key, required this.kind});
  final PauseKind kind;

  @override
  State<EunoraPauseActivityPage> createState() =>
      _EunoraPauseActivityPageState();
}

class _EunoraPauseActivityPageState extends State<EunoraPauseActivityPage> {
  int step = 0;
  bool playing = true;
  bool pulse = false;
  late int secondsRemaining;
  Timer? timer;
  final Set<String> selectedZones = {};
  final TextEditingController note = TextEditingController();

  PauseSpec get spec => pauseSpecs[widget.kind.index];

  @override
  void initState() {
    super.initState();
    secondsRemaining = switch (widget.kind) {
      PauseKind.breathing => 120,
      PauseKind.meditation => 300,
      PauseKind.stretch => 180,
      PauseKind.walk => 600,
      PauseKind.screenBreak => 300,
      PauseKind.environment => 300,
      _ => 0,
    };
    if (secondsRemaining > 0) _startTimer();
  }

  void _startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !playing) return;
      if (secondsRemaining <= 1) {
        timer?.cancel();
        _finish();
        return;
      }
      setState(() {
        secondsRemaining -= 1;
        pulse = !pulse;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    note.dispose();
    super.dispose();
  }

  void _finish() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pausa registrada. Gracias por darte este momento.'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: Color.alphaBlend(
              spec.softColor.withValues(alpha: .28),
              Colors.white,
            ),
          ),
          Opacity(
            opacity: .14,
            child: Image.asset(
              'assets/images/onboarding/botanical.png',
              fit: BoxFit.cover,
            ),
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 18, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        spec.title,
                        style: const TextStyle(
                          color: Color(0xFF102A31),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: spec.softColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _badge,
                          style: TextStyle(color: spec.color, fontSize: 10),
                        ),
                      ),
                      const SizedBox(height: 28),
                      _HeroVisual(spec: spec, step: step, pulse: pulse),
                      const SizedBox(height: 24),
                      if (_showsTimer)
                        Text(
                          _timer,
                          style: TextStyle(
                            color: spec.color,
                            fontSize: 36,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      Text(
                        _headline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: spec.color,
                          fontSize: 24,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: EunoraTokens.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _interactiveContent(),
                      const SizedBox(height: 24),
                      _controls(),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: _finish,
                        child: const Text('Terminar antes'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  String get _badge => switch (widget.kind) {
    PauseKind.breathing => 'Pausa de 2 minutos',
    PauseKind.meditation => 'Pausa de 5 minutos',
    PauseKind.sensory => 'Pausa 5-4-3-2-1',
    PauseKind.mentalDump => '3 minutos sugeridos',
    PauseKind.stretch => 'Paso ${(step + 1).clamp(1, 3)} de 3',
    PauseKind.walk => 'Caminata de 10 minutos',
    PauseKind.emotion => 'Paso 1 de 3 · Observar',
    PauseKind.situation => 'Paso 1 de 3 · Lo que pasó',
    PauseKind.screenBreak => 'Descanso de 2 minutos',
    PauseKind.environment => 'Pausa de 5 minutos',
  };

  String get _headline {
    if (widget.kind == PauseKind.stretch) {
      return [
        'Suelta los hombros',
        'Estira suavemente',
        'Respira y afloja',
      ][step.clamp(0, 2)];
    }
    if (widget.kind == PauseKind.sensory) {
      return [
        'Encuentra 5 cosas que puedas ver',
        'Nota 4 cosas que puedas tocar',
        'Escucha 3 sonidos a tu alrededor',
        'Reconoce 2 aromas',
        'Nota 1 sabor o sensación',
      ][step.clamp(0, 4)];
    }
    if (widget.kind == PauseKind.emotion) {
      return [
        '¿Dónde lo notas?',
        '¿Qué emoción se acerca?',
        '¿Qué necesitas ahora?',
      ][step.clamp(0, 2)];
    }
    if (widget.kind == PauseKind.situation) {
      return ['¿Qué ocurrió?', '¿Qué pensaste?', '¿Qué necesitas ahora?'][step
          .clamp(0, 2)];
    }
    return spec.headline;
  }

  String get _description {
    if (widget.kind == PauseKind.stretch) {
      return [
        'Inhala, sube los hombros y suéltalos despacio al exhalar.',
        'Alarga los brazos sin forzar el movimiento.',
        'Nota cómo se siente tu cuerpo antes de continuar.',
      ][step.clamp(0, 2)];
    }
    return spec.description;
  }

  bool get _showsTimer => const {
    PauseKind.breathing,
    PauseKind.meditation,
    PauseKind.stretch,
    PauseKind.walk,
    PauseKind.screenBreak,
    PauseKind.environment,
  }.contains(widget.kind);

  String get _timer {
    final minutes = secondsRemaining ~/ 60;
    final seconds = secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _interactiveContent() => switch (widget.kind) {
    PauseKind.breathing => const Text(
      'Sigue el ritmo del círculo',
      style: TextStyle(color: EunoraTokens.textSecondary, fontSize: 12),
    ),
    PauseKind.meditation => Column(
      children: [
        LinearProgressIndicator(
          value: .62,
          color: spec.color,
          backgroundColor: spec.softColor,
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              onPressed: () => setState(
                () => secondsRemaining = (secondsRemaining + 15)
                    .clamp(0, 300)
                    .toInt(),
              ),
              icon: const Icon(Icons.replay_10_rounded),
            ),
            const SizedBox(width: 14),
            IconButton.filled(
              onPressed: () => setState(() => playing = !playing),
              style: IconButton.styleFrom(
                backgroundColor: EunoraTokens.teal600,
                minimumSize: const Size(68, 68),
              ),
              icon: Icon(playing ? Icons.pause : Icons.play_arrow, size: 36),
            ),
            const SizedBox(width: 14),
            IconButton.filledTonal(
              onPressed: () => setState(
                () => secondsRemaining = (secondsRemaining - 15)
                    .clamp(0, 300)
                    .toInt(),
              ),
              icon: const Icon(Icons.forward_10_rounded),
            ),
          ],
        ),
      ],
    ),
    PauseKind.sensory => Column(
      children: [
        Text(
          'Paso ${step + 1} de 5',
          style: const TextStyle(color: EunoraTokens.muted, fontSize: 10),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(
            5,
            (index) => Expanded(
              child: Container(
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: index <= step
                      ? EunoraTokens.teal300
                      : EunoraTokens.neutral300,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    PauseKind.mentalDump => TextField(
      controller: note,
      minLines: 8,
      maxLines: 12,
      decoration: InputDecoration(
        hintText: 'Tengo dando vueltas...',
        filled: true,
        fillColor: Colors.white.withValues(alpha: .86),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: spec.color),
        ),
      ),
    ),
    PauseKind.stretch => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) => Container(
          width: 18,
          height: 18,
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index == step
                ? EunoraTokens.blue400
                : EunoraTokens.neutral300,
          ),
        ),
      ),
    ),
    PauseKind.walk => Row(
      children: [
        Expanded(
          child: _Tip(
            icon: Icons.directions_walk,
            text: 'Camina a tu ritmo',
            color: spec.softColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Tip(
            icon: Icons.visibility_outlined,
            text: 'Mira por dónde vas',
            color: spec.softColor,
          ),
        ),
      ],
    ),
    PauseKind.emotion => Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          (step == 0
                  ? [
                      'Cabeza o mandíbula',
                      'Garganta',
                      'Pecho',
                      'Estómago',
                      'Hombros o cuello',
                      'Manos o brazos',
                      'Piernas',
                      'Todo el cuerpo',
                    ]
                  : step == 1
                  ? [
                      'Alegría',
                      'Calma',
                      'Tristeza',
                      'Enojo',
                      'Miedo',
                      'Cansancio',
                      'No lo sé todavía',
                    ]
                  : [
                      'Descansar',
                      'Hablar con alguien',
                      'Moverme',
                      'Respirar',
                      'Estar a solas',
                    ])
              .map(
                (zone) => FilterChip(
                  label: Text(zone),
                  selected: selectedZones.contains(zone),
                  onSelected: (_) => setState(
                    () => selectedZones.contains(zone)
                        ? selectedZones.remove(zone)
                        : selectedZones.add(zone),
                  ),
                  selectedColor: EunoraTokens.pink200,
                  side: const BorderSide(color: EunoraTokens.pink300),
                ),
              )
              .toList(),
    ),
    PauseKind.situation => TextField(
      controller: note,
      minLines: 5,
      maxLines: 8,
      decoration: InputDecoration(
        hintText: switch (step) {
          0 => 'Por ejemplo: envié un mensaje y no recibí respuesta.',
          1 => 'Escribe el pensamiento que apareció.',
          _ => 'Escribe qué te ayudaría en este momento.',
        },
        filled: true,
        fillColor: Colors.white.withValues(alpha: .9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: EunoraTokens.pink300),
        ),
      ),
    ),
    PauseKind.screenBreak => const _Steps(
      items: [
        'Deja el teléfono boca abajo',
        'Respira y mira a tu alrededor',
        'Vuelve cuando te sientas listo',
      ],
    ),
    PauseKind.environment => const _Steps(
      items: [
        'Levántate con calma',
        'Ve a otro lugar cercano',
        'Busca un poco de luz o aire',
      ],
    ),
  };

  Widget _controls() {
    if (widget.kind == PauseKind.mentalDump) {
      return Column(
        children: [
          _PrimaryButton(
            label: 'Terminar y borrar',
            color: spec.color,
            onPressed: _finish,
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _finish,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: spec.color,
              side: BorderSide(color: spec.color),
            ),
            child: const Text('Guardar para después'),
          ),
        ],
      );
    }

    return _PrimaryButton(
      label:
          widget.kind == PauseKind.sensory ||
              widget.kind == PauseKind.stretch ||
              widget.kind == PauseKind.emotion ||
              widget.kind == PauseKind.situation ||
              widget.kind == PauseKind.screenBreak ||
              widget.kind == PauseKind.environment
          ? 'Continuar'
          : playing
          ? 'Pausar'
          : 'Reanudar',
      color: spec.color,
      onPressed: () {
        if (widget.kind == PauseKind.sensory) {
          if (step >= 4) {
            _finish();
            return;
          }
          setState(() => step += 1);
        } else if (widget.kind == PauseKind.stretch) {
          if (step >= 2) {
            _finish();
            return;
          }
          setState(() => step += 1);
        } else if (widget.kind == PauseKind.emotion ||
            widget.kind == PauseKind.situation) {
          if (step >= 2) {
            _finish();
          } else {
            setState(() => step += 1);
          }
        } else if (widget.kind == PauseKind.screenBreak ||
            widget.kind == PauseKind.environment) {
          _finish();
        } else {
          setState(() => playing = !playing);
        }
      },
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual({
    required this.spec,
    required this.step,
    required this.pulse,
  });
  final PauseSpec spec;
  final int step;
  final bool pulse;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 900),
    curve: Curves.easeInOut,
    width: spec.kind == PauseKind.breathing && pulse ? 270 : 250,
    height: spec.kind == PauseKind.breathing && pulse ? 270 : 250,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: spec.softColor.withValues(alpha: .72),
      boxShadow: [
        BoxShadow(color: spec.softColor, blurRadius: 30, spreadRadius: 12),
      ],
    ),
    child: Center(
      child: Container(
        width: 112,
        height: 112,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Icon(spec.icon, size: 58, color: spec.color),
      ),
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        shape: const StadiumBorder(),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    ),
  );
}

class _Tip extends StatelessWidget {
  const _Tip({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(icon, color: EunoraTokens.blue700),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: EunoraTokens.ink, fontSize: 11),
          ),
        ),
      ],
    ),
  );
}

class _Steps extends StatelessWidget {
  const _Steps({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .85),
      border: Border.all(color: EunoraTokens.coral300),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        for (var index = 0; index < items.length; index++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: EunoraTokens.coral200,
                  child: Text(
                    (index + 1).toString(),
                    style: const TextStyle(
                      color: EunoraTokens.coral700,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    items[index],
                    style: const TextStyle(
                      color: EunoraTokens.coral700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
