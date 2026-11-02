import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';

class EunoraPauseSituationPage extends StatefulWidget {
  const EunoraPauseSituationPage({super.key});

  @override
  State<EunoraPauseSituationPage> createState() =>
      _EunoraPauseSituationPageState();
}

class _EunoraPauseSituationPageState
    extends State<EunoraPauseSituationPage> {
  static const String _backgroundAsset =
      'assets/images/pause/pause_pink.png';

  static const String _situationIcon =
      'assets/images/pause/icons/situation.png';

  int _step = 0;

  final TextEditingController _whatHappenedController =
  TextEditingController();

  final TextEditingController _whatFeltController =
  TextEditingController();

  final TextEditingController _whatCanDoController =
  TextEditingController();

  @override
  void dispose() {
    _whatHappenedController.dispose();
    _whatFeltController.dispose();
    _whatCanDoController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_step < 2) {
      setState(() {
        _step++;
      });
      return;
    }

    Navigator.of(context).pop({
      'quePaso': _whatHappenedController.text,
      'queSenti': _whatFeltController.text,
      'quePuedoHacer': _whatCanDoController.text,
    });
  }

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
            errorBuilder: (_, __, ___) {
              return const ColoredBox(
                color: EunoraTokens.pink50,
              );
            },
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
              child: Column(
                children: [
                  _header(context),

                  const SizedBox(height: 16),

                  _stepContent(),

                  const SizedBox(height: 20),

                  _continueButton(),

                  const SizedBox(height: 6),

                  TextButton(
                    onPressed: () {
                      Navigator.of(context).maybePop();
                    },
                    child: const Text(
                      'Terminar antes',
                      style: TextStyle(
                        color: EunoraTokens.teal700,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepContent() {
    if (_step == 0) {
      return _happenedStep();
    }

    if (_step == 1) {
      return _feltStep();
    }

    return _actionStep();
  }

  Widget _happenedStep() {
    return Column(
      children: [
        _pill('Paso 1 de 3 · Lo que pasó'),

        const SizedBox(height: 14),

        _iconPlaceholder(),

        const SizedBox(height: 14),

        const Text(
          '¿Qué ocurrió?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: EunoraTokens.pink700,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Cuéntalo como si lo hubieras visto una cámara:\n'
              'solo lo que pasó, sin explicar por qué.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: EunoraTokens.textSecondary,
            fontSize: 11,
            height: 1.35,
          ),
        ),

        const SizedBox(height: 14),

        _textArea(
          controller: _whatHappenedController,
          hint: 'Por ejemplo: envié un mensaje y no recibí respuesta.',
          height: 112,
        ),

        const SizedBox(height: 6),

        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'No necesitas escribir todos los detalles.',
            style: TextStyle(
              color: EunoraTokens.textSecondary,
              fontSize: 11,
            ),
          ),
        ),

        const SizedBox(height: 16),

        _adviceCard(
          'En el siguiente paso revisarás qué pensaste sobre la situación, '
              'y luego qué puedes hacer.',
        ),
      ],
    );
  }

  Widget _feltStep() {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        children: [
          _pill('Paso 2 de 3 · Lo que sentí'),

          const SizedBox(height: 14),

          _iconPlaceholder(),

          const SizedBox(height: 14),

          const Text(
            '¿Qué sentiste?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EunoraTokens.pink700,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Describe brevemente qué sentiste después de la situación.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EunoraTokens.textSecondary,
              fontSize: 11,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 16),

          _textArea(
            controller: _whatFeltController,
            hint: 'Por ejemplo: sentí un vacío, tensión o preocupación.',
            height: 128,
          ),
        ],
      ),
    );
  }

  Widget _actionStep() {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        children: [
          _pill('Paso 3 de 3 · Qué puedo hacer'),

          const SizedBox(height: 14),

          _iconPlaceholder(),

          const SizedBox(height: 14),

          const Text(
            '¿Qué puedes hacer tú?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EunoraTokens.pink700,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Piensa en una acción pequeña y posible para abordar '
                'la situación.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EunoraTokens.textSecondary,
              fontSize: 11,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 16),

          _textArea(
            controller: _whatCanDoController,
            hint: 'Por ejemplo: hablarlo con calma o esperar antes de responder.',
            height: 128,
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.of(context).maybePop();
          },
          icon: const Icon(Icons.arrow_back),
          color: EunoraTokens.ink,
          iconSize: 25,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(
            minWidth: 42,
            minHeight: 42,
          ),
        ),

        const SizedBox(width: 4),

        const Text(
          'Entender la situación',
          style: TextStyle(
            color: EunoraTokens.ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: EunoraTokens.pink100,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: EunoraTokens.pink700,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _iconPlaceholder() {
    return Container(
      width: 190,
      height: 190,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: EunoraTokens.pink100,
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Image.asset(
          _situationIcon,
          width: 170,
          height: 170,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) {
            return const Icon(
              Icons.description_outlined,
              size: 110,
              color: EunoraTokens.pink600,
            );
          },
        ),
      ),
    );
  }

  Widget _textArea({
    required TextEditingController controller,
    required String hint,
    required double height,
  }) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: TextField(
        controller: controller,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: const TextStyle(
          color: EunoraTokens.ink,
          fontSize: 12,
          height: 1.3,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: EunoraTokens.muted,
            fontSize: 10,
          ),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.86),
          contentPadding: const EdgeInsets.all(13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: EunoraTokens.pink300,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: EunoraTokens.pink300,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: EunoraTokens.pink500,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _adviceCard(String text) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 72,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: EunoraTokens.pink100.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.visibility_outlined,
            color: EunoraTokens.pink600,
            size: 26,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: EunoraTokens.pink700,
                fontSize: 11,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _continueButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton(
        onPressed: _continue,
        style: FilledButton.styleFrom(
          backgroundColor: EunoraTokens.pink500,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: const Text(
          'Continuar',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}