import '../domain/progress_data.dart';
import '../../../core/demo/demo_personas.dart';

/// Ejemplo visual de Figma, con cifras y textos SIMULADOS.
/// No representa registros del teléfono, el backend o el usuario real.
class DemoProgressRepository implements ProgressRepository {
  DemoProgressRepository({this.persona});
  final DemoPersona? persona;
  @override
  Future<ProgressOverview> loadOverview() async => persona != null
      ? ProgressOverview(
          interventionsTaken: persona!.interventionsCompleted,
          pausesTaken: persona!.interventionsCompleted,
          helpfulInterventions: persona!.interventionsCompleted,
          messages: persona!.messages,
          suggestions: [persona!.suggestion],
        )
      : const ProgressOverview(
    goalsCompletedThisWeek: 1,
    goalsPlannedThisWeek: 4,
    habitsCompletedToday: 1,
    habitsPlannedToday: 3,
    interventionsTaken: 2,
    pausesTaken: 2,
    helpfulInterventions: 2,
    goals: [
      ProgressGoal(
        id: 'mental-health',
        title: 'Cuidar mi salud mental',
        category: 'Cuidado personal',
        completedTasks: 2,
        totalTasks: 3,
        kind: ProgressGoalKind.wellbeing,
      ),
      ProgressGoal(
        id: 'project-work',
        title: 'Trabajo proyecto',
        category: 'Estudio',
        completedTasks: 3,
        totalTasks: 4,
        kind: ProgressGoalKind.study,
      ),
    ],
    messages: ['Estoy construyendo la vida que quiero paso a paso.'],
    suggestions: [
      'Cuando meditas antes de comenzar, sueles avanzar en más objetivos. '
          'Tómate unos minutos para ti y empieza a tu ritmo.',
    ],
  );
}
