import 'habit.dart';

/// Local recommendations: compare completed calendar weeks, not a partial week.
/// A completion record is evidence of tracking, not proof of an actual failure.
class HabitAdjustment {
  const HabitAdjustment({
    required this.currentTarget,
    required this.suggestedTarget,
    this.previousCounts,
  });

  final int currentTarget;
  final int suggestedTarget;
  final List<int>? previousCounts;

  String get reason {
    final counts = previousCounts;
    if (counts == null) return 'Empieza con menos días y aumenta la frecuencia cuando te acomode.';
    if (counts[0] == counts[1]) {
      return 'Registraste ${counts[0]} de $currentTarget cumplimientos por semana durante dos semanas.';
    }
    return 'Últimas dos semanas: ${counts[0]} de $currentTarget y ${counts[1]} de $currentTarget cumplimientos.';
  }

  String get comparison =>
      'Actual: $currentTarget veces por semana\nSugerencia: $suggestedTarget veces por semana (flexible).';

  static DateTime weekStart(DateTime day) =>
      DateTime(day.year, day.month, day.day - day.weekday + 1);

  static DateTime _offset(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  /// A new habit has no history. Only offer a gentler starting frequency.
  static HabitAdjustment? forNew({required String title, required int target}) {
    if (title.trim().isEmpty || target < 5 || target > 7) return null;
    return HabitAdjustment(currentTarget: target, suggestedTarget: 3);
  }

  static HabitAdjustment? forExisting(Habit habit, DateTime today) {
    if (!habit.active || habit.targetPerWeek < 2 || habit.targetPerWeek > 7) return null;
    final end = weekStart(today);
    final middle = _offset(end, -7);
    final start = _offset(end, -14);
    final earliest = _offset(end, -28);
    final dates = habit.completedDates.map(habitDay).toSet();
    // Avoid interpreting a new habit or an old isolated record as a recurring issue.
    if (!dates.any((d) => !d.isBefore(earliest) && !d.isAfter(start))) return null;
    int count(DateTime a, DateTime b) => dates.where((d) =>
        !d.isBefore(a) && d.isBefore(b) &&
        (habit.frequency != HabitFrequency.specificDays ||
            habit.scheduledDays.contains(d.weekday))).length;
    final first = count(start, middle);
    final second = count(middle, end);
    final target = habit.targetPerWeek;
    if (first + second == 0 || first >= target || second >= target ||
        (first + second) / 2 > target * .75) {
      return null;
    }
    final suggested = ((first + second) / 2).round().clamp(1, target - 1).toInt();
    return HabitAdjustment(currentTarget: target, suggestedTarget: suggested,
        previousCounts: List<int>.unmodifiable([first, second]));
  }
}
