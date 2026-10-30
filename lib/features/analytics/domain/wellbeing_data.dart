/// Registros de origen: nunca almacenar una conclusión o gráfico como imagen.
/// Los registros pueden venir del backend, almacenamiento local o una demo.
class WellbeingRecord {
  const WellbeingRecord({
    required this.day,
    this.mood,
    this.energy,
    this.focusMinutes,
    this.focusStartHour,
    this.socialMinutes,
    this.usedScreensLate,
    this.meditated,
    this.goalsCompleted,
  });

  final DateTime day;
  /// Escala 1..5. null significa no registrado; jamás equivale a cero.
  final int? mood;
  final int? energy;
  final int? focusMinutes;
  final int? focusStartHour;
  final int? socialMinutes;
  final bool? usedScreensLate;
  final bool? meditated;
  final int? goalsCompleted;
}

abstract class WellbeingRepository {
  Future<List<WellbeingRecord>> loadRecords();
}

class EmptyWellbeingRepository implements WellbeingRepository {
  @override
  Future<List<WellbeingRecord>> loadRecords() async => const [];
}

enum WellbeingPeriod { today, week, month, custom }

enum WellbeingMetric { mood, energy }

class WellbeingPattern {
  const WellbeingPattern(this.id, this.title, this.description, this.iconAsset);
  final String id;
  final String title;
  final String description;
  final String iconAsset;
}

/// Las conclusiones son descriptivas, no causales; se omiten con evidencia insuficiente.
class WellbeingAnalysis {
  WellbeingAnalysis(List<WellbeingRecord> input) : records = List.unmodifiable(input);
  final List<WellbeingRecord> records;

  static DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

  List<WellbeingRecord> between(DateTime from, DateTime to) => records.where((r) {
    final d = _date(r.day);
    return !d.isBefore(_date(from)) && !d.isAfter(_date(to));
  }).toList()..sort((a, b) => a.day.compareTo(b.day));

  static double? mean(Iterable<int?> values) {
    final valid = values.whereType<int>().toList();
    if (valid.isEmpty) return null;
    return valid.reduce((a, b) => a + b) / valid.length;
  }

  List<WellbeingPattern> patterns(List<WellbeingRecord> period) {
    const root = 'assets/images/analitica/';
    final result = <WellbeingPattern>[];
    final focus = period.where((r) => (r.focusMinutes ?? 0) > 0 && r.focusStartHour != null).toList();
    if (focus.length >= 4) {
      final byHour = <int, int>{};
      for (final r in focus) {
        byHour.update(r.focusStartHour!, (v) => v + r.focusMinutes!, ifAbsent: () => r.focusMinutes!);
      }
      final best = byHour.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
      result.add(WellbeingPattern('best-focus-hours', 'Horario de mayor foco',
          'Registraste más minutos de enfoque alrededor de las ${best.toString().padLeft(2, '0')}:00.', '${root}pattern_focus.png'));
    }
    final late = period.where((r) => r.usedScreensLate != null && r.energy != null).toList();
    final noScreens = late.where((r) => r.usedScreensLate == false).toList();
    final yesScreens = late.where((r) => r.usedScreensLate == true).toList();
    if (noScreens.length >= 2 && yesScreens.length >= 2) {
      final a = mean(noScreens.map((e) => e.energy))!;
      final b = mean(yesScreens.map((e) => e.energy))!;
      if (a > b) result.add(const WellbeingPattern('rest', 'Descanso y energía',
          'Tus registros muestran más energía los días sin pantallas hasta tarde.', '${root}pattern_rest.png'));
    }
    final goals = period.where((r) => r.goalsCompleted != null && r.mood != null).toList();
    final done = goals.where((r) => r.goalsCompleted! > 0).toList();
    final notDone = goals.where((r) => r.goalsCompleted == 0).toList();
    if (done.length >= 2 && notDone.length >= 2 && mean(done.map((e) => e.mood))! > mean(notDone.map((e) => e.mood))!) {
      result.add(const WellbeingPattern('mood', 'Ánimo registrado',
          'En tus registros, el ánimo fue mayor en días con objetivos completados.', '${root}pattern_mood.png'));
    }
    final meditation = period.where((r) => r.meditated != null && r.goalsCompleted != null).toList();
    final med = meditation.where((r) => r.meditated == true).toList();
    final noMed = meditation.where((r) => r.meditated == false).toList();
    if (med.length >= 2 && noMed.length >= 2 && mean(med.map((e) => e.goalsCompleted))! > mean(noMed.map((e) => e.goalsCompleted))!) {
      result.add(const WellbeingPattern('meditation', 'Pausas y objetivos',
          'Completaste más objetivos, en promedio, los días con una pausa registrada.', '${root}loto.png'));
    }
    final social = period.where((r) => r.socialMinutes != null && r.mood != null).toList();
    if (social.length >= 6) {
      final sorted = [...social]..sort((a,b) => a.socialMinutes!.compareTo(b.socialMinutes!));
      final split = sorted.length ~/ 2;
      final lower = sorted.take(split).toList();
      final higher = sorted.skip(split).toList();
      if (mean(lower.map((e) => e.mood))! > mean(higher.map((e) => e.mood))!) {
        result.add(const WellbeingPattern('social', 'Redes y estado de ánimo',
            'Registraste un ánimo mayor en los días con menos tiempo en redes.', '${root}pattern_mood.png'));
      }
    }
    return result;
  }
}
