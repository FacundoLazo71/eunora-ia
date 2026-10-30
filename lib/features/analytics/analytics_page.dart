import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../shared/widgets/eunora_bottom_nav.dart';
import 'domain/analytics_repository.dart';
import 'domain/analytics_summary.dart';
import 'analytics_times_page.dart';

/// Pantalla Figma 03.1 · Estadísticas · Resumen (360 × 800 de referencia).
/// El tamaño del contenido determina el scroll: sin alturas vacías ni fondos
/// que se estiren al expandirse tarjetas o textos accesibles.
class EunoraAnalyticsPage extends StatefulWidget {
  const EunoraAnalyticsPage({
    super.key,
    required this.repository,
    required this.onTabSelected,
  });

  final AnalyticsRepository repository;
  final ValueChanged<int> onTabSelected;

  @override
  State<EunoraAnalyticsPage> createState() => _EunoraAnalyticsPageState();
}

class _EunoraAnalyticsPageState extends State<EunoraAnalyticsPage> {
  static const _bg = Color(0xFFF7FAF9);
  static const _ink = Color(0xFF102A31);
  static const _muted = Color(0xFF667980);
  static const _teal = Color(0xFF176B66);
  static const _border = Color(0xFFE4E9F0);
  static const _assets = 'assets/images/analitica/';

