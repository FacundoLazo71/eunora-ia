/// Datos de presentación de Inicio. No incluye widgets ni depende de Flutter.
/// El backend será la fuente definitiva; aquí no se calculan métricas ficticias.
class HomeDashboard {
  HomeDashboard({
    required this.date,
    required this.metrics,
    required List<AgendaActivity> activities,
    this.displayName,
    this.currentIntention,
  }) : activities = List.unmodifiable(activities);

  final DateTime date;
  final String? displayName;
  final ActiveIntention? currentIntention;
  final HomeMetrics metrics;
  final List<AgendaActivity> activities;
}

class ActiveIntention {
  const ActiveIntention({
    required this.id,
    required this.title,
    this.supportingMessage,
  });

  final String id;
  final String title;
  final String? supportingMessage;
}

/// `null` significa "sin dato", nunca cero ficticio.
class HomeMetrics {
  const HomeMetrics({
    this.completedHabits,
    this.totalHabits,
    this.focusDuration,
    this.energyLabel,
    this.consciousUseLabel,
  });

  final int? completedHabits;
  final int? totalHabits;
  final Duration? focusDuration;
  final String? energyLabel;
  final String? consciousUseLabel;
}

enum AgendaCategory { personal, study, wellbeing, habits, other }

class AgendaActivity {
  const AgendaActivity({
    required this.id,
    required this.startsAt,
    required this.title,
    required this.category,
    required this.completed,
    this.hasFixedTime = true,
  });

  /// ID estable (nunca la posición en la lista).
  final String id;

  /// Para una actividad sin horario, `startsAt` solo permite ordenar al final.
  /// La UI debe respetar [hasFixedTime] y no presentar ese valor como hora real.
  final DateTime startsAt;
  final String title;
  final AgendaCategory category;
  final bool completed;
  final bool hasFixedTime;

  AgendaActivity copyWith({bool? completed}) => AgendaActivity(
    id: id,
    startsAt: startsAt,
    title: title,
    category: category,
    completed: completed ?? this.completed,
    hasFixedTime: hasFixedTime,
  );
}
