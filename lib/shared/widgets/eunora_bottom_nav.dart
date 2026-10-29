import 'package:flutter/material.dart';

/// Barra de navegación definitiva de Figma, compartida entre pantallas.
/// Un único recurso por icono y estado, reutilizado en todas las pantallas.
class EunoraBottomNav extends StatelessWidget {
  const EunoraBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _teal = Color(0xFF176B66);
  static const _muted = Color(0xFF667980);
  static const _nav = 'assets/images/shared/';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Barra de navegación principal',
      child: SizedBox(
        height: 56,
        width: 360,
        child: Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(color: Color(0xF9F7FAF9)),
            ),
            const Positioned(
              top: 0,
              width: 360,
              height: 1,
              child: ColoredBox(color: Color(0xFFD7E4E0)),
            ),
            _navItem(
              0,
              'Inicio',
              x: 0,
              width: 89,
              image: selectedIndex == 0
                  ? '${_nav}nav_inicio_activo.png'
                  : '${_nav}nav_inicio_inactivo.png',
              imageY: 3,
              imageW: 35,
              imageH: 34,
            ),
            _navItem(
              1,
              'Enfoque',
              x: 89,
              width: 90,
              image: selectedIndex == 1
                  ? '${_nav}nav_enfoque_activo.png'
                  : '${_nav}nav_enfoque_inactivo.png',
              imageY: 9,
              imageW: 25,
              imageH: 25,
            ),
            _navItem(
              2,
              'Analítica',
              x: 179,
              width: 89,
              image: '${_nav}nav_analitica_inactiva.png',
              imageY: 5,
              imageW: 36,
              imageH: 30,
            ),
            _navItem(
              3,
              'Perfil',
              x: 268,
              width: 92,
              image: '${_nav}nav_perfil_inactivo.png',
              imageY: 6,
              imageW: 34,
              imageH: 31,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    String name, {
    required double x,
    required double width,
    required String image,
    required double imageY,
    required double imageW,
    required double imageH,
  }) {
    final centeredImageX = x + (width - imageW) / 2;

    return Stack(
      children: [
        Positioned(
          left: x,
          top: 0,
          width: width,
          height: 56,
          child: Semantics(
            button: true,
            selected: selectedIndex == index,
            label: name,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onDestinationSelected(index),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        Positioned(
          left: centeredImageX,
          top: imageY,
          width: imageW,
          height: imageH,
          child: IgnorePointer(
            child: Image.asset(image, fit: BoxFit.fill),
          ),
        ),
        Positioned(
          left: x,
          top: 38,
          width: width,
          height: 18,
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.topCenter,
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selectedIndex == index ? _teal : _muted,
                  fontSize: 10,
                  height: 1.15,
                  fontWeight: selectedIndex == index
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
