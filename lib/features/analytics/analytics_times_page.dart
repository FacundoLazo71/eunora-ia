import 'package:flutter/material.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'presentation/analytics_section_header.dart';
import 'analytics_wellbeing_page.dart';
import 'analytics_progress_page.dart';
import 'data/demo_progress_repository.dart';
import 'domain/progress_data.dart';
import 'data/demo_wellbeing_repository.dart';
import 'domain/wellbeing_data.dart';

/// Figma 03.2 · Estadísticas · Tiempo y enfoque.
/// Datos de demostración aislados: no implica acceso al uso real del teléfono.
class EunoraAnalyticsTimesPage extends StatefulWidget {
  const EunoraAnalyticsTimesPage({
    super.key,
    required this.isDemo,
    required this.onTabSelected,
    this.onSelectSection,
  });

  final ValueChanged<String>? onSelectSection;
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

  Widget _content() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _periods(),
      const SizedBox(height: 14),
      _filter(),
      const SizedBox(height: 11),
      if (_showWeeklyDemo) ...[
        _chartCard(),
        const SizedBox(height: 12),
        _banner(),
        const SizedBox(height: 10),
        _insights(),
        const SizedBox(height: 10),
        Text(
          'Tiempo por categoría',
          style: _style(11, weight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        _categories(),
      ] else
        _emptyPeriod(),
    ],
  );

  Widget _periods() => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Row(
      children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Material(
              color: _period == i
                  ? const Color(0xFF317C78)
                  : const Color(0xFFBFEDDD),
              child: InkWell(
                key: ValueKey('times_period_$i'),
                onTap: () {
                  if (i == 3) {
                    _notice('Seleccionar fechas: disponible más adelante.');
                  } else {
                    setState(() => _period = i);
                  }
                },
                child: SizedBox(
                  height: 32,
                  child: Center(
                    child: Text(
                      const [
                        'Hoy',
                        'Esta semana',
                        'Este mes',
                        'Personalizar',
                      ][i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(
                        9.4,
                        weight: FontWeight.w500,
                        color: _period == i ? Colors.white : _teal,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _filter() => Container(
    key: const ValueKey('times_filter'),
    constraints: const BoxConstraints(minHeight: 52),
    decoration: BoxDecoration(
      color: const Color(0xFFF0FBF8),
      border: Border.all(color: const Color(0xFF9ADAC8)),
      borderRadius: BorderRadius.circular(14),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Center(
            child: Image.asset(
              'assets/images/shared/resultado_check.png',
              width: 22,
              height: 22,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tiempo recreativo',
                style: _style(11, weight: FontWeight.w600),
              ),
              Text(
                _excludeProductive
                    ? 'Excluye apps productivas'
                    : 'Incluye todas las apps',
                style: _style(9, color: _secondary),
              ),
            ],
          ),
        ),
        TextButton(
          key: const ValueKey('times_filter_edit'),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (sheetContext) => SafeArea(
              child: SwitchListTile(
                title: const Text('Excluir aplicaciones productivas'),
                subtitle: const Text('Preferencia local de vista previa.'),
                value: _excludeProductive,
                onChanged: (v) {
                  setState(() => _excludeProductive = v);
                  Navigator.pop(sheetContext);
                },
              ),
            ),
          ),
          child: Text('Editar', style: _style(10, color: _teal)),
        ),
      ],
    ),
  );

  Widget _chartCard() => Container(
    key: const ValueKey('times_chart'),
    constraints: const BoxConstraints(minHeight: 162),
    padding: const EdgeInsets.fromLTRB(15, 9, 15, 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Pantalla recreativa vs. enfoque',
          style: _style(13, weight: FontWeight.w600),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 13,
          runSpacing: 3,
          children: [
            _legend(_blue, 'Recreativo', '14h 20m'),
            _legend(_focus, 'Enfoque', '6h 20m'),
          ],
        ),
        const SizedBox(height: 7),
        SizedBox(height: 88, child: _bars()),
      ],
    ),
  );

  Widget _legend(Color color, String label, String total) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CircleAvatar(radius: 4, backgroundColor: color),
      const SizedBox(width: 5),
      Text(label, style: _style(9, color: _secondary)),
      const SizedBox(width: 4),
      Text(total, style: _style(9, color: _secondary)),
    ],
  );

