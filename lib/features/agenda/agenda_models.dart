import 'package:flutter/material.dart';

enum AgendaActivityKind { wellbeing, study, personal, work }

class AgendaSessionStore extends ChangeNotifier {
  AgendaSessionStore({bool seedDemo = true})
    : items = seedDemo ? _initialItems() : [];

  Future<void> load() async {}
  bool get supportsLocalReplanning => true;

  static List<AgendaItem> _initialItems() {
    final today = DateUtils.dateOnly(DateTime.now());

    return [
      AgendaItem(
        id: 'morning',
        title: 'Rutina de mañana',
        subtitle: 'Personal',
        kind: AgendaActivityKind.personal,
        time: const TimeOfDay(hour: 8, minute: 0),
        completed: true,
        scheduledDate: today,
      ),
      AgendaItem(
        id: 'project',
        title: 'Trabajo proyecto',
        subtitle: 'Estudio',
        kind: AgendaActivityKind.study,
        time: const TimeOfDay(hour: 9, minute: 0),
        scheduledDate: today,
      ),
      AgendaItem(
        id: 'meeting',
        title: 'Reunión de equipo',
        subtitle: 'Estudio',
        kind: AgendaActivityKind.study,
        time: const TimeOfDay(hour: 11, minute: 30),
        scheduledDate: today,
      ),
      AgendaItem(
        id: 'lunch',
        title: 'Almuerzo consciente',
        subtitle: 'Bienestar',
        kind: AgendaActivityKind.wellbeing,
        time: const TimeOfDay(hour: 13, minute: 0),
        scheduledDate: today,
      ),
      AgendaItem(
        id: 'book',
        title: 'Leer un libro',
        subtitle: 'Hábito · 20 min',
        kind: AgendaActivityKind.wellbeing,
        scheduledDate: today,
      ),
      AgendaItem(
        id: 'room',
        title: 'Ordenar mi pieza',
        subtitle: 'Pendiente · 30 min',
        kind: AgendaActivityKind.personal,
        scheduledDate: today,
      ),
      AgendaItem(
        id: 'walk',
        title: 'Caminar y despejarme',
        subtitle: 'Hábito · 30 min',
        kind: AgendaActivityKind.wellbeing,
        scheduledDate: today,
      ),
    ];
  }

  final List<AgendaItem> items;
  // Agregar una actividad.
  Future<void> add(AgendaItem item) async {
    items.add(item);
    notifyListeners();
  }

  // Actualizar una actividad existente.
  Future<void> update(AgendaItem updated) async {
    final index = items.indexWhere((item) => item.id == updated.id);

    if (index == -1) return;

    items[index] = updated;
    notifyListeners();
  }

  // Eliminar una actividad.
  Future<void> remove(String id) async {
    final previousLength = items.length;

    items.removeWhere((item) => item.id == id);

    if (items.length != previousLength) {
      notifyListeners();
    }
  }

  // Cambiar el estado de una actividad.
  Future<void> toggleCompleted(String id) async {
    final index = items.indexWhere((item) => item.id == id);

    if (index == -1) return;

    items[index] = items[index].copyWith(completed: !items[index].completed);

    notifyListeners();
  }
}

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
