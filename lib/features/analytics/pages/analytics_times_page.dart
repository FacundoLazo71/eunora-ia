import 'package:flutter/material.dart';

import '../domain/analytics_report.dart';
import '../widgets/real_analytics_panel.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../widgets/analytics_section_header.dart';
import '../../wellbeing/pages/analytics_wellbeing_page.dart';
import '../../goals/pages/analytics_progress_page.dart';
import '../../goals/data/demo_progress_repository.dart';
import '../../goals/domain/progress_data.dart';
import '../../wellbeing/data/demo_wellbeing_repository.dart';
import '../../wellbeing/domain/wellbeing_data.dart';

part '../widgets/analytics_times_page_widgets.dart';

/// Figma 03.2 · Estadísticas · Tiempo y enfoque.
/// Datos de demostración aislados: no implica acceso al uso real del teléfono.
class EunoraAnalyticsTimesPage extends StatefulWidget {
  const EunoraAnalyticsTimesPage({
    super.key,
    required this.isDemo,
    required this.onTabSelected,
    this.onSelectSection,
    this.historyRepository,
  });

  final ValueChanged<String>? onSelectSection;
  final AnalyticsHistoryRepository? historyRepository;
  final bool isDemo;
  final ValueChanged<int> onTabSelected;

  @override
  State<EunoraAnalyticsTimesPage> createState() =>
      _EunoraAnalyticsTimesPageState();
}

class _EunoraAnalyticsTimesPageState extends State<EunoraAnalyticsTimesPage> {
  static const _asset = 'assets/images/analitica/';
  static const _ink = Color(0xFF102A31);
  static const _secondary = Color(0xFF667980);
  static const _teal = Color(0xFF176B66);
  static const _border = Color(0xFFD7E4E0);
  static const _blue = Color(0xFF87B8FF);
  static const _focus = Color(0xFF55B9A6);

  int _period = 1; // Figma comienza en «Esta semana».
  bool _excludeProductive = true;

  TextStyle _style(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = _ink,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
  );

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  void _selectPeriod(int period) {
    if (period == 3) {
      _notice('Seleccionar fechas: disponible más adelante.');
    } else {
      setState(() => _period = period);
    }
  }

  void _setExcludeProductive(bool value) =>
      setState(() => _excludeProductive = value);

  void _openProgress() {
    if (widget.onSelectSection != null) {
      widget.onSelectSection!('Progreso');
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsProgressPage(
          repository: widget.isDemo
              ? DemoProgressRepository()
              : EmptyProgressRepository(),
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );
  }

  bool get _showWeeklyDemo => widget.isDemo && _period == 1;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7FAF9),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // El fondo está ligado a la ventana, no al alto de la lista.
                IgnorePointer(
                  child: Opacity(
                    opacity: .20,
                    child: Image.asset(
                      '${_asset}resumen_fondo.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                // Misma cabecera compartida que Resumen; no se desplaza.
                Column(
                  children: [
                    EunoraAnalyticsSectionHeader(
                      title: 'Tiempo y enfoque',
                      subtitle: 'Mira qué tiempo te ayuda a avanzar.',
                      selectedTab: 'Tiempos',
                      keyPrefix: 'times_tab',
                      backKey: const ValueKey('times_back'),
                      backIconAsset: '${_asset}volver.svg',
                      onBack: () => Navigator.of(context).maybePop(),
                      onSelectTab: (tab) {
                        if (tab == 'Resumen') {
                          if (widget.onSelectSection != null) {
                            widget.onSelectSection!(tab);
                          } else {
                            Navigator.of(context).maybePop();
                          }
                        } else if (tab == 'Bienestar') {
                          if (widget.onSelectSection != null) {
                            widget.onSelectSection!(tab);
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EunoraAnalyticsWellbeingPage(
                                  repository: widget.isDemo
                                      ? DemoWellbeingRepository()
                                      : EmptyWellbeingRepository(),
                                  onTabSelected: widget.onTabSelected,
                                  onSelectSection: (nextTab) {
                                    if (nextTab == 'Tiempos') {
                                      Navigator.of(context).pop();
                                    } else if (nextTab == 'Resumen') {
                                      Navigator.of(context)
                                          .popUntil((route) => route.isFirst);
                                    } else if (nextTab == 'Progreso') {
                                      Navigator.of(context).pop();
                                      _openProgress();
                                    } else {
                                      _notice('$nextTab: pantalla pendiente.');
                                    }
                                  },
                                ),
                              ),
                            );
                          }
                        } else if (tab == 'Progreso') {
                          _openProgress();
                        } else {
                          _notice('$tab: pantalla pendiente.');
                        }
                      },
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: const ValueKey('times_scroll'),
                        physics: const ClampingScrollPhysics(),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                              child: _content(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 56,
            child: EunoraBottomNav(
              selectedIndex: 2,
              onDestinationSelected: widget.onTabSelected,
            ),
          ),
        ],
      ),
    ),
  );
}
