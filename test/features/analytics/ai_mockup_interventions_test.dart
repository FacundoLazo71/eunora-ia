import 'package:flutter_test/flutter_test.dart';
import 'package:eunora/features/intentions/intentions.dart';
import 'package:eunora/features/messages_interventions/messages_interventions.dart';

void main() {
  test('la intervención simulada aparece y registra respuesta y feedback', () async {
    final repository = DemoMessagesInterventionsRepository(seed: false);
    expect(await repository.loadInterventions(), isEmpty);
    repository.simulateIntervention(intention: 'Estudiar', activity: 'Preparar presentación');
    final notice = (await repository.loadDeliverableInterventions()).single;
    expect(notice.usedInformation, contains('Intención: Estudiar'));
    expect(notice.status, EunoraInterventionStatus.pending);
    await repository.updateIntervention(notice.copyWith(status: EunoraInterventionStatus.intentionalUse));
    expect(await repository.loadDeliverableInterventions(), isEmpty);
    await repository.saveInterventionFeedback(notice.id, 'incorrect', true);
    final saved = await repository.loadIntervention(notice.id);
    expect(saved.status, EunoraInterventionStatus.intentionalUse);
    expect(saved.feedbackRating, 'incorrect');
    expect(saved.falsePositive, isTrue);
    expect(saved.history.single.action, EunoraInterventionStatus.intentionalUse);
    repository.dispose();
  });

  test('posponer retira temporalmente el aviso', () async {
    final repository = DemoMessagesInterventionsRepository(seed: false);
    repository.simulateIntervention(intention: 'Estudiar');
    final notice = (await repository.loadDeliverableInterventions()).single;
    await repository.updateIntervention(notice.copyWith(status: EunoraInterventionStatus.postponed, postponedUntil: DateTime.now().add(const Duration(minutes: 10))));
    expect(await repository.loadDeliverableInterventions(), isEmpty);
    expect((await repository.loadIntervention(notice.id)).status, EunoraInterventionStatus.postponed);
    repository.dispose();
  });

  test('cada intención tiene tres escenarios y títulos propios', () {
    final repository = DemoMessagesInterventionsRepository(seed: false);
    final bodies = <String>{};
    final titles = <String>{};
    for (final area in intentionAreas) {
      for (final intention in area.suggestions) {
        final variants = <EunoraIntervention>[];
        for (var i = 0; i < 3; i++) {
          final notice = repository.simulateIntervention(
            intention: intention, categoryId: area.id,
          );
          expect(notice.usedInformation, contains('Intención: $intention'));
          expect(notice.usedInformation, contains('Área: ${area.label}'));
          expect(notice.reason, isNot(contains('Tu intención:')));
          expect(notice.reason, isNot(contains('Llevas 7 min en redes.')));
          variants.add(notice);
          bodies.add(notice.reason);
          titles.add(notice.title);
        }
        expect(variants.map((v) => v.usedInformation.first).toSet(), hasLength(3));
        final repeated = repository.simulateIntervention(
          intention: intention, categoryId: area.id,
        );
        expect(repeated.reason, variants.first.reason);
        expect(repeated.title, variants.first.title);
      }
    }
    expect(bodies, hasLength(45));
    expect(titles, hasLength(45));
    repository.dispose();
  });

  test('una intención personalizada usa el contexto de su área', () {
    final repository = DemoMessagesInterventionsRepository(seed: false);
    final notice = repository.simulateIntervention(
      intention: 'Descansar antes de cenar', categoryId: 'descanso',
    );
    expect(notice.usedInformation, contains('Intención: Descansar antes de cenar'));
    expect(notice.reason, contains('descanso sin teléfono'));
    repository.dispose();
  });

  test('al cambiar de intención no reutiliza mensajes personales de la anterior', () async {
    final repository = DemoMessagesInterventionsRepository(seed: false);
    await repository.saveMessage(const EunoraMessage(
      id: 'study-message', text: 'Mi mensaje de estudio', active: true,
      triggers: {EunoraMessageTrigger.intervention},
      intentionTitle: 'Estudiar con más calma y atención',
    ));
    final study = repository.simulateIntervention(
      intention: 'Estudiar con más calma y atención', categoryId: 'enfoque',
    );
    final rest = repository.simulateIntervention(
      intention: 'Dar espacio a mis momentos de descanso', categoryId: 'descanso',
      activity: 'Preparar presentación',
    );
    expect(study.usedInformation, contains('Tu mensaje: Mi mensaje de estudio'));
    expect(rest.usedInformation, isNot(contains('Tu mensaje: Mi mensaje de estudio')));
    expect(rest.usedInformation, isNot(contains('Actividad: Preparar presentación')));
    expect(rest.reason, contains('paseo breve'));
    expect((await repository.loadDeliverableInterventions()).single.id, rest.id);
    repository.dispose();
  });

  test('sin intención utiliza un mensaje neutro sin inventar una selección', () {
    final repository = DemoMessagesInterventionsRepository(seed: false);
    final notice = repository.simulateIntervention(intention: null);
    expect(notice.usedInformation.where((value) => value.startsWith('Intención:')), isEmpty);
    expect(notice.reason, contains('hacer una pausa'));
    repository.dispose();
  });

}
