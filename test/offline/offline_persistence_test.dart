import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:eunora/app/app_dependencies.dart';
import 'package:eunora/features/agenda/data/agenda_session_store.dart';
import 'package:eunora/features/agenda/domain/agenda_item.dart';
import 'package:eunora/features/focus/data/in_memory_focus_task_completion_store.dart';
import 'package:eunora/features/goals/data/shared_goals_repository.dart';
import 'package:eunora/features/goals/domain/goals_data.dart';
import 'package:eunora/features/habits/data/demo_habit_repository.dart';
import 'package:eunora/features/intentions/data/in_memory_intention_repository.dart';
import 'package:eunora/features/intentions/domain/intention_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('offline bootstrap never creates a backend client', () async {
    final dependencies = AppDependencies.forEnvironment();
    expect(dependencies.api, isNull);
    expect(dependencies.focusSessions, isNull);
    expect(dependencies.pauseExecutions, isNull);
    expect(dependencies.usageCapture, isNull);
    expect(dependencies.agendaStore.usesServerData, isFalse);
  });

  // This demo has session-local repositories, not an offline disk database.
  // Check that changes are readable within the session and isolated from fresh instances.
  test('intention is retained in its local session only', () async {
    final first = InMemoryIntentionRepository();
    await first.saveSelection(
      const IntentionSelection(
        categoryId: 'enfoque',
        title: 'Estudiar con más calma y atención',
      ),
    );
    final restored = await first.loadSelection();
    expect(restored?.categoryId, 'enfoque');
    expect(restored?.title, 'Estudiar con más calma y atención');
    expect(await InMemoryIntentionRepository().loadSelection(), isNull);
  });

  test('agenda additions and completion remain in their local session', () async {
    final first = AgendaSessionStore(seedDemo: false);
    addTearDown(first.dispose);
    await first.add(const AgendaItem(
      id: 'offline-activity-1',
      title: 'Reunión',
      subtitle: 'Trabajo',
      kind: AgendaActivityKind.work,
    ));
    await first.toggleCompleted('offline-activity-1');
    expect(first.items.length, 1);
    expect(first.items.single.title, 'Reunión');
    expect(first.items.single.completed, isTrue);
    final second = AgendaSessionStore(seedDemo: false);
    addTearDown(second.dispose);
    expect(second.items, isEmpty);
  });

  test('habit changes remain isolated within the local repository', () async {
    final first = DemoHabitRepository();
    final original = (await first.loadHabits()).first;
    await first.setActive(habitId: original.id, active: false);
    final restored = (await first.loadHabits())
        .firstWhere((habit) => habit.id == original.id);
    expect(restored.active, isFalse);
    final next = DemoHabitRepository();
    expect((await next.loadHabits()).firstWhere((habit) => habit.id == original.id).active, isTrue);
  });

  test('goals and focus share task state within the local session', () async {
    final firstTasks = InMemoryFocusTaskCompletionStore();
    final first = SharedGoalsRepository(
      taskCompletionStore: firstTasks,
      seedDemo: true,
    );
    final goal = EunoraGoal(
      id: 'goal-offline',
      title: 'Mi objetivo',
      category: GoalCategory.study,
      duration: GoalDuration.thisWeek,
      steps: const [GoalStep(id: 'step-1', title: 'Terminar ejercicio')],
    );
    await first.saveGoal(goal);
    await first.setTaskCompleted('goal-offline', 'step-1', true);

    final restoredTasks = InMemoryFocusTaskCompletionStore();
    final restoredRepo = SharedGoalsRepository(
      taskCompletionStore: restoredTasks,
      seedDemo: true,
    );
    final restored = await first.loadGoal('goal-offline');
    expect(restored?.title, 'Mi objetivo');
    expect(restored?.steps.single.completed, isTrue);
    expect(firstTasks.isCompleted('goal-offline', 'step-1'), isTrue);
    expect(await restoredRepo.loadGoal('goal-offline'), isNull);
    expect(restoredTasks.isCompleted('goal-offline', 'step-1'), isFalse);
  });
}
