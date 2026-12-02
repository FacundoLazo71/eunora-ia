import 'package:eunora/core/demo/demo_personas.dart';
import 'package:eunora/features/auth/auth.dart';
import 'package:eunora/features/analytics/data/demo_analytics_repository.dart';
import 'package:eunora/features/goals/data/shared_goals_repository.dart';
import 'package:eunora/features/focus/data/in_memory_focus_task_completion_store.dart';
import 'package:eunora/features/home/data/demo_home_repository.dart';
import 'package:eunora/features/intentions/data/in_memory_intention_repository.dart';
import 'package:eunora/features/intentions/domain/intention_repository.dart';
import 'package:eunora/features/habits/data/in_memory_habit_repository.dart';
import 'package:eunora/features/agenda/data/agenda_session_store.dart';
import 'package:eunora/features/onboarding/onboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const emails = [
    'facundolazo71@gmail.com',
    'tania.dp.soto@gmail.com',
    'sebastiancortes98@gmail.com',
  ];

  test('los tres correos de presentación tienen credenciales verificables', () async {
    final accounts = LocalAccountStore();
    const names = ['Facundo Lazo', 'Tania Soto', 'Sebastián Cortés'];
    for (var i = 0; i < emails.length; i++) {
      final account = await accounts.signIn(emails[i], 'Eunora2026!');
      expect(account.displayName, names[i]);
      expect(account.isPrepared, isTrue);
      expect(accounts.activeEmail, emails[i]);
      await accounts.signOut();
      await expectLater(accounts.signIn(emails[i], 'contraseña-equivocada'),
          throwsA(isA<LocalAccountException>()));
    }
  });

  test('las cuentas agregadas se migran sin modificar cuentas existentes', () async {
    final old = LocalAccountStore();
    await old.register('Nombre Propio', 'alguien@example.com', 'clave123');
    await old.signOut();
    final updated = LocalAccountStore();
    expect((await updated.signIn('alguien@example.com', 'clave123')).displayName,
        'Nombre Propio');
    await updated.signOut();
    expect((await updated.signIn(emails[0], 'Eunora2026!')).isPrepared, isTrue);
  });

  test('correo personalizado existente conserva su propia contraseña', () async {
    final old = LocalAccountStore(seedAccounts: false);
    await old.register('Tania P.', 'tania.dp.soto@gmail.com', 'claveAnterior');
    await old.signOut();
    final migrated = LocalAccountStore();
    final account = await migrated.signIn('tania.dp.soto@gmail.com', 'claveAnterior');
    expect(account.displayName, 'Tania P.');
    expect(account.isPrepared, isTrue);
    await expectLater(
      migrated.signIn('tania.dp.soto@gmail.com', 'Eunora2026!'),
      throwsA(isA<LocalAccountException>()),
    );
  });

  test('la sesión sin correo se guarda y se puede finalizar', () async {
    await LocalAnonymousSessionStore.save('Luna');
    expect(await LocalAnonymousSessionStore.restore(), 'Luna');
    await LocalAnonymousSessionStore.clear();
    expect(await LocalAnonymousSessionStore.restore(), isNull);
  });

  test('iniciar sesión con correo desactiva la sesión anónima anterior', () async {
    await LocalAnonymousSessionStore.save('Visitante');
    final store = LocalAccountStore();
    await store.signIn(emails[1], 'Eunora2026!');
    expect(await LocalAnonymousSessionStore.restore(), isNull);
  });

  test('los tres recorridos usan objetivos, intenciones y métricas distintos', () async {
    final personas = emails.map(DemoPersona.forEmail).toList();
    expect(personas.every((p) => p != null), isTrue);
    expect(personas.map((p) => p!.intentionTitle).toSet().length, 3);
    expect(personas.map((p) => p!.focusTotal).toSet().length, 3);
    expect(personas.map((p) => p!.goals.first.title).toSet().length, 3);
    for (final p in personas.whereType<DemoPersona>()) {
      final ids = p.goals.map((g) => g.id).toSet();
      final tasks = p.goals.expand((g) => g.steps.map((s) => s.id)).toSet();
      expect(tasks.containsAll(p.completedSteps), isTrue);
      expect(p.habits.every((h) => h.relatedGoalId == null ||
          ids.contains(h.relatedGoalId)), isTrue);
      expect(p.schedule.every((a) => a.goalId == null ||
          ids.contains(a.goalId)), isTrue);
      expect(p.dailyFocusMinutes.length, p.dailyMood.length);
      expect(p.dailyMood.length, p.dailyEnergy.length);
      final goalRepo = SharedGoalsRepository(
        taskCompletionStore: InMemoryFocusTaskCompletionStore(),
        initialGoals: p.goals,
        initialCompletedStepIds: p.completedSteps,
      );
      final habitRepo = InMemoryHabitRepository(p.createHabits());
      final homeRepo = DemoHomeRepository(
        goalsRepository: goalRepo,
        habitRepository: habitRepo,
        persona: p,
      );
      final daily = await homeRepo.loadToday();
      final analytics = await DemoAnalyticsRepository(persona: p).loadSummary();
      final agenda = AgendaSessionStore(initialItems: p.createAgenda());
      final intention = InMemoryIntentionRepository(IntentionSelection(
        categoryId: p.intentionCategory,
        title: p.intentionTitle,
      ));
      expect((await intention.loadSelection())!.title, p.intentionTitle);
      expect(daily.currentIntention?.title, p.intentionTitle);
      expect(daily.metrics.focusDuration?.inMinutes, p.todayMinutes);
      expect(analytics.focusTotal, p.focusTotal);
      expect(analytics.goalsCompleted, p.goalsCompleted);
      expect(agenda.items.first.title, p.schedule.first.title);
      expect(daily.activities.first.title, p.schedule.first.title);
    }
  });

  testWidgets('onboarding conserva la opción sin cuenta y su formulario',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: EunoraOnboardingAccountChoicePage(
        onCreateAccount: () {},
        onSignIn: () {},
        onContinueWithoutAccount: () {},
      ),
    ));
    expect(find.byKey(const Key('account-choice-anonymous-card')),
        findsOneWidget);
    expect(find.byKey(const Key('account-choice-anonymous')),
        findsOneWidget);
    await tester.pumpWidget(MaterialApp(
      home: EunoraOnboardingAnonymousProfilePage(onFinished: (_) {}),
    ));
    expect(find.byKey(const Key('anonymous-name')), findsOneWidget);
    expect(find.byKey(const Key('anonymous-submit')), findsOneWidget);
  });
}
