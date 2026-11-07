import '../../features/focus/domain/focus_preparation.dart';
import '../../features/focus/domain/focus_preparation_repository.dart';
import '../../features/focus/domain/focus_task_completion_store.dart';
import '../../features/goals/domain/goals_data.dart';
import '../../features/home/domain/home_dashboard.dart';
import 'api_client.dart';
import 'local_content.dart';

class ApiFocusPreparationRepository implements FocusPreparationRepository {
  ApiFocusPreparationRepository(this.api, this.local, this.goals, this.tasks);
  final ApiClient api;
  final LocalContent local;
  final GoalsRepository goals;
  final FocusTaskCompletionStore tasks;

  @override
  Future<FocusPreparation> load({AgendaActivity? activity}) async {
    EunoraGoal? goal;
    if (activity != null) {
      final row =
          await api.request('GET', 'agenda/items/${activity.id}') as Json;
      final label = await local.read(
        'agenda',
        row['client_agenda_item_id'] as String,
      );
      // Resolve real task ownership, including agenda rows from other clients.
      final taskId = row['goal_task_id'] as String?;
      if (taskId != null) {
        for (final candidate in await goals.loadGoals()) {
          if (candidate.steps.any((s) => s.id == taskId)) {
            goal = candidate;
            break;
          }
        }
      } else if (label['goal_id'] != null) {
        goal = await goals.loadGoal(label['goal_id'] as String);
      }
    }
    final steps = <FocusStep>[];
    for (final step in goal?.steps ?? <GoalStep>[]) {
      tasks.setCompleted(activity!.id, step.id, step.completed);
      steps.add(FocusStep(id: step.id, title: step.title));
    }
    final message = await local.read('focus_messages', activity?.id ?? 'free');
    return FocusPreparation(
      activity: activity,
      goalId: goal?.id,
      steps: steps,
      suggestedFocusMinutes: 30,
      suggestedBreakMinutes: 10,
      personalMessage: message['text'] as String? ?? goal?.supportMessage,
    );
  }

  @override
  Future<void> saveMessage({
    AgendaActivity? activity,
    required String message,
  }) =>
      local.write('focus_messages', activity?.id ?? 'free', {'text': message});
}
