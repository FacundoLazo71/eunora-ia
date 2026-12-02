import '../../goals/domain/goals_data.dart';
import '../../../core/demo/ai_mockup.dart';
import '../../wellbeing/data/mood_energy_store.dart';
import 'package:flutter/material.dart' show DateUtils;
import '../../../core/demo/demo_personas.dart';
import '../../home/domain/home_dashboard.dart';
import '../domain/focus_preparation.dart';
import '../domain/focus_preparation_repository.dart';

/// Demo de preparación de enfoque. Las tareas del proyecto proceden del mismo
/// repositorio de Objetivos, para que sus títulos e IDs no se dupliquen.
class DemoFocusPreparationRepository implements FocusPreparationRepository {
  DemoFocusPreparationRepository({this.goalsRepository, this.persona, this.moodEnergyStore});
  final GoalsRepository? goalsRepository;
  final DemoPersona? persona;
  final MoodEnergyStore? moodEnergyStore;

  String? _goalIdFor(String? activityId) {
    for (final item in persona?.schedule ?? const <DemoAgendaSeed>[]) {
      if (item.id == activityId) return item.goalId;
    }
    return activityId;
  }
  final Map<String, String> _messages = {};

  String _key(AgendaActivity? activity) => activity?.id ?? '__free__';

  @override
  Future<FocusPreparation> load({AgendaActivity? activity}) async {
    final isProject = activity?.id == 'demo-proyecto';
    final goal = activity == null
        ? null
        : await goalsRepository?.loadGoal(_goalIdFor(activity.id) ?? activity.id);
    final steps = goal != null
        ? [
            for (final step in goal.steps)
              FocusStep(id: step.id, title: step.title),
          ]
        : goalsRepository != null
        ? const <FocusStep>[]
        : isProject
        ? const [
            FocusStep(id: 'paso-borrador', title: 'Revisar el borrador'),
            FocusStep(id: 'paso-documento', title: 'Completar el documento'),
            FocusStep(
              id: 'paso-presentacion',
              title: 'Preparar la presentación',
            ),
            FocusStep(id: 'paso-revision', title: 'Enviar a revisión'),
          ]
        : const <FocusStep>[];
    final latest = moodEnergyStore?.latest;
    final today = moodEnergyStore?.calendarNow ?? DateTime.now();
    final historyEnergy = persona?.dailyEnergy ?? const <int>[];
    final energy = latest != null && DateUtils.isSameDay(
      moodEnergyStore!.localTime(latest.recordedAt), today)
        ? latest.energy : historyEnergy.isEmpty ? null : historyEnergy.last;
    final lowSleep = persona != null && identical(AiMockup.persona, persona) &&
        AiMockup.sleepBelowUsual;
    final needsRest = lowSleep || (energy != null && energy <= 2);
    final interruptions = _interruptionPattern(activity);
    final shorter = !needsRest && (energy == 3 || interruptions);
    final focus = needsRest || shorter ? 25 : 30;
    final rest = needsRest ? 10 : shorter ? 5 : 10;
    final contextExplanation = needsRest
        ? (lowSleep
            ? 'Dormiste menos de lo habitual. Prueba bloques cortos y más descanso.'
            : 'Hoy tienes poca energía. Prueba bloques cortos y más descanso.')
        : shorter
            ? 'Tu energía es moderada. Un bloque corto puede ayudarte a mantener el foco.'
            : 'Alterna enfoque y descanso para prevenir distracciones.';
    final explanation = !interruptions ? contextExplanation :
        'En sesiones similares tuviste más interrupciones en bloques largos. '
        '${needsRest ? (lowSleep ? 'Dormiste menos de lo habitual.' : 'Hoy tienes poca energía.') : 'Prueba un bloque corto.'}';
    return FocusPreparation(
      activity: activity,
      suggestedFocusMinutes: focus,
      suggestedBreakMinutes: rest,
      suggestionExplanation: explanation,
      suggestionSource: !interruptions ? null : 'demo_history',
      preferQuietNotifications: true,
      steps: steps,
      personalMessage:
          _messages[_key(activity)] ??
          goal?.supportMessage ??
          (isProject
              ? 'Quiero avanzar un poco y sentirme más tranquilo después.'
              : null),
    );
  }

  // Fictional session samples from the prepared profiles. Each pair contains
  // the planned session duration and the recorded interruption count.
  // Compare only sessions of the same kind; free focus uses the profile's
  // primary focus history. No fabricated evidence for new accounts.
  bool _interruptionPattern(AgendaActivity? activity) {
    final category = identical(persona, DemoPersona.tania)
        ? AgendaCategory.other : AgendaCategory.study;
    if (activity != null && activity.category != category) return false;
    final List<(int, int)> samples;
    if (identical(persona, DemoPersona.tania)) {
      samples = const [(25, 0), (25, 1), (45, 3), (45, 4)];
    } else if (identical(persona, DemoPersona.sebastian)) {
      samples = const [(25, 1), (25, 0), (45, 3), (45, 3)];
    } else if (identical(persona, DemoPersona.facundo)) {
      samples = const [(25, 1), (25, 1), (45, 1), (45, 2)];
    } else {
      return false;
    }
    final short = samples.where((s) => s.$1 <= 30).toList();
    final long = samples.where((s) => s.$1 >= 40).toList();
    if (short.length < 2 || long.length < 2) return false;
    final shortMean = short.fold<int>(0, (sum, s) => sum + s.$2) / short.length;
    final longMean = long.fold<int>(0, (sum, s) => sum + s.$2) / long.length;
    return longMean - shortMean >= 1;
  }

  @override
  Future<void> saveMessage({
    AgendaActivity? activity,
    required String message,
  }) async {
    _messages[_key(activity)] = message;
  }
}

class EmptyFocusPreparationRepository implements FocusPreparationRepository {
  @override
  Future<FocusPreparation> load({AgendaActivity? activity}) async =>
      FocusPreparation(
        activity: activity,
        steps: const [],
        suggestedFocusMinutes: 30,
        suggestedBreakMinutes: 10,
      );

  @override
  Future<void> saveMessage({
    AgendaActivity? activity,
    required String message,
  }) async {}
}
