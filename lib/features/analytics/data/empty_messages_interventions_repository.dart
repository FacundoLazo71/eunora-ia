import '../domain/messages_interventions.dart';

/// Modo vacío: no inventa mensajes ni historial de intervenciones.
class EmptyMessagesInterventionsRepository
    extends MessagesInterventionsRepository {
  @override
  Future<List<EunoraMessage>> loadMessages() async => const [];
  @override
  Future<void> saveMessage(EunoraMessage message) async =>
      throw StateError('No hay repositorio de mensajes configurado.');
  @override
  Future<void> setMessageActive({
    required String messageId,
    required bool active,
  }) async => throw StateError('No hay mensajes disponibles.');
  @override
  Future<List<EunoraIntervention>> loadInterventions() async => const [];
  @override
  Future<void> updateIntervention(EunoraIntervention intervention) async =>
      throw StateError('No hay intervenciones disponibles.');
}
