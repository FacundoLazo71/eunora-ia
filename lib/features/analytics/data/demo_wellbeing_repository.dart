import '../domain/wellbeing_data.dart';

/// Datos de muestra: eventos, no resultados ni tendencias incrustadas en widgets.
class DemoWellbeingRepository implements WellbeingRepository {
  @override
  Future<List<WellbeingRecord>> loadRecords() async {
    final today = DateTime.now();
    final monday = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: today.weekday - 1));
    final scores = [2, 3, 4, 3, 4, 3, 4, 4, 2, 5, 4, 3, 5, 4];
    return List.generate(14, (index) {
      final day = monday.add(Duration(days: index - 7));
      final upbeat = scores[index] >= 4;
      return WellbeingRecord(
        day: day,
        mood: scores[index],
        energy: [2, 3, 3, 4, 4, 3, 5, 3, 2, 4, 3, 3, 5, 4][index],
        focusMinutes: upbeat ? 65 : 25,
        focusStartHour: upbeat ? 9 : 15,
        socialMinutes: upbeat ? 38 : 115,
        usedScreensLate: index.isEven,
        meditated: upbeat,
        goalsCompleted: upbeat ? 2 : 0,
      );
    });
  }
}
