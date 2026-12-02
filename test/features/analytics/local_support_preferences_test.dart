import 'package:eunora/core/demo/local_support_preferences.dart';
import 'package:eunora/features/messages_interventions/messages_interventions.dart';
import 'package:eunora/features/pause/data/local_pause_suggestions.dart';
import 'package:eunora/features/pause/models/pause_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const intention = 'Desconectarme para recuperar energía';
  EunoraIntervention simulate(DemoMessagesInterventionsRepository repo) =>
      repo.simulateIntervention(intention: intention, categoryId: 'descanso');

  test('preferred support ranks relevant scenarios within the intention', () {
    final repo = DemoMessagesInterventionsRepository(seed: false);
    repo.chooseSupport(LocalSupportKind.calm);
    final notice = simulate(repo);
    expect(notice.title, 'Cambia de estímulo');
    expect(notice.usedInformation, contains('Intención: $intention'));
    repo.dispose();
  });

  test('ratings affect the next intervention and changing a rating replaces it', () async {
    final repo = DemoMessagesInterventionsRepository(seed: false);
    final first = simulate(repo);
    await repo.updateIntervention(first.copyWith(status: EunoraInterventionStatus.accepted));
    await repo.saveInterventionFeedback(first.id, 'useful', false);
    final second = simulate(repo);
    expect(second.title, first.title);
    await repo.saveInterventionFeedback(first.id, 'incorrect', true);
    expect(simulate(repo).title, isNot(first.title));
    expect((await repo.loadIntervention(first.id)).falsePositive, isTrue);
    repo.dispose();
  });

  test('explicit preference is shared by account, not other accounts', () {
    final first = DemoMessagesInterventionsRepository(seed: false, accountKey: 'test-support-a');
    first.chooseSupport(LocalSupportKind.calm);
    final second = DemoMessagesInterventionsRepository(seed: false, accountKey: 'test-support-b');
    final reopened = DemoMessagesInterventionsRepository(seed: false, accountKey: 'test-support-a');
    expect(simulate(reopened).title, 'Cambia de estímulo');
    expect(simulate(second).title, 'Baja un poco el ritmo');
    first.dispose(); second.dispose(); reopened.dispose();
  });

  test('editing a personal message preserves its links and historical snapshot', () async {
    final repo = DemoMessagesInterventionsRepository(seed: false);
    await repo.saveMessage(const EunoraMessage(id: 'personal', text: 'Mi ritmo',
      triggers: {EunoraMessageTrigger.intervention}, active: true, intentionTitle: intention));
    final first = simulate(repo);
    await repo.updateIntervention(first.copyWith(status: EunoraInterventionStatus.accepted));
    expect(repo.personalMessageFor(first.id)?.id, 'personal');
    await repo.editPersonalMessage(first.id, 'Puedo descansar');
    expect((await repo.loadMessages()).single.text, 'Puedo descansar');
    expect((await repo.loadMessages()).single.intentionTitle, intention);
    expect((await repo.loadIntervention(first.id)).usedInformation, contains('Tu mensaje: Mi ritmo'));
    expect(simulate(repo).usedInformation, contains('Tu mensaje: Puedo descansar'));
    repo.dispose();
  });

  test('support preference also influences eligible pauses, not normal days', () {
    final preferences = LocalSupportPreferences()..choose({LocalSupportKind.move});
    final now = DateTime(2026, 12, 2, 15);
    expect(LocalPauseSuggestions.suggest(now: now, items: [], energy: 2,
      support: preferences)?.spec.kind, PauseKind.stretch);
    expect(LocalPauseSuggestions.suggest(now: now, items: [], energy: 4,
      support: preferences), isNull);
  });
}
