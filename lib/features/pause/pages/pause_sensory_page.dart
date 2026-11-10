import 'package:flutter/material.dart';

import '../../../core/theme/eunora_tokens.dart';
import '../widgets/pause_recording.dart';

class EunoraPauseSensoryPage extends StatefulWidget {
  const EunoraPauseSensoryPage({super.key});

  @override
  State<EunoraPauseSensoryPage> createState() => _EunoraPauseSensoryPageState();
}

class _EunoraPauseSensoryPageState extends State<EunoraPauseSensoryPage> {
  // Contenido fijo de la actividad.
  static const _steps = [
    (
      number: '5',
      title: 'Encuentra 5 cosas que\npuedas ver',
      icon: Icons.visibility_outlined,
      options: ['Un color', 'Una forma', 'Un objeto', 'Una textura', 'Una luz'],
    ),
    (
      number: '4',
      title: 'Nota 4 cosas que\npuedas tocar',
      icon: Icons.touch_app_outlined,
      options: ['Tu ropa', 'Tus manos', 'El suelo', 'Una superficie'],
    ),
    (
      number: '3',
      title: 'Escucha 3 sonidos\na tu alrededor',
      icon: Icons.hearing_outlined,
      options: ['Una voz', 'Un sonido cercano', 'Un sonido lejano'],
    ),
    (
      number: '2',
      title: 'Reconoce 2 aromas',
      icon: Icons.air_outlined,
      options: ['Un aroma', 'El aire'],
    ),
    (
      number: '1',
      title: 'Nota 1 sabor o\nsensación',
      icon: Icons.sentiment_satisfied_alt_outlined,
      options: ['Un sabor'],
    ),
  ];

  // Estado de la actividad.
  int _step = 0;
  bool _started = false;
  final Set<int> _selected = {};

  // Datos derivados del estado.
  bool get _canContinue => _selected.length >= int.parse(_steps[_step].number);

  // Acciones y navegación.
  Future<void> _start() async {
    if (!await PauseRecording.start(context) || !mounted) return;
    setState(() => _started = true);
  }

  void _continue() {
    if (!_canContinue) return;
    if (_step == _steps.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _step += 1;
      _selected.clear();
    });
  }

  void _finish() {
    if (!mounted) return;
    PauseRecording.finish(context);
  }

  // Composición visual principal.
  @override
  Widget build(BuildContext context) {
    final current = _steps[_step];
    final target = int.parse(current.number);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/pause/pause_teal.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _header(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
                    child: Column(
                      children: [
                        _badge(),
                        const SizedBox(height: 14),
                        const Text(
                          'Vuelve al presente',
                          style: TextStyle(
                            color: EunoraTokens.teal700,
                            fontSize: 23,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Observa tu entorno sin apurarte.',
                          style: TextStyle(
                            color: EunoraTokens.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _progress(),
                        const SizedBox(height: 12),
                        _squareBanner(current),
                        const SizedBox(height: 12),
                        Text(
                          'Toca uno por cada cosa que encuentres',
                          style: TextStyle(
                            color: EunoraTokens.teal700,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _selectionSquares(target),
                        const SizedBox(height: 20),
                        _continueButton(),
                        if (_started) ...[
                          const SizedBox(height: 4),
                          TextButton(
                            onPressed: _finish,
                            child: const Text('Terminar antes'),
                          ),
                        ],
                      ],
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

  // Secciones visuales en el orden en que aparecen.
  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(10, 4, 18, 0),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        const Expanded(
          child: Text(
            'Pausa sensorial',
            style: TextStyle(
              color: Color(0xFF102A31),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _badge() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
    decoration: BoxDecoration(
      color: EunoraTokens.teal100,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Text(
      'Pausa 5-4-3-2-1',
      style: TextStyle(color: EunoraTokens.teal700, fontSize: 10),
    ),
  );

  Widget _progress() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Paso ${_step + 1} de 5',
        style: const TextStyle(color: EunoraTokens.muted, fontSize: 10),
      ),
      const SizedBox(height: 7),
      Row(
        children: List.generate(
          5,
          (index) => Expanded(
            child: Container(
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: index <= _step
                    ? EunoraTokens.teal400
                    : EunoraTokens.neutral200,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _squareBanner(
    ({String number, String title, IconData icon, List<String> options})
    current,
  ) => AspectRatio(
    aspectRatio: 1,
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: EunoraTokens.teal100.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: EunoraTokens.teal200,
            child: Icon(current.icon, size: 42, color: EunoraTokens.teal700),
          ),
          const SizedBox(height: 5),
          Text(
            current.number,
            style: const TextStyle(
              color: EunoraTokens.teal700,
              fontSize: 38,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            current.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: EunoraTokens.teal700,
              fontSize: 18,
              height: 1.12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _selectionSquares(int target) => Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: WrapAlignment.center,
    children: List.generate(
      target,
      (index) => InkWell(
        onTap: !_started
            ? _start
            : () => setState(() {
                if (_selected.contains(index)) {
                  _selected.remove(index);
                } else {
                  _selected.add(index);
                }
              }),
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _selected.contains(index)
                ? EunoraTokens.teal300
                : Colors.white.withValues(alpha: .82),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _selected.contains(index)
                  ? EunoraTokens.teal600
                  : EunoraTokens.neutral400,
              width: _selected.contains(index) ? 2 : 1,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _continueButton() => SizedBox(
    width: double.infinity,
    height: 50,
    child: FilledButton(
      onPressed: !_started
          ? _start
          : _canContinue
          ? _continue
          : null,
      style: FilledButton.styleFrom(
        backgroundColor: EunoraTokens.teal600,
        disabledBackgroundColor: EunoraTokens.teal600.withValues(alpha: .30),
        shape: const StadiumBorder(),
      ),
      child: Text(
        !_started ? 'Iniciar' : 'Continuar',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
  );
}
