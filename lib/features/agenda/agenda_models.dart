import 'package:flutter/material.dart';

enum AgendaActivityKind { wellbeing, study, personal, work }

class AgendaSessionStore {
  AgendaSessionStore()
    : items = [
        const AgendaItem(
          id: 'morning',
          title: 'Rutina de mañana',
          subtitle: 'Personal',
          kind: AgendaActivityKind.personal,
          time: TimeOfDay(hour: 8, minute: 0),
          completed: true,
        ),
        const AgendaItem(
          id: 'project',
          title: 'Trabajo proyecto',
          subtitle: 'Estudio',
          kind: AgendaActivityKind.study,
          time: TimeOfDay(hour: 9, minute: 0),
        ),
        const AgendaItem(
          id: 'meeting',
          title: 'Reunión de equipo',
          subtitle: 'Estudio',
          kind: AgendaActivityKind.study,
          time: TimeOfDay(hour: 11, minute: 30),
        ),
        const AgendaItem(
          id: 'lunch',
          title: 'Almuerzo consciente',
          subtitle: 'Bienestar',
          kind: AgendaActivityKind.wellbeing,
          time: TimeOfDay(hour: 13, minute: 0),
        ),
        const AgendaItem(
          id: 'book',
          title: 'Leer un libro',
          subtitle: 'Hábito · 20 min',
          kind: AgendaActivityKind.wellbeing,
        ),
        const AgendaItem(
          id: 'room',
          title: 'Ordenar mi pieza',
          subtitle: 'Pendiente · 30 min',
          kind: AgendaActivityKind.personal,
        ),
        const AgendaItem(
          id: 'walk',
          title: 'Caminar y despejarme',
          subtitle: 'Hábito · 30 min',
          kind: AgendaActivityKind.wellbeing,
        ),
      ];

  final List<AgendaItem> items;
}

class AgendaItem {
  const AgendaItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.kind,
    this.time,
    this.completed = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final AgendaActivityKind kind;
  final TimeOfDay? time;
  final bool completed;

  AgendaItem copyWith({
    String? title,
    String? subtitle,
    AgendaActivityKind? kind,
    TimeOfDay? time,
    bool? completed,
  }) => AgendaItem(
    id: id,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    kind: kind ?? this.kind,
    time: time ?? this.time,
    completed: completed ?? this.completed,
  );
}