  Widget _bars() {
    const recreation = [28.0, 38, 30, 48, 58, 42, 36];
    const focus = [14.0, 22, 18, 30, 37, 25, 29];
    const days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    return Stack(
      children: [
        Positioned.fill(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              4,
              (_) => const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFE3EDEB),
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 68,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _bar(recreation[i].toDouble(), _blue),
                          const SizedBox(width: 3),
                          _bar(focus[i].toDouble(), _focus),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(days[i], style: _style(9, color: _secondary)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _bar(double height, Color color) => Container(
    width: 12,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(5),
    ),
  );

  Widget _banner() => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: SizedBox(
      height: 49,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            '${_asset}tiempos_banner.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: Color(0xFFDDF4EC)),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Pequeños cambios, grandes resultados.',
                style: _style(11, color: const Color(0xFF0D4547)),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _insights() => Row(
    children: [
      _insight(
        'insight_subida.png',
        const Color(0xFFD1F2E7),
        _teal,
        'Más tiempo de enfoque',
        '+40% esta semana',
      ),
      const SizedBox(width: 9),
      _insight(
        'insight_bajada.png',
        const Color(0xFFE1EEFF),
        const Color(0xFF3478B3),
        'Menos tiempo en redes',
        '-35% esta semana',
      ),
      const SizedBox(width: 9),
      _insight(
        'insight_equilibrio.png',
        const Color(0xFFEFE6FF),
        const Color(0xFF8B7ED8),
        'Uso más equilibrado',
        'Mejor distribución',
      ),
    ],
  );

  Widget _insight(
    String iconFile,
    Color bg,
    Color fg,
    String title,
    String subtitle,
  ) => Expanded(
    child: Container(
      constraints: const BoxConstraints(minHeight: 77),
      padding: const EdgeInsets.fromLTRB(4, 5, 4, 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: bg,
            // En Figma la flecha de «Menos tiempo en redes» se invierte
            // verticalmente. Solo invertimos el icono, no su fondo circular.
            child: Transform.flip(
              flipY: iconFile == 'insight_bajada.png',
              child: Image.asset(
                '$_asset$iconFile',
                width: 17,
                height: 17,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    Icon(Icons.trending_up, size: 17, color: fg),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: _style(10),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: _style(8, color: _secondary),
            maxLines: 2,
          ),
        ],
      ),
    ),
  );

  Widget _categories() {
    const rows = <(String, String, String, String, Color)>[
      ('Redes sociales', '6h 12m', '38%', 'cat_redes.png', Color(0xFFE996A6)),
      (
        'Entretenimiento',
        '4h 18m',
        '26%',
        'cat_entretenimiento.png',
        Color(0xFFEBC879),
      ),
      (
        'Productividad',
        '2h 36m',
        '16%',
        'cat_productividad.png',
        Color(0xFFA9C8F2),
      ),
      (
        'Comunicación',
        '1h 40m',
        '11%',
        'cat_comunicacion.png',
        Color(0xFF6CC1AE),
      ),
      ('Otros', '1h 26m', '9%', 'cat_otros.png', Color(0xFF667980)),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, color: _border),
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: ValueKey('times_category_$i'),
                onTap: () => _notice('Detalle de ${rows[i].$1}: próximamente.'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 23,
                        height: 23,
                        decoration: BoxDecoration(
                          color: rows[i].$5,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.all(3),
                        child: Image.asset(
                          '$_asset${rows[i].$4}',
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.category_outlined,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          rows[i].$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _style(11),
                        ),
                      ),
                      SizedBox(
                        width: 62,
                        child: Text(rows[i].$2, style: _style(10)),
                      ),
                      SizedBox(
                        width: 42,
                        child: Text(rows[i].$3, style: _style(10)),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: _secondary,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyPeriod() => Container(
    key: const ValueKey('times_empty'),
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
    child: Column(
      children: [
        const Icon(Icons.bar_chart_outlined, size: 42, color: _secondary),
        const SizedBox(height: 12),
        Text(
          widget.isDemo
              ? 'Sin datos de demostración para este período.'
              : 'Aún no hay datos de tiempo y enfoque.',
          textAlign: TextAlign.center,
          style: _style(12, color: _secondary),
        ),
      ],
    ),
  );
}
