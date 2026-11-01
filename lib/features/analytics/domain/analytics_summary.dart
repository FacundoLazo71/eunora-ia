/// Datos presentados por la primera pantalla de Analítica (03.1).
/// Ninguna cifra se infiere ni inventa desde el widget.
class AnalyticsPattern {
  const AnalyticsPattern({
    required this.id,
    required this.title,
    required this.description,
    required this.iconAsset,
  });

  final String id;
  final String title;
  final String description;
  final String iconAsset;
}

class AnalyticsSummary {
  const AnalyticsSummary({
    required this.isDemo,
    required this.goalsCompleted,
    required this.goalsThisWeek,
    required this.focusTotal,
    required this.focusThisWeek,
    required this.wellbeingStatus,
    required this.wellbeingDetail,
    required this.patterns,
    required this.recreationalChange,
    required this.focusChange,
    required this.bestDay,
  });

  final bool isDemo;
  final int? goalsCompleted;
  final int? goalsThisWeek;
  final String? focusTotal;
  final String? focusThisWeek;
  final String? wellbeingStatus;
  final String? wellbeingDetail;
  final List<AnalyticsPattern> patterns;
  final String? recreationalChange;
  final String? focusChange;
  final String? bestDay;

  bool get hasData =>
      goalsCompleted != null ||
      focusTotal != null ||
      wellbeingStatus != null ||
      patterns.isNotEmpty ||
      recreationalChange != null ||
      focusChange != null ||
      bestDay != null;

  static const empty = AnalyticsSummary(
    isDemo: false,
    goalsCompleted: null,
    goalsThisWeek: null,
    focusTotal: null,
    focusThisWeek: null,
    wellbeingStatus: null,
    wellbeingDetail: null,
    patterns: [],
    recreationalChange: null,
    focusChange: null,
    bestDay: null,
  );
}
