import 'package:flutter/material.dart';

/// Responsive bottom navigation with one accessible hit target per tab.
/// The icon/text belong to the same InkWell, so taps on labels work too.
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
  // Recursos definitivos compartidos, registrados en pubspec.yaml.
  static const _nav = 'assets/images/shared/';

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Legacy home screens may wrap this bar in FittedBox, which passes
      // unbounded width constraints. Use the original 360px base there;
      // use all available width when mounted as native bottom navigation.
      final width = constraints.hasBoundedWidth ? constraints.maxWidth : 360.0;
      return SizedBox(
        width: width,
        height: 56,
        child: Semantics(
          label: 'Barra de navegación principal',
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xF9F7FAF9),
              border: Border(top: BorderSide(color: Color(0xFFD7E4E0))),
            ),
            child: Row(
              children: [
                _item(
                  0,
                  'Inicio',
                  selectedIndex == 0
                      ? '${_nav}nav_inicio_activo.png'
                      : '${_nav}nav_inicio_inactivo.png',
                  width: 35,
                  height: 34,
                ),
                _item(
                  1,
                  'Enfoque',
                  selectedIndex == 1
                      ? '${_nav}nav_enfoque_activo.png'
                      : '${_nav}nav_enfoque_inactivo.png',
                  width: 25,
                  height: 25,
                ),
                _item(
                  2,
                  'Analítica',
                  '${_nav}nav_analitica_inactiva.png',
                  width: 43,
                  height: 36,
                ),
                _item(
                  3,
                  'Perfil',
                  '${_nav}nav_perfil_inactivo.png',
                  width: 34,
                  height: 31,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _item(
    int index,
    String label,
    String image, {
    required double width,
    required double height,
  }) => Expanded(
    child: Semantics(
      button: true,
      selected: selectedIndex == index,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('nav_tab_$index'),
          onTap: () => onDestinationSelected(index),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 36,
                child: Center(
                  child: Image.asset(
                    image,
                    width: width,
                    height: height,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selectedIndex == index ? _teal : _muted,
                  fontSize: 10,
                  fontFamily: 'Inter',
                  height: 1.15,
                  fontWeight: selectedIndex == index
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
