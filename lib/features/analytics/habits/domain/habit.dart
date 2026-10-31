/// Frecuencia de repetición de un hábito.
enum HabitFrequency { daily, specificDays, timesPerWeek }

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.frequency,
    required this.targetPerWeek,
    Set<DateTime> completedDates = const <DateTime>{},
    this.scheduledTime,
    List<int> scheduledDays = const <int>[],
    this.relatedGoalId,
    this.agendaLinked = false,
    this.active = true,
  }) : completedDates = Set.unmodifiable(completedDates),
       scheduledDays = List.unmodifiable(scheduledDays);

  final String id;
  final String title;
  final String category;
  final HabitFrequency frequency;
  final int targetPerWeek;
  final Set<DateTime> completedDates;
  final String? scheduledTime;

  /// DateTime.monday = 1 ... DateTime.sunday = 7.
  final List<int> scheduledDays;

  /// ID del objetivo relacionado, si el usuario seleccionó uno.
  final String? relatedGoalId;

  final bool agendaLinked;
  final bool active;

  bool isCompletedOn(DateTime date) => completedDates.contains(_day(date));

  int completedInWeek(DateTime reference) {
    final start = habitDay(reference)
        .subtract(Duration(days: reference.weekday - DateTime.monday));
    final end = start.add(const Duration(days: 6));
    return completedDates
        .where((date) => !date.isBefore(start) && !date.isAfter(end))
        .length;
  }

  int get completedThisWeek => completedInWeek(DateTime.now());

  Habit copyWith({Set<DateTime>? completedDates, bool? active}) => Habit(
    id: id,
    title: title,
    category: category,
    frequency: frequency,
    targetPerWeek: targetPerWeek,
    completedDates: completedDates ?? this.completedDates,
    scheduledTime: scheduledTime,
    scheduledDays: scheduledDays,
    relatedGoalId: relatedGoalId,
    agendaLinked: agendaLinked,
    active: active ?? this.active,
  );

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}

DateTime habitDay(DateTime date) => DateTime(date.year, date.month, date.day);
