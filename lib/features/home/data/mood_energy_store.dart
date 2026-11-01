import 'package:flutter/foundation.dart';

import '../../analytics/domain/wellbeing_data.dart';

/// Valoraciones ingresadas por la persona. No son registros de demostración.
/// En este MVP se conservan durante la sesión de la aplicación.
class MoodEnergyEntry {
  const MoodEnergyEntry({
    required this.recordedAt,
    required this.mood,
    required this.energy,
    this.note,
  });

  final DateTime recordedAt;
  final int mood;
  final int energy;
  final String? note;
}

/// Fuente compartida y observable para Inicio y Analítica.
class MoodEnergyStore extends ChangeNotifier {
  MoodEnergyStore();

  static final MoodEnergyStore shared = MoodEnergyStore();

  final List<MoodEnergyEntry> _entries = <MoodEnergyEntry>[];

  List<MoodEnergyEntry> get entries => List.unmodifiable(_entries);
  MoodEnergyEntry? get latest => _entries.isEmpty ? null : _entries.last;

  static String moodLabel(int value) => switch (value) {
    1 => 'Muy mal',
    2 => 'Mal',
    3 => 'Regular',
    4 => 'Bien',
    5 => 'Muy bien',
    _ => 'Sin registro',
  };

  static String energyLabel(int value) => switch (value) {
    1 => 'Muy baja',
    2 => 'Baja',
    3 => 'Media',
    4 => 'Alta',
    5 => 'Muy alta',
    _ => 'Sin registro',
  };

  /// Hora controlable para permitir pruebas deterministas.
  Future<void> save({
    required int mood,
    required int energy,
    String? note,
    DateTime? recordedAt,
  }) async {
    if (mood < 1 || mood > 5 || energy < 1 || energy > 5) {
      throw ArgumentError('Ánimo y energía deben estar entre 1 y 5.');
    }
    _entries.add(
      MoodEnergyEntry(
        recordedAt: recordedAt ?? DateTime.now(),
        mood: mood,
        energy: energy,
        note: note?.trim().isEmpty == true ? null : note?.trim(),
      ),
    );
    notifyListeners();
  }

  /// Convierte las valoraciones reales en datos de gráfico sin inventar
  /// minutos de foco ni otras métricas. Conserva los datos base por separado.
  Future<List<WellbeingRecord>> mergedWith(WellbeingRepository base) async {
    final current = await base.loadRecords();
    final timestamps = _entries.map((entry) => entry.recordedAt).toSet();
    return [
      ...current.where((record) => !timestamps.contains(record.recordedAt)),
      ..._entries.map(
        (entry) => WellbeingRecord(
          day: DateTime(
            entry.recordedAt.year,
            entry.recordedAt.month,
            entry.recordedAt.day,
          ),
          recordedAt: entry.recordedAt,
          mood: entry.mood,
          energy: entry.energy,
        ),
      ),
    ];
  }
}

class MoodEnergyWellbeingRepository implements WellbeingRepository {
  const MoodEnergyWellbeingRepository({
    required this.base,
    required this.store,
  });

  final WellbeingRepository base;
  final MoodEnergyStore store;

  @override
  Future<List<WellbeingRecord>> loadRecords() => store.mergedWith(base);
}
