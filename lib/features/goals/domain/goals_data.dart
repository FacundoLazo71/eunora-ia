import 'package:flutter/foundation.dart';

enum GoalCategory { wellbeing, study, personal, work, other }

enum GoalDuration { thisWeek, thisMonth, date, noDate, continuous }

class GoalStep {
  const GoalStep({
    required this.id,
    required this.title,
    this.completed = false,
  });
  final String id;
  final String title;
  final bool completed;
  GoalStep copyWith({String? title, bool? completed}) => GoalStep(
    id: id,
    title: title ?? this.title,
    completed: completed ?? this.completed,
  );
}

class EunoraGoal {
  const EunoraGoal({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.steps,
    this.deadline,
    this.supportMessage,
  });
  final String id;
  final String title;
  final GoalCategory category;
  final GoalDuration duration;
  final List<GoalStep> steps;
  final DateTime? deadline;
  final String? supportMessage;
  int get completedSteps => steps.where((step) => step.completed).length;
  int get totalSteps => steps.length;
  double get completion => totalSteps == 0 ? 0 : completedSteps / totalSteps;
  bool get isContinuous => duration == GoalDuration.continuous;
  bool get isCompleted =>
      !isContinuous && totalSteps > 0 && completedSteps == totalSteps;
  EunoraGoal copyWith({
    String? title,
    GoalCategory? category,
    GoalDuration? duration,
    List<GoalStep>? steps,
    DateTime? deadline,
    String? supportMessage,
  }) => EunoraGoal(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    duration: duration ?? this.duration,
    steps: steps ?? this.steps,
    deadline: deadline ?? this.deadline,
    supportMessage: supportMessage ?? this.supportMessage,
  );
}

/// Contrato compartido entre Inicio, Enfoque y Analítica.
abstract class GoalsRepository extends ChangeNotifier {
  Future<List<EunoraGoal>> loadGoals();
  Future<EunoraGoal?> loadGoal(String id);
  Future<void> saveGoal(EunoraGoal goal);
  Future<void> deleteGoal(String id);
  Future<void> setTaskCompleted(String goalId, String stepId, bool completed);
}
