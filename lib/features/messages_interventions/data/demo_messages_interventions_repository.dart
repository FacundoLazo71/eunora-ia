import '../../../core/demo/local_support_preferences.dart';
import '../domain/messages_interventions.dart';
import '../../../core/demo/demo_personas.dart';
import '../../intentions/domain/intention_catalog.dart';
import 'demo_intervention_messages.dart';

DateTime _recentIntervention(int daysAgo, int hour, int minute) {
  final day = DateTime.now().subtract(Duration(days: daysAgo));
  return DateTime(day.year, day.month, day.day, hour, minute);
}

/// Datos ilustrativos basados en Figma. Solo se cargan en modo demo;
/// no son registros reales del usuario ni datos leídos del dispositivo.
class DemoMessagesInterventionsRepository
    extends MessagesInterventionsRepository {
  DemoMessagesInterventionsRepository({DemoPersona? persona, bool seed = true,
    String? accountKey}) : supportPreferences = accountKey == null
        ? LocalSupportPreferences() : LocalSupportPreferences.forAccount(accountKey) {
    if (!seed) {
      _messages.clear();
      _interventions.clear();
      return;
    }
    if (persona != null) {
      _messages
        ..clear()
        ..addAll([
          for (var i = 0; i < persona.messages.length; i++)
            EunoraMessage(
              id: 'persona-message-$i',
              text: persona.messages[i],
              triggers: i.isEven
                  ? {EunoraMessageTrigger.home}
                  : {EunoraMessageTrigger.intentionDrift,
                     EunoraMessageTrigger.intervention},
              active: true,
              intentionTitle: persona.intentionTitle,
            ),
        ]);
      _interventions
        ..clear()
        ..addAll(persona.createInterventions());
    }
  }
  final List<EunoraMessage> _messages = [
    const EunoraMessage(
      id: 'message-1',
      text: 'Estoy construyendo la vida que quiero paso a paso.',
      triggers: {EunoraMessageTrigger.home},
      active: true,
    ),
    const EunoraMessage(
      id: 'message-2',
      text: 'No necesito hacerlo todo hoy.',
      triggers: {EunoraMessageTrigger.intentionDrift},
      active: true,
    ),
    const EunoraMessage(
      id: 'message-3',
      text: 'Avanzar también es descansar cuando lo necesito.',
      triggers: {EunoraMessageTrigger.intervention},
      active: true,
    ),
    const EunoraMessage(
      id: 'message-4',
      text: 'Mi progreso no tiene que ser perfecto.',
      triggers: {
        EunoraMessageTrigger.home,
        EunoraMessageTrigger.intentionDrift,
      },
      active: true,
    ),
  ];
  final List<EunoraIntervention> _interventions = [
    EunoraIntervention(
      id: 'intervention-1',
      title: 'Respiración guiada',
      status: EunoraInterventionStatus.completed,
      occurredAt: _recentIntervention(2, 16, 20),
      durationMinutes: 2,
      helped: true,
      reason: 'Detectamos uso continuo y una pausa podía ayudarte a volver a tu intención.',
      response: 'Aceptaste la sugerencia',
      result: 'Completaste los 2 minutos',
      usedInformation: [
        'Uso continuo de aplicaciones',
        'Intención activa del día',
        'Preferencias de intervenciones',
      ],
    ),
    EunoraIntervention(
      id: 'intervention-2',
      title: 'Recordatorio de intención',
      status: EunoraInterventionStatus.postponed,
      occurredAt: _recentIntervention(3, 12, 45),
      durationMinutes: 0,
      reason: 'Tu actividad se estaba alejando de la intención que elegiste.',
      response: 'Decidiste posponer la sugerencia',
      result: 'La sugerencia quedó pendiente para otro momento',
      usedInformation: ['Intención activa del día', 'Actividad actual'],
    ),
    EunoraIntervention(
      id: 'intervention-3',
      title: 'Pausa sin pantalla',
      status: EunoraInterventionStatus.completed,
      occurredAt: _recentIntervention(5, 19, 10),
      durationMinutes: 2,
      helped: true,
      reason: 'Una pausa breve podía ayudarte a descansar de las pantallas.',
      response: 'Aceptaste la sugerencia',
      result: 'Completaste los 2 minutos',
      usedInformation: [
        'Tiempo de uso de pantalla',
        'Preferencias de bienestar',
      ],
    ),
    EunoraIntervention(
      id: 'intervention-4',
      title: 'Identificar mi emoción',
      status: EunoraInterventionStatus.rejected,
      occurredAt: _recentIntervention(7, 15, 30),
      durationMinutes: 0,
      reason: 'Podía ser un buen momento para registrar cómo te sentías.',
      response: 'Decidiste descartar la sugerencia',
      result: 'No se inició ninguna actividad',
      usedInformation: [
        'Registro de ánimo disponible',
        'Preferencias de intervenciones',
      ],
    ),
  ];
  final Map<String, int> _messageTurns = {};
  final LocalSupportPreferences supportPreferences;
  final Map<String, DemoInterventionScenario> _scenarios = {};
  final Map<String, String> _personalMessageIds = {};

  EunoraMessage? personalMessageFor(String interventionId) => _messages
      .where((m) => m.id == _personalMessageIds[interventionId]).firstOrNull;

  Future<void> editPersonalMessage(String interventionId, String text) async {
    final message = personalMessageFor(interventionId);
    final value = text.trim();
    if (message == null || value.isEmpty || value.length > 120) {
      throw ArgumentError('Mensaje no válido');
    }
    await saveMessage(EunoraMessage(id: message.id, text: value,
      triggers: message.triggers, active: message.active,
      intentionId: message.intentionId, intentionTitle: message.intentionTitle,
      goalId: message.goalId, goalTitle: message.goalTitle));
  }

  void chooseSupport(LocalSupportKind kind) {
    supportPreferences.choose({kind});
    notifyListeners();
  }

  EunoraIntervention simulateIntervention({
    required String? intention,
    String? categoryId,
    String? activity,
  }) {
    final now = DateTime.now();
    final selected = intention?.trim();
    final hasIntention = selected != null && selected.isNotEmpty;
    final area = categoryId == null
        ? intentionAreas.where((a) => a.suggestions.contains(selected)).firstOrNull
        : findIntentionArea(categoryId);
    final key = '${area?.id ?? ''}:${selected ?? ''}';
    final turn = _messageTurns[key] ?? 0;
    _messageTurns[key] = turn + 1;
    final scenario = demoInterventionScenario(
      areaId: area?.id, intention: selected, turn: turn,
      preferences: supportPreferences,
    );
    // A second press replaces only unanswered demo notifications.
    _interventions.removeWhere((item) {
      final remove = item.id.startsWith('ai-mock-') && item.status == EunoraInterventionStatus.pending;
      if (remove) {
        _scenarios.remove(item.id);
        _personalMessageIds.remove(item.id);
      }
      return remove;
    });
    final matching = _messages.where((m) =>
      m.active && m.goalId == null && m.goalTitle == null &&
      (m.triggers.contains(EunoraMessageTrigger.intervention) || m.triggers.contains(EunoraMessageTrigger.intentionDrift)) &&
      ((hasIntention && m.intentionTitle == selected) || (m.intentionId == null && m.intentionTitle == null))
    );
    final message = matching.where((m) => m.intentionTitle != null).firstOrNull ?? matching.firstOrNull;
    final id = 'ai-mock-${now.microsecondsSinceEpoch}';
    _scenarios[id] = scenario;
    if (message != null) _personalMessageIds[id] = message.id;
    _interventions.insert(0, EunoraIntervention(
      id: id,
      title: scenario.title,
      status: EunoraInterventionStatus.pending,
      occurredAt: now, durationMinutes: 0,
      reason: scenario.body,
      response: 'Sin respuesta', result: 'A la espera de tu decisión',
      usedInformation: [
        scenario.observation,
        if (area != null) 'Área: ${area.label}',
        if (hasIntention) 'Intención: $selected',
        if (activity != null && (area?.id == 'enfoque' || area?.id == 'organizacion' || area == null)) 'Actividad: $activity',
        if (message != null) 'Tu mensaje: ${message.text}',
      ],
      strategyName: 'Recordatorio contextual', strategyVersion: 'demo-ev4',
    ));
    notifyListeners();
    return _interventions.first;
  }

  @override
  Future<List<EunoraIntervention>> loadDeliverableInterventions() async =>
      _interventions.where((item) => item.id.startsWith('ai-mock-') && item.canRespondAt(DateTime.now())).toList(growable: false);

  @override
  Future<void> saveInterventionFeedback(String id, String rating, bool falsePositive) async {
    final index = _interventions.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('Intervención no encontrada');
    final item = _interventions[index];
    _interventions[index] = _copy(item, feedback: rating, falsePositive: falsePositive);
    final scenario = _scenarios[id];
    if (scenario != null) {
      supportPreferences.rate(id, scenario.title, scenario.kind,
        falsePositive ? 'incorrect' : rating);
    }
    notifyListeners();
  }

  EunoraIntervention _copy(EunoraIntervention item, {EunoraInterventionStatus? status, DateTime? until, String? feedback, bool? falsePositive}) {
    final now = DateTime.now();
    return EunoraIntervention(
      id: item.id, title: item.title, status: status ?? item.status,
      occurredAt: item.occurredAt, durationMinutes: item.durationMinutes,
      reason: item.reason, response: status?.label ?? item.response,
      result: status == null ? item.result : status.label,
      usedInformation: item.usedInformation, helped: feedback == null ? item.helped : feedback == 'useful',
      postponedUntil: status == null ? item.postponedUntil : until,
      respondedAt: status == null ? item.respondedAt : now,
      strategyName: item.strategyName, strategyVersion: item.strategyVersion,
      feedbackRating: feedback ?? item.feedbackRating, falsePositive: falsePositive ?? item.falsePositive,
      history: [...item.history, if (status != null) InterventionReply(status, now, until)],
    );
  }

  @override
  Future<List<EunoraMessage>> loadMessages() async =>
      List.unmodifiable(_messages);
  @override
  Future<void> saveMessage(EunoraMessage m) async {
    final i = _messages.indexWhere((x) => x.id == m.id);
    if (i < 0) {
      _messages.insert(0, m);
    } else {
      _messages[i] = m;
    }
    notifyListeners();
  }

  @override
  Future<void> setMessageActive({
    required String messageId,
    required bool active,
  }) async {
    final i = _messages.indexWhere((x) => x.id == messageId);
    if (i < 0) throw StateError('Mensaje no encontrado');
    _messages[i] = _messages[i].copyWith(active: active);
    notifyListeners();
  }

  @override
  Future<List<EunoraIntervention>> loadInterventions() async =>
      List.unmodifiable(_interventions);
  @override
  Future<void> updateIntervention(EunoraIntervention item) async {
    final i = _interventions.indexWhere((x) => x.id == item.id);
    if (i < 0) throw StateError('Intervención no encontrada');
    _interventions[i] = item.id.startsWith('ai-mock-')
        ? _copy(_interventions[i], status: item.status, until: item.postponedUntil)
        : item;
    notifyListeners();
  }
}
