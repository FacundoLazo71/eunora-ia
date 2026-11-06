import 'package:flutter/material.dart';

enum AgendaActivityKind { wellbeing, study, personal, work }

class AgendaItem {
  const AgendaItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.kind,
    this.time,
    this.completed = false,
    this.durationMinutes,
    this.goalId,
    this.scheduledDate,
  });

  final String id;
  final String title;
  final String subtitle;
  final AgendaActivityKind kind;
  final TimeOfDay? time;
  final bool completed;
  final int? durationMinutes;
  final DateTime? scheduledDate;

  /// Identificador del objetivo compartido con Analítica y Enfoque.
  final String? goalId;

  AgendaItem copyWith({
    String? title,
    String? subtitle,
    AgendaActivityKind? kind,
    TimeOfDay? time,
    bool? completed,
    int? durationMinutes,
    String? goalId,
    DateTime? scheduledDate,
  }) => AgendaItem(
    id: id,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    kind: kind ?? this.kind,
    time: time ?? this.time,
    completed: completed ?? this.completed,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    goalId: goalId ?? this.goalId,
    scheduledDate: scheduledDate ?? this.scheduledDate,
  );
}
