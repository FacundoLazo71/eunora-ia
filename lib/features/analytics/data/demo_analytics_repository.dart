import '../domain/analytics_repository.dart';
import '../../../core/demo/demo_story.dart';
import '../../../core/demo/demo_personas.dart';
import '../domain/analytics_summary.dart';

/// Valores exclusivamente de demostración: reproducen el ejemplo de Figma 03.1.
/// No son estadísticas obtenidas del teléfono, el backend ni una persona real.
class DemoAnalyticsRepository implements AnalyticsRepository {
  DemoAnalyticsRepository({this.persona});
  final DemoPersona? persona;
  @override
  Future<AnalyticsSummary> loadSummary() async =>
      persona?.createAnalytics() ?? const AnalyticsSummary(
    isDemo: true,
    goalsCompleted: DemoStory.goalsCompleted,
    goalsThisWeek: 1,
    focusTotal: DemoStory.totalFocus,
    focusThisWeek: DemoStory.focusThisWeek,
    wellbeingStatus: 'En equilibrio',
    wellbeingDetail: 'Ánimo positivo · descanso regular',
    patterns: [
      AnalyticsPattern(
        id: 'best-focus-hours',
        title: 'Horario de mayor foco',
        description: 'Tu concentración es mayor entre las 09:00 y 11:00',
        iconAsset: 'assets/icons/decorative/star.png',
      ),
      AnalyticsPattern(
        id: 'rest',
        title: 'Descansas mejor cuando cierras las pantallas',
        description: '+20% de foco al día siguiente',
        iconAsset: 'assets/icons/decorative/moon.png',
      ),
      AnalyticsPattern(
        id: 'mood',
        title: 'Ánimo registrado',
        description:
            'Tu ánimo positivo apareció con mayor frecuencia los días '
            'que cumpliste tus objetivos',
        iconAsset: 'assets/icons/decorative/heart.png',
      ),
    ],
    usageChange: '-28%',
    usageKind: AnalyticsUsageKind.recreational,
    comparisonKind: AnalyticsComparisonKind.previousWeek,
    focusChange: '+40%',
    bestDay: 'Vie',
  );
}

/// Alternativa explícita para entornos sin analíticas: nunca muestra cifras demo.
class EmptyAnalyticsRepository implements AnalyticsRepository {
  @override
  Future<AnalyticsSummary> loadSummary() async => AnalyticsSummary.empty;
}
