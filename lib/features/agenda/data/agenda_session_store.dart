import 'package:flutter/material.dart';

import '../domain/agenda_item.dart';

class AgendaSessionStore extends ChangeNotifier {
  AgendaSessionStore() : items = _initialItems();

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
  void add(AgendaItem item) {
    items.add(item);
    notifyListeners();
  }

  // Actualizar una actividad existente.
  void update(AgendaItem updated) {
    final index = items.indexWhere((item) => item.id == updated.id);

    if (index == -1) return;

    items[index] = updated;
    notifyListeners();
  }

  // Eliminar una actividad.
  void remove(String id) {
    final previousLength = items.length;

    items.removeWhere((item) => item.id == id);

    if (items.length != previousLength) {
      notifyListeners();
    }
  }

  // Cambiar el estado de una actividad.
  void toggleCompleted(String id) {
    final index = items.indexWhere((item) => item.id == id);

    if (index == -1) return;

    items[index] = items[index].copyWith(completed: !items[index].completed);

    notifyListeners();
  }
}
