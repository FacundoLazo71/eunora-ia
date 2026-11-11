import 'package:flutter/foundation.dart';

enum EunoraMessageTrigger { home, intentionDrift, intervention }

enum EunoraInterventionStatus {
  pending,
  accepted,
  postponed,
  rejected,
  completed,
}

class EunoraMessage {
  const EunoraMessage({
    required this.id,
    required this.text,
    required this.triggers,
    required this.active,
    this.intentionId,
    this.intentionTitle,
    this.goalId,
    this.goalTitle,
  });
  final String id, text;
  final Set<EunoraMessageTrigger> triggers;
  final bool active;
  final String? intentionId, intentionTitle, goalId, goalTitle;
  EunoraMessage copyWith({bool? active}) => EunoraMessage(
    id: id,
    text: text,
    triggers: triggers,
    active: active ?? this.active,
    intentionId: intentionId,
    intentionTitle: intentionTitle,
    goalId: goalId,
    goalTitle: goalTitle,
  );
}

class EunoraIntervention {
  const EunoraIntervention({
    required this.id,
    required this.title,
    required this.status,
    required this.occurredAt,
    required this.durationMinutes,
    required this.reason,
    required this.response,
    required this.result,
    required this.usedInformation,
    this.helped = false,
  });
  final String id, title, reason, response, result;
  final EunoraInterventionStatus status;
  final DateTime occurredAt;
  final int durationMinutes;
  final List<String> usedInformation;
  final bool helped;
  
  String get iconAsset {
    final name = title.trim().toLowerCase();

    if (name.contains('respiración') ||
        name.contains('respiracion')) {
      return 'assets/icons/wellbeing/breathe.png';
    }

    if (name.contains('recordatorio') ||
        name.contains('intención') ||
        name.contains('intencion')) {
      return 'assets/icons/features/compass.png';
    }

    if (name.contains('pausa sin pantalla')) {
      return 'assets/icons/status/aware.png';
    }

    if (name.contains('emoción') ||
        name.contains('emocion')) {
      return 'assets/icons/emotions/emotion.png';
    }

    return 'assets/icons/features/intervention.png';
  }

  EunoraIntervention copyWith({EunoraInterventionStatus? status}) =>
      EunoraIntervention(
        id: id,
        title: title,
        status: status ?? this.status,
        occurredAt: occurredAt,
        durationMinutes: durationMinutes,
        reason: reason,
        response: response,
        result: result,
        usedInformation: usedInformation,
        helped: helped,
      );
}

abstract class MessagesInterventionsRepository extends ChangeNotifier {
  Future<List<EunoraMessage>> loadMessages();
  Future<void> saveMessage(EunoraMessage message);
  Future<void> setMessageActive({
    required String messageId,
    required bool active,
  });
  Future<List<EunoraIntervention>> loadInterventions();
  Future<void> updateIntervention(EunoraIntervention intervention);
}
