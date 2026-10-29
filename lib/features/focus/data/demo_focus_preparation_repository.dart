import '../../home/domain/home_dashboard.dart';
import '../domain/focus_preparation.dart';
import '../domain/focus_preparation_repository.dart';

/// Único lugar con datos de prueba para la pantalla 02.2.
/// No registra sesiones, no modifica Android y no guarda nada en PostgreSQL.
class DemoFocusPreparationRepository implements FocusPreparationRepository {
  final Map<String, String> _messages = {};

  String _key(AgendaActivity? activity) => activity?.id ?? '__free__';

  @override
  Future<FocusPreparation> load({AgendaActivity? activity}) async {
    final isProject = activity?.id == 'demo-proyecto';
    return FocusPreparation(
      activity: activity,
      suggestedFocusMinutes: 30,
      suggestedBreakMinutes: 10,
      suggestionExplanation:
          'Considerando tu actividad y el tiempo disponible.',
      preferQuietNotifications: true,
      steps: isProject
          ? const [
              FocusStep(id: 'paso-borrador', title: 'Revisar el borrador'),
              FocusStep(id: 'paso-documento', title: 'Completar el documento'),
              FocusStep(
                id: 'paso-presentacion',
                title: 'Preparar la presentación',
              ),
              FocusStep(id: 'paso-revision', title: 'Enviar a revisión'),
            ]
          : const [],
      personalMessage:
          _messages[_key(activity)] ??
          (isProject
              ? 'Quiero avanzar un poco y sentirme más tranquilo después.'
              : null),
    );
  }

  @override
  Future<void> saveMessage({
    AgendaActivity? activity,
    required String message,
  }) async {
    _messages[_key(activity)] = message;
  }
}

/// Repositorio sin contenido personal para comprobar estados vacíos.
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
