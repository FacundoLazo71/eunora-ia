import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../widgets/pause_recording.dart';

class EunoraPauseWalkPage extends StatefulWidget {
  const EunoraPauseWalkPage({super.key});

  @override
  State<EunoraPauseWalkPage> createState() => _EunoraPauseWalkPageState();
}

class _EunoraPauseWalkPageState extends State<EunoraPauseWalkPage> {
  // Configuración fija y estado.
  static const _backgroundAsset = 'assets/images/pause/pause_blue.png';
  static const _walkImage = 'assets/images/pause/walk/walking.png';
  static const _totalSeconds = 600;

  Timer? _timer;
  int _remaining = _totalSeconds;
  bool _started = false;
  bool _paused = false;

  // Datos derivados del estado.
  String get _timeText {
    final minutes = _remaining ~/ 60;
    final seconds = _remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Ciclo de vida.
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Acciones y temporizador.
  Future<void> _start() async {
    if (!await PauseRecording.start(context) || !mounted) return;
    setState(() {
      _started = true;
      _paused = false;
    });
    _runTimer();
  }

  void _runTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused) return;
      if (_remaining <= 1) {
        _timer?.cancel();
        setState(() => _remaining = 0);
        PauseRecording.playing(context, false);
        return;
      }
      setState(() => _remaining--);
    });
  }

  void _togglePause() {
    if (!_started || _remaining == 0) return;
    setState(() => _paused = !_paused);
    PauseRecording.playing(context, !_paused);
    if (!_paused) _runTimer();
  }

  // Composición visual principal.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EunoraTokens.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _backgroundAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: EunoraTokens.teal50),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 12, 32, 20),
              child: Column(
                children: [
                  _header(context),
                  const SizedBox(height: 22),
                  _pill(),
                  const SizedBox(height: 18),
                  _imagePlaceholder(),
                  const SizedBox(height: 16),
                  Text(
                    _timeText,
                    style: const TextStyle(
                      color: EunoraTokens.ink,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Siente cada paso',
                    style: TextStyle(
                      color: EunoraTokens.ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Nota el contacto de tus pies con el suelo y mira suavemente a tu alrededor.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: EunoraTokens.textSecondary,
                      fontSize: 12,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _instructionCards(),
                  const SizedBox(height: 24),
                  _actionButton(),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _started
                        ? () => PauseRecording.finish(
                            context,
                            completed: _remaining == 0,
                          )
                        : null,
                    child: const Text('Terminar antes'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Secciones visuales en el orden en que aparecen.
  Widget _header(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back),
        color: EunoraTokens.ink,
      ),
      const SizedBox(width: 4),
      const Text(
        'Caminar conscientemente',
        style: TextStyle(
          color: EunoraTokens.ink,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _pill() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
    decoration: BoxDecoration(
      color: EunoraTokens.blue100,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Text(
      'Caminata de 10 minutos',
      style: TextStyle(
        color: EunoraTokens.blue700,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _imagePlaceholder() => AspectRatio(
    aspectRatio: 1.18,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Image.asset(
        _walkImage,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: EunoraTokens.blue100,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_outlined,
            size: 64,
            color: EunoraTokens.blue500,
          ),
        ),
      ),
    ),
  );

  Widget _instructionCards() => Row(
    children: [
      Expanded(
        child: _instructionCard(Icons.directions_walk, 'Camina a tu\nritmo'),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _instructionCard(
          Icons.visibility_outlined,
          'Mira por\ndonde vas',
        ),
      ),
    ],
  );

  Widget _instructionCard(IconData icon, String text) => Container(
    height: 58,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: EunoraTokens.blue50,
      border: Border.all(color: EunoraTokens.blue300),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Icon(icon, size: 24, color: EunoraTokens.blue600),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: EunoraTokens.blue700,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _actionButton() {
    if (!_started) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          onPressed: _start,
          style: FilledButton.styleFrom(
            backgroundColor: EunoraTokens.blue500,
            foregroundColor: Colors.white,
          ),
          child: const Text('Iniciar'),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: _remaining > 0 ? _togglePause : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: EunoraTokens.blue500,
          side: const BorderSide(color: EunoraTokens.blue400),
        ),
        child: Text(_paused ? 'Reanudar' : 'Pausar'),
      ),
    );
  }
}
