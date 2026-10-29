import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eunora/features/focus/domain/focus_preparation.dart';
import 'package:eunora/features/focus/domain/focus_session_plan.dart';
import 'package:eunora/features/focus/domain/focus_session_progress.dart';
import 'package:eunora/features/focus/focus_result_page.dart';
import 'package:eunora/features/focus/focus_timer_page.dart';
import 'package:eunora/features/home/domain/home_dashboard.dart';

void main() {
  FocusSessionProgress example() {
    final plan = FocusSessionPlan(
      preparation: FocusPreparation(
        activity: AgendaActivity(
          id: 'ejemplo',
          startsAt: DateTime(2026, 10, 27, 9),
          title: 'Trabajo proyecto',
          category: AgendaCategory.study,
          completed: false,
        ),
        steps: const [
          FocusStep(id: 'p1', title: 'Revisar el borrador'),
          FocusStep(id: 'p2', title: 'Completar el documento'),
          FocusStep(id: 'p3', title: 'Preparar la presentación'),
          FocusStep(id: 'p4', title: 'Enviar a revisión'),
        ],
        suggestedFocusMinutes: 30,
        suggestedBreakMinutes: 10,
      ),
      focusMinutes: 30,
      breakMinutes: 10,
      quietNotificationsRequested: false,
    );
    return FocusSessionProgress(plan);
  }

  void viewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  test('Cuenta solo bloques terminados y acumula tiempo real local', () {
    final progress = example();
    progress.recordFocusBlock(
      elapsed: const Duration(minutes: 30),
      completed: true,
    );
    progress.recordFocusBlock(
      elapsed: const Duration(minutes: 12),
      completed: false,
    );
    expect(progress.completedBlocks, 1);
    expect(progress.focusMinutes, 42);
    expect(progress.stepPercentage, 0);
    progress.toggleStep('p1');
    progress.toggleStep('p2');
    expect(progress.completedSteps, 2);
    expect(progress.stepPercentage, 50);
    expect(progress.currentStepId, 'p3');
    progress.toggleStep('p2');
    expect(progress.completedSteps, 1);
  });

  test('El resumen suma tres bloques completos sin contar los descansos', () {
    final progress = example();
    for (var block = 0; block < 3; block++) {
      progress.recordFocusBlock(
        elapsed: const Duration(minutes: 30),
        completed: true,
      );
    }
    expect(progress.completedBlocks, 3);
    expect(progress.focusMinutes, 90);
    expect(progress.focusDuration, const Duration(minutes: 90));
    // Los descansos no se suman: recordFocusBlock registra solo enfoque.
  });

  testWidgets('02.5 muestra estadísticas y permite marcar tareas', (
    tester,
  ) async {
    viewport(tester);
    final progress = example();
    progress.recordFocusBlock(
      elapsed: const Duration(minutes: 30),
      completed: true,
    );
    progress.recordFocusBlock(
      elapsed: const Duration(minutes: 30),
      completed: true,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraFocusResultPage(progress: progress, onContinue: (_) {}),
      ),
    );
    await tester.pump();
    expect(find.text('Sesión finalizada'), findsOneWidget);
    expect(find.text('Trabajo proyecto'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('0 de 4 tareas'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('result_step_p1')));
    await tester.pump();
    expect(find.text('1 de 4 tareas'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('result_step_p2')));
    await tester.pump();
    expect(find.text('2 de 4 tareas'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('result_step_p1')));
    await tester.pump();
    expect(find.text('1 de 4 tareas'), findsOneWidget);
  });

  testWidgets('Botones permiten continuar o terminar en Enfoque', (
    tester,
  ) async {
    viewport(tester);
    final progress = example();
    var continued = 0;
    int? destination;
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraFocusResultPage(
          progress: progress,
          onContinue: (_) => continued++,
          onTabSelected: (tab) => destination = tab,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('result_continue')));
    expect(continued, 1);
    await tester.tap(find.byKey(const ValueKey('result_finish')));
    await tester.pump();
    expect(destination, 1);
  });

  test('Las tareas pendientes aparecen antes que las realizadas', () {
    final progress = example();
    progress.toggleStep('p1');
    progress.toggleStep('p2');

    expect(progress.completedSteps, 2);
    expect(progress.currentStepId, 'p3');
    expect(progress.currentStepTitle, 'Preparar la presentación');
    expect(progress.pendingSteps.map((step) => step.id), ['p3', 'p4']);
    expect(progress.completedStepList.map((step) => step.id), ['p1', 'p2']);
    expect(progress.orderedSteps.map((step) => step.id), [
      'p3',
      'p4',
      'p1',
      'p2',
    ]);

    // Desmarcar en el resultado debe devolver la tarea a pendientes.
    progress.toggleStep('p1');
    expect(progress.currentStepId, 'p1');
    expect(progress.orderedSteps.map((step) => step.id), [
      'p1',
      'p3',
      'p4',
      'p2',
    ]);
  });

  testWidgets('Al continuar desde el resumen se priorizan tareas pendientes', (
    tester,
  ) async {
    viewport(tester);
    final progress = example();
    progress.recordFocusBlock(
      elapsed: const Duration(minutes: 30),
      completed: true,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraFocusResultPage(
          progress: progress,
          onContinue: (resultContext) {
            Navigator.of(resultContext).pushReplacement<void, void>(
              MaterialPageRoute(
                builder: (_) => EunoraFocusTimerPage(
                  plan: progress.plan,
                  progress: progress,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('result_step_p1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('result_step_p2')));
    await tester.pump();
    expect(find.text('2 de 4 tareas'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('result_continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Enfoque en curso'), findsOneWidget);
    expect(find.text('Preparar la presentación'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('focus_tasks_toggle')));
    await tester.pump();

    // Se muestran primero pendientes, luego completadas tachadas.
    expect(find.text('1. Preparar la presentación'), findsOneWidget);
    expect(find.text('2. Enviar a revisión'), findsOneWidget);
    // La primera pendiente aparece al abrir la lista.
    final pending = tester.widget<Text>(
      find.byKey(const ValueKey('focus_task_p3')),
    );
    expect(pending.style?.decoration, isNull);

    // Las completadas quedan al final y ListView.builder las crea al bajar.
    final doneFinder = find.byKey(const ValueKey('focus_task_p1'));
    final taskList = find.byType(ListView).last;
    for (
      var attempt = 0;
      attempt < 12 && doneFinder.evaluate().isEmpty;
      attempt++
    ) {
      await tester.drag(taskList, const Offset(0, -45));
      await tester.pump();
    }
    expect(doneFinder, findsOneWidget);
    final done = tester.widget<Text>(doneFinder);
    expect(done.style?.decoration, TextDecoration.lineThrough);
    expect(progress.completedBlocks, 1);
    expect(progress.focusMinutes, 30);
  });

  testWidgets('Si todas las tareas están realizadas, el reloj lo informa', (
    tester,
  ) async {
    viewport(tester);
    final progress = example();
    for (final step in progress.plan.steps) {
      progress.toggleStep(step.id);
    }
    await tester.pumpWidget(
      MaterialApp(
        home: EunoraFocusTimerPage(plan: progress.plan, progress: progress),
      ),
    );
    await tester.pump();
    expect(find.text('Todas las tareas completadas'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('focus_tasks_toggle')));
    await tester.pump();
    expect(find.text('1. Revisar el borrador'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('focus_task_p1')))
          .style
          ?.decoration,
      TextDecoration.lineThrough,
    );
  });
}