  AnalyticsSummary? _summary;
  bool _loading = true;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant EunoraAnalyticsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final summary = await widget.repository.loadSummary();
      if (!mounted || request != _request) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  void _openTimes() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsTimesPage(
          isDemo: _summary?.isDemo ?? false,
          onTabSelected: (index) {
            Navigator.of(context).pop();
            widget.onTabSelected(index);
          },
        ),
      ),
    );
  }

  void _comingSoon(String screen) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$screen: disponible en una próxima pantalla.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: _bg),
                  // A diferencia de Positioned.fill dentro de una lista, el
                  // fondo depende SOLO del viewport, no del alto del contenido.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: .20,
                        child: Image.asset(
                          '${_assets}resumen_fondo.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    key: const ValueKey('analytics_scroll'),
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: _content(compact: constraints.maxHeight < 760),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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

  Widget _content({required bool compact}) {
    final summary = _summary;
    return Padding(
      // En pantallas compactas eliminamos huecos decorativos: el scroll solo
      // aparece si el contenido real excede el área visible.
      padding: EdgeInsets.fromLTRB(16, compact ? 16 : 24, 16, compact ? 0 : 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(summary?.isDemo ?? false),
          SizedBox(height: compact ? 12 : 15),
          _tabs(),
          SizedBox(height: compact ? 13 : 17),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator(color: _teal)),
            )
          else if (_failed)
            _messageState('No pudimos cargar tu progreso.', 'Reintentar', _load)
          else if (summary == null || !summary.hasData)
            _messageState(
              'Aún no hay estadísticas disponibles. Cuando se integren tus '
                  'datos de uso y enfoque, podrás ver tu progreso aquí.',
              'Actualizar',
              _load,
            )
          else ...[
            _hero(summary.isDemo),
            const SizedBox(height: 8),
            _metrics(summary),
            if (summary.patterns.isNotEmpty) ...[
              SizedBox(height: compact ? 12 : 14),
              _patternsHeading(),
              SizedBox(height: compact ? 8 : 9),
              for (var i = 0; i < summary.patterns.length; i++) ...[
                _patternCard(summary.patterns[i]),
                if (i != summary.patterns.length - 1)
                  SizedBox(height: compact ? 8 : 10),
              ],
            ],
            if (summary.recreationalChange != null ||
                summary.focusChange != null ||
                summary.bestDay != null) ...[
              SizedBox(height: compact ? 14 : 24),
              _comparison(summary),
            ],
          ],
        ],
      ),
    );
  }

  Widget _header(bool demo) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 31,
        height: 36,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('analytics_back'),
            onTap: () => widget.onTabSelected(0),
            borderRadius: BorderRadius.circular(12),
            child: Align(
              alignment: Alignment.topLeft,
              child: SvgPicture.asset(
                '${_assets}volver.svg',
                width: 22,
                height: 22,
                placeholderBuilder: (_) =>
                    const Icon(Icons.arrow_back, size: 22, color: _ink),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tu progreso',
                    style: _style(16, FontWeight.w600),
                  ),
                ),
                if (demo)
                  const Text(
                    'Demo',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 9,
                      color: _muted,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Una mirada amable a tu semana.',
              style: _style(11, FontWeight.w400, color: _muted),
              softWrap: true,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _tabs() => Row(
    children: [
      for (final tab in ['Resumen', 'Tiempos', 'Bienestar', 'Progreso']) ...[
        if (tab != 'Resumen') const SizedBox(width: 6),
        Expanded(
          child: Material(
            color: tab == 'Resumen' ? const Color(0xFF0D4547) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: tab == 'Resumen' ? const Color(0xFF102A31) : _border,
              ),
            ),
            child: InkWell(
              key: ValueKey('analytics_tab_${tab.toLowerCase()}'),
              borderRadius: BorderRadius.circular(16),
              onTap: tab == 'Resumen'
                  ? null
                  : tab == 'Tiempos'
                  ? _openTimes
                  : () => _comingSoon(tab),
              child: SizedBox(
                height: 32,
                child: Center(
                  child: Text(
                    tab,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style(
                      10,
                      FontWeight.w500,
                      color: tab == 'Resumen' ? Colors.white : _muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );

  Widget _hero(bool demo) => Container(
    key: const ValueKey('analytics_hero'),
    constraints: const BoxConstraints(minHeight: 88),
    padding: const EdgeInsets.fromLTRB(15, 8, 18, 8),
    decoration: BoxDecoration(
      color: const Color(0xFFF0FBF8),
      border: Border.all(color: const Color(0xFF9ADAC8)),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                demo ? 'Vas por buen camino' : 'Tu progreso semanal',
                style: _style(14, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              Text(
                demo
                    ? 'Has mantenido un equilibrio entre tus objetivos, tu foco y tu bienestar.'
                    : 'Consulta aquí la evolución de tus objetivos, tu foco y tu bienestar.',
                style: _style(10, FontWeight.w400, color: _muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 9),
        Image.asset(
          '${_assets}hojas.png',
          width: 52,
          height: 72,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox(width: 52),
        ),
      ],
    ),
  );

  Widget _metrics(AnalyticsSummary data) => IntrinsicHeight(
    child: Row(
      children: [
        Expanded(
          child: _metricCard(
            icon: 'objetivos.png',
            tone: const Color(0xFFFFF0D4),
            value: '${data.goalsCompleted ?? '—'}',
            label: 'Objetivos cumplidos',
            detail: '${data.goalsThisWeek ?? '—'} esta semana',
            valueFontSize: 24,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _metricCard(
            icon: 'tiempo.png',
            tone: const Color(0xFFE7F0FC),
            value: data.focusTotal ?? '—',
            label: 'Tiempo de enfoque',
            detail: data.focusThisWeek ?? '—',
            valueFontSize: 16,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _metricCard(
            icon: 'loto.png',
            tone: const Color(0xFFEEE8FF),
            value: data.wellbeingStatus ?? '—',
            label: 'Bienestar general',
            detail: data.wellbeingDetail ?? '—',
            valueFontSize: 15,
          ),
        ),
      ],
    ),
  );

  Widget _metricCard({
    required String icon,
    required Color tone,
    required String value,
    required String label,
    required String detail,
    required double valueFontSize,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 125),
    padding: const EdgeInsets.fromLTRB(6, 5, 5, 7),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 41,
          height: 41,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          child: Image.asset(
            '$_assets$icon',
            width: 29,
            height: 29,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 3,
          softWrap: true,
          style: _style(valueFontSize, FontWeight.w600, color: Colors.black),
        ),
        Text(label, style: _style(10, FontWeight.w500)),
        const SizedBox(height: 2),
        Text(detail, style: _style(9, FontWeight.w400, color: _muted)),
      ],
    ),
  );

  Widget _patternsHeading() => Row(
    children: [
      Expanded(
        child: Text(
          'Patrones que te ayudan',
          style: _style(14, FontWeight.w600),
        ),
      ),
      TextButton(
        key: const ValueKey('analytics_patterns_all'),
        onPressed: () => _comingSoon('Ver todos los patrones'),
        style: TextButton.styleFrom(
          foregroundColor: _teal,
          minimumSize: const Size(58, 30),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          'Ver todos',
          style: _style(10, FontWeight.w500, color: _teal),
        ),
      ),
    ],
  );

  Widget _patternCard(AnalyticsPattern pattern) => Container(
    key: ValueKey('analytics_pattern_${pattern.id}'),
    constraints: const BoxConstraints(minHeight: 56),
    padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border),
    ),
    child: Row(
      children: [
        // El círculo pastel pertenece a Flutter. El PNG contiene SOLO el
        // símbolo original de Figma (fondo alfa/transparente).
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: switch (pattern.id) {
              'best-focus-hours' => const Color(0xFFFFF0D4),
              'rest' => const Color(0xFFE7F0FC),
              'mood' => const Color(0xFFFCEAF5),
              _ => const Color(0xFFF0FBF8),
            },
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Image.asset(
            pattern.iconAsset,
            key: ValueKey('analytics_pattern_icon_${pattern.id}'),
            width: 22,
            height: 22,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(
              Icons.broken_image_outlined,
              size: 20,
              color: _muted,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pattern.title, style: _style(11, FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                pattern.description,
                style: _style(9, FontWeight.w400, color: _muted),
                softWrap: true,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _comparison(AnalyticsSummary data) => Container(
    key: const ValueKey('analytics_comparison'),
    constraints: const BoxConstraints(minHeight: 95),
    padding: const EdgeInsets.fromLTRB(15, 7, 12, 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .94),
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comparado con la semana anterior',
          style: _style(9, FontWeight.w500, color: _muted),
        ),
        const SizedBox(height: 7),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _comparisonValue(
                data.recreationalChange ?? '—',
                'Tiempo recreativo',
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: _comparisonValue(
                data.focusChange ?? '—',
                'Tiempo de enfoque',
              ),
            ),
            const SizedBox(width: 5),
            Expanded(child: _comparisonValue(data.bestDay ?? '—', 'Mejor día')),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              '${_assets}check.svg',
              width: 10,
              height: 10,
              placeholderBuilder: (_) =>
                  const Icon(Icons.check_circle, color: _teal, size: 10),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'Apps productivas no cuentan como tiempo recreativo.',
                style: _style(8, FontWeight.w400, color: _muted),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _comparisonValue(String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(value, style: _style(18, FontWeight.bold, color: _teal)),
      const SizedBox(height: 1),
      Text(label, style: _style(9, FontWeight.w400, color: _muted)),
    ],
  );

  Widget _messageState(String message, String action, VoidCallback callback) =>
      Container(
        key: const ValueKey('analytics_empty_state'),
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: _style(12, FontWeight.w400, color: _muted),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: callback, child: Text(action)),
          ],
        ),
      );

  static TextStyle _style(
    double size,
    FontWeight weight, {
    Color color = _ink,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    height: 1.16,
    color: color,
  );
}
