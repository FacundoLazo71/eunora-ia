import 'package:flutter/material.dart';

import '../../features/agenda/domain/agenda_item.dart';
import '../../features/analytics/domain/analytics_summary.dart';
import '../../features/goals/domain/goals_data.dart';
import '../../features/habits/domain/habit.dart';
import '../../features/messages_interventions/domain/messages_interventions.dart';

/// Escenarios ficticios coherentes por usuario, exclusivos de EUNORA_DATA_MODE=demo.
/// No corresponden a información personal ni a mediciones reales.
class DemoPersona {
  const DemoPersona({
    required this.intentionCategory,
    required this.intentionTitle,
    required this.intentionMessage,
    required this.goals,
    required this.completedSteps,
    required this.habits,
    required this.schedule,
    required this.dailyFocusMinutes,
    required this.dailyMood,
    required this.dailyEnergy,
    required this.focusHour,
    required this.socialMinutes,
    required this.wellbeingStatus,
    required this.wellbeingDetail,
    required this.usageChange,
    required this.focusChange,
    required this.energyLabel,
    required this.consciousUseLabel,
    required this.messages,
    required this.interventions,
    required this.suggestion,
  });

  final String intentionCategory, intentionTitle, intentionMessage;
  final List<EunoraGoal> goals;
  final List<String> completedSteps;
  final List<DemoHabitSeed> habits;
  final List<DemoAgendaSeed> schedule;
  final List<int> dailyFocusMinutes, dailyMood, dailyEnergy;
  final int focusHour, socialMinutes;
  final String wellbeingStatus, wellbeingDetail, usageChange, focusChange;
  final String energyLabel, consciousUseLabel, suggestion;
  final List<String> messages;
  final List<DemoInterventionSeed> interventions;

  int get totalMinutes => dailyFocusMinutes.fold(0, (a, b) => a + b);
  int get weeklyMinutes => focusMinutesThisWeek.fold(0, (a, b) => a + b);
  List<int> get focusMinutesThisWeek => dailyFocusMinutes
      .skip(dailyFocusMinutes.length - DateTime.now().weekday).toList();
  List<int> get socialMinutesThisWeek {
    final start = dailyFocusMinutes.length - DateTime.now().weekday;
    return [for (var i = start; i < dailyFocusMinutes.length; i++)
      socialMinutes + (i % 3) * 8];
  }
  int get screenMinutesThisWeek =>
      (socialMinutesThisWeek.fold(0, (a, b) => a + b) / 0.45).round();
  int get recreationMinutesThisWeek =>
      screenCategoryMinutes[0] + screenCategoryMinutes[1] + screenCategoryMinutes[4];
  String get recreationWeekShort =>
      '${recreationMinutesThisWeek ~/ 60}h ${recreationMinutesThisWeek % 60}m';
  List<int> get screenCategoryMinutes {
    final total = screenMinutesThisWeek;
    final social = (total * 0.45).round();
    final entertainment = (total * 0.25).round();
    final productivity = (total * 0.15).round();
    final communication = (total * 0.10).round();
    return [social, entertainment, productivity, communication,
      total - social - entertainment - productivity - communication];
  }
  // Derivar el día más productivo de los registros que muestra el gráfico
  // para evitar que un texto estático contradiga los datos de la semana.
  String get bestDay {
    const labels = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final currentWeek = focusMinutesThisWeek;
    final maxMinutes = currentWeek.reduce((a, b) => a > b ? a : b);
    return labels[currentWeek.lastIndexOf(maxMinutes)];
  }
  int get todayMinutes => dailyFocusMinutes.last;
  String get focusTotal => _duration(totalMinutes);
  String get focusWeek => '${_duration(weeklyMinutes)} esta semana';
  String get focusWeekShort => '${weeklyMinutes ~/ 60}h ${weeklyMinutes % 60}m';
  int get goalsCompleted => goals.where((g) => g.completed).length;
  int get interventionsCompleted => interventions
      .where((i) => i.status == EunoraInterventionStatus.completed).length;
  static String _duration(int minutes) =>
      minutes < 60 ? '$minutes min' : '${minutes ~/ 60} h ${minutes % 60} min';

  List<Habit> createHabits({DateTime? today}) {
    final reference = today ?? DateTime.now();
    final weekStart = DateTime(reference.year, reference.month,
        reference.day - reference.weekday + DateTime.monday);
    return [
      for (final habit in habits)
        Habit(
          id: habit.id,
          title: habit.title,
          category: habit.category,
          frequency: habit.frequency,
          targetPerWeek: habit.targetPerWeek,
          scheduledDays: habit.scheduledDays,
          scheduledTime: habit.scheduledTime,
          relatedGoalId: habit.relatedGoalId,
          agendaLinked: habit.agendaLinked,
          completedDates: {
            // Older completed weeks allow contextual habit recommendations
            // without changing the current week's progress.
            for (var week = 0; week < habit.previousWeekCompletions.length; week++)
              for (final weekday in habit.previousWeekCompletions[week])
                habitDay(DateTime(weekStart.year, weekStart.month,
                    weekStart.day - 7 * (week + 1) + weekday - 1)),
            for (final weekday in habit.completedWeekdays)
              if (weekday <= reference.weekday)
                habitDay(DateTime(weekStart.year, weekStart.month,
                    weekStart.day + weekday - 1)),
          },
        ),
    ];
  }

  List<AgendaItem> createAgenda({DateTime? today}) {
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return [
      for (final activity in schedule)
        AgendaItem(
          id: activity.id,
          title: activity.title,
          subtitle: '${activity.subtitle} · ${activity.durationMinutes} min',
          kind: activity.kind,
          time: activity.hour == null ? null :
              TimeOfDay(hour: activity.hour!, minute: activity.minute),
          completed: activity.completed,
          durationMinutes: activity.durationMinutes,
          scheduledDate: day,
          goalId: activity.goalId,
        ),
    ];
  }

  List<EunoraIntervention> createInterventions({DateTime? today}) {
    final now = today ?? DateTime.now();
    return [
      for (var index = 0; index < interventions.length; index++)
        EunoraIntervention(
          id: 'persona-intervention-$index',
          title: interventions[index].title,
          status: interventions[index].status,
          occurredAt: DateTime(now.year, now.month,
              now.day - index - 1, 18 - index, 20),
          durationMinutes: interventions[index].status ==
                  EunoraInterventionStatus.completed ? 3 : 0,
          helped: interventions[index].status ==
              EunoraInterventionStatus.completed,
          reason: interventions[index].reason,
          response: interventions[index].status ==
              EunoraInterventionStatus.completed
              ? 'Aceptaste la sugerencia' : 'Decidiste posponer la sugerencia',
          result: interventions[index].status ==
              EunoraInterventionStatus.completed
              ? 'Finalizaste la actividad' : 'Quedó para otro momento',
          usedInformation: const [
            'Intención seleccionada', 'Hábitos y preferencias',
          ],
        ),
    ];
  }

  AnalyticsSummary createAnalytics() => AnalyticsSummary(
    isDemo: true,
    goalsCompleted: goalsCompleted,
    goalsThisWeek: goalsCompleted,
    focusTotal: focusTotal,
    focusThisWeek: focusWeek,
    wellbeingStatus: wellbeingStatus,
    wellbeingDetail: wellbeingDetail,
    patterns: [
      AnalyticsPattern(
        id: 'best-focus-hours',
        title: 'Horario de mayor foco',
        description: 'Tus sesiones se concentran alrededor de las '
            '${focusHour.toString().padLeft(2, '0')}:00',
        iconAsset: 'assets/icons/decorative/star.png',
      ),
      AnalyticsPattern(
        id: 'rest',
        title: 'Pausas y bienestar',
        description: wellbeingDetail,
        iconAsset: 'assets/icons/decorative/moon.png',
      ),
      AnalyticsPattern(
        id: 'mood',
        title: 'Registro personal',
        description: 'Tus registros ayudan a observar tu rutina diaria.',
        iconAsset: 'assets/icons/decorative/heart.png',
      ),
    ],
    usageChange: usageChange,
    usageKind: AnalyticsUsageKind.recreational,
    comparisonKind: AnalyticsComparisonKind.previousWeek,
    focusChange: focusChange,
    bestDay: bestDay,
  );

  static DemoPersona? forEmail(String? email) => switch (email?.trim().toLowerCase()) {
    'facundolazo71@gmail.com' => facundo,
    'tania.dp.soto@gmail.com' => tania,
    'sebastiancortes98@gmail.com' => sebastian,
    _ => null,
  };

  static const facundo = DemoPersona(
    intentionCategory: 'enfoque',
    intentionTitle: 'Enfocarme en una cosa a la vez',
    intentionMessage: 'Cada bloque de trabajo tiene un propósito concreto.',
    goals: [
      EunoraGoal(id: 'facu-project', title: 'Terminar el proyecto de aplicación',
        category: GoalCategory.study, duration: GoalDuration.thisMonth,
        supportMessage: 'Avanzaré una tarea a la vez.', steps: [
          GoalStep(id: 'f-plan', title: 'Revisar los pendientes'),
          GoalStep(id: 'f-front', title: 'Ajustar las pantallas'),
          GoalStep(id: 'f-data', title: 'Revisar el flujo de datos'),
          GoalStep(id: 'f-check', title: 'Preparar la demostración'),
        ]),
      EunoraGoal(id: 'facu-time', title: 'Usar mejor mis bloques de estudio',
        category: GoalCategory.study, duration: GoalDuration.continuous,
        steps: [GoalStep(id: 'f-time1', title: 'Definir prioridades'),
          GoalStep(id: 'f-time2', title: 'Trabajar sin distracciones'),
          GoalStep(id: 'f-time3', title: 'Revisar el avance')]),
      EunoraGoal(id: 'facu-week', title: 'Organizar los entregables',
        category: GoalCategory.personal, duration: GoalDuration.thisWeek,
        completed: true, steps: [GoalStep(id: 'f-week1', title: 'Armar lista'),
          GoalStep(id: 'f-week2', title: 'Ordenar fechas')]),
    ],
    completedSteps: ['f-plan', 'f-front', 'f-time1', 'f-week1', 'f-week2'],
    habits: [
      DemoHabitSeed(id: 'f-habit-focus', title: 'Un bloque de concentración',
        category: 'Estudio', frequency: HabitFrequency.daily, targetPerWeek: 7,
        completedWeekdays: [1,2,3,4], scheduledTime: '09:00',
        relatedGoalId: 'facu-time', agendaLinked: true),
      DemoHabitSeed(id: 'f-habit-read', title: 'Leer documentación',
        category: 'Estudio', frequency: HabitFrequency.timesPerWeek,
        targetPerWeek: 4, completedWeekdays: [1,3],
        relatedGoalId: 'facu-project', agendaLinked: true),
      DemoHabitSeed(id: 'f-habit-break', title: 'Pausa activa',
        category: 'Bienestar', frequency: HabitFrequency.specificDays,
        targetPerWeek: 3, scheduledDays: [1,3,5],
        completedWeekdays: [1,3], scheduledTime: '16:00'),
    ],
    schedule: [
      DemoAgendaSeed(id: 'f-day-start', title: 'Revisar prioridades',
        subtitle: 'Personal', kind: AgendaActivityKind.personal,
        hour: 8, minute: 30, completed: true),
      DemoAgendaSeed(id: 'f-day-project', title: 'Terminar el proyecto de aplicación',
        subtitle: 'Estudio', kind: AgendaActivityKind.study,
        hour: 10, goalId: 'facu-project'),
      DemoAgendaSeed(id: 'f-day-sync', title: 'Revisión con el equipo',
        subtitle: 'Estudio', kind: AgendaActivityKind.study,
        hour: 12, minute: 30),
      DemoAgendaSeed(id: 'f-day-break', title: 'Almuerzo sin pantallas',
        subtitle: 'Bienestar', kind: AgendaActivityKind.wellbeing, hour: 14),
    ],
    dailyFocusMinutes: [10,25,0,15,30,15,25,35,45,20,30,40,50,55],
    dailyMood: [3,3,4,3,4,3,4,4,3,4,4,3,4,4],
    dailyEnergy: [3,4,3,3,4,3,4,4,4,3,4,4,4,4],
    focusHour: 10, socialMinutes: 69,
    wellbeingStatus: 'Estable', wellbeingDetail: 'Mejor concentración en la mañana',
    usageChange: '-18%', focusChange: '+22%', 
    energyLabel: 'Bien', consciousUseLabel: 'En equilibrio',
    messages: ['Avanzar una tarea es mejor que intentar hacerlas todas.',
      'Puedo reservar un momento para descansar.',
      'Mi concentración mejora cuando defino una prioridad.'],
    interventions: [
      DemoInterventionSeed(title: 'Pausa sin pantalla',
        status: EunoraInterventionStatus.completed,
        reason: 'Llevabas un período largo de concentración.'),
      DemoInterventionSeed(title: 'Recordatorio de intención',
        status: EunoraInterventionStatus.completed,
        reason: 'Era un buen momento para retomar tus prioridades.'),
      DemoInterventionSeed(title: 'Respiración guiada',
        status: EunoraInterventionStatus.postponed,
        reason: 'Una pausa podía ayudarte a descansar.'),
    ],
    suggestion: 'Organiza el próximo bloque según la prioridad del proyecto.',
  );

  static const tania = DemoPersona(
    intentionCategory: 'descanso',
    intentionTitle: 'Dar espacio a mis momentos de descanso',
    intentionMessage: 'Descansar también es una parte valiosa de mi día.',
    goals: [
      EunoraGoal(id: 'tania-rest', title: 'Cuidar mi rutina de descanso',
        category: GoalCategory.wellbeing, duration: GoalDuration.continuous,
        steps: [GoalStep(id: 't-rest1', title: 'Definir hora de desconexión'),
          GoalStep(id: 't-rest2', title: 'Preparar una rutina tranquila'),
          GoalStep(id: 't-rest3', title: 'Mantener la rutina')]),
      EunoraGoal(id: 'tania-work', title: 'Preparar una propuesta de trabajo',
        category: GoalCategory.work, duration: GoalDuration.thisWeek,
        steps: [GoalStep(id: 't-work1', title: 'Reunir información'),
          GoalStep(id: 't-work2', title: 'Redactar propuesta'),
          GoalStep(id: 't-work3', title: 'Revisar detalles')]),
      EunoraGoal(id: 'tania-plan', title: 'Organizar mi rutina semanal',
        category: GoalCategory.personal, duration: GoalDuration.thisWeek,
        completed: true,
        steps: [GoalStep(id: 't-plan1', title: 'Separar actividades'),
          GoalStep(id: 't-plan2', title: 'Reservar descanso')]),
    ],
    completedSteps: ['t-rest1', 't-rest2', 't-work1', 't-plan1', 't-plan2'],
    habits: [
      DemoHabitSeed(id: 't-habit-night', title: 'Desconectarme antes de dormir',
        category: 'Bienestar', frequency: HabitFrequency.daily,
        targetPerWeek: 7, completedWeekdays: [1,2,3],
        previousWeekCompletions: [[1,3,5], [1,2,4], [1,3,6]],
        scheduledTime: '22:00', relatedGoalId: 'tania-rest', agendaLinked: true),
      DemoHabitSeed(id: 't-habit-breathe', title: 'Respirar conscientemente',
        category: 'Bienestar', frequency: HabitFrequency.timesPerWeek,
        targetPerWeek: 3, completedWeekdays: [2,4], agendaLinked: true,
        relatedGoalId: 'tania-rest'),
      DemoHabitSeed(id: 't-habit-plan', title: 'Preparar el día siguiente',
        category: 'Personal', frequency: HabitFrequency.specificDays,
        targetPerWeek: 4, scheduledDays: [1,2,4,6],
        completedWeekdays: [1,2,4], scheduledTime: '20:30',
        relatedGoalId: 'tania-plan'),
    ],
    schedule: [
      DemoAgendaSeed(id: 't-day-plan', title: 'Organizar mis prioridades',
        subtitle: 'Personal', kind: AgendaActivityKind.personal,
        hour: 8, minute: 30, completed: true),
      DemoAgendaSeed(id: 't-day-work', title: 'Preparar una propuesta de trabajo',
        subtitle: 'Trabajo', kind: AgendaActivityKind.work,
        hour: 10, goalId: 'tania-work', durationMinutes: 90),
      DemoAgendaSeed(id: 't-day-sync', title: 'Reunión de coordinación',
        subtitle: 'Trabajo', kind: AgendaActivityKind.work,
        hour: 12),
      DemoAgendaSeed(id: 't-day-walk', title: 'Caminata de desconexión',
        subtitle: 'Bienestar', kind: AgendaActivityKind.wellbeing,
        hour: 18),
    ],
    dailyFocusMinutes: [15,0,20,15,20,25,15,20,30,20,20,25,30,35],
    dailyMood: [3,3,3,4,4,3,4,4,4,4,3,4,5,4],
    dailyEnergy: [2,3,3,3,4,3,3,4,4,3,4,4,4,2],
    focusHour: 10, socialMinutes: 48,
    wellbeingStatus: 'Bien', wellbeingDetail: 'Más pausas y desconexión nocturna',
    usageChange: '-24%', focusChange: '+12%', 
    energyLabel: 'Baja', consciousUseLabel: 'Consciente',
    messages: ['Puedo terminar mi jornada sin resolverlo todo.',
      'Una pausa breve también cuenta como progreso.',
      'El descanso tiene su propio lugar en mi agenda.'],
    interventions: [
      DemoInterventionSeed(title: 'Respiración guiada',
        status: EunoraInterventionStatus.completed,
        reason: 'Una pausa breve podía ayudarte a desconectarte.'),
      DemoInterventionSeed(title: 'Recordatorio de intención',
        status: EunoraInterventionStatus.postponed,
        reason: 'Se acercaba tu horario de descanso.'),
    ],
    suggestion: 'Mantén un espacio libre de pantallas antes de dormir.',
  );

  static const sebastian = DemoPersona(
    intentionCategory: 'organizacion',
    intentionTitle: 'Priorizar lo que realmente importa',
    intentionMessage: 'Puedo organizarme con claridad y sin apresurarme.',
    goals: [
      EunoraGoal(id: 'seba-team', title: 'Coordinar tareas del equipo',
        category: GoalCategory.work, duration: GoalDuration.thisWeek,
        steps: [GoalStep(id: 's-team1', title: 'Revisar tablero'),
          GoalStep(id: 's-team2', title: 'Asignar pendientes'),
          GoalStep(id: 's-team3', title: 'Confirmar avances')]),
      EunoraGoal(id: 'seba-demo', title: 'Preparar la demostración',
        category: GoalCategory.study, duration: GoalDuration.thisMonth,
        steps: [GoalStep(id: 's-demo1', title: 'Verificar funcionalidades'),
          GoalStep(id: 's-demo2', title: 'Preparar el recorrido'),
          GoalStep(id: 's-demo3', title: 'Ensayar presentación')]),
      EunoraGoal(id: 'seba-sport', title: 'Mantener mis pausas activas',
        category: GoalCategory.wellbeing, duration: GoalDuration.continuous,
        steps: [GoalStep(id: 's-sport1', title: 'Elegir una rutina'),
          GoalStep(id: 's-sport2', title: 'Caminar después de trabajar')]),
      EunoraGoal(id: 'seba-check', title: 'Ordenar pendientes de la semana',
        category: GoalCategory.personal, duration: GoalDuration.thisWeek,
        completed: true, steps: [GoalStep(id: 's-check1', title: 'Listar tareas'),
          GoalStep(id: 's-check2', title: 'Estimar tiempos')]),
      EunoraGoal(id: 'seba-priority', title: 'Definir responsabilidades',
        category: GoalCategory.work, duration: GoalDuration.thisWeek,
        completed: true, steps: [GoalStep(id: 's-prio1', title: 'Acordar roles'),
          GoalStep(id: 's-prio2', title: 'Compartir decisiones')]),
    ],
    completedSteps: ['s-team1', 's-team2', 's-demo1', 's-sport1',
      's-check1','s-check2','s-prio1','s-prio2'],
    habits: [
      DemoHabitSeed(id: 's-habit-board', title: 'Revisar tablero del equipo',
        category: 'Trabajo', frequency: HabitFrequency.daily,
        targetPerWeek: 7, completedWeekdays: [1,2,3,4],
        scheduledTime: '08:45', relatedGoalId: 'seba-team', agendaLinked: true),
      DemoHabitSeed(id: 's-habit-walk', title: 'Caminar para despejarme',
        category: 'Bienestar', frequency: HabitFrequency.timesPerWeek,
        targetPerWeek: 4, completedWeekdays: [1,3,5],
        previousWeekCompletions: [[1,4], [2,5], [1,3]],
        relatedGoalId: 'seba-sport', agendaLinked: true),
      DemoHabitSeed(id: 's-habit-brief', title: 'Cerrar el día con un resumen',
        category: 'Personal', frequency: HabitFrequency.specificDays,
        targetPerWeek: 5, scheduledDays: [1,2,3,4,5],
        completedWeekdays: [1,2,3,4], scheduledTime: '18:00'),
    ],
    schedule: [
      DemoAgendaSeed(id: 's-day-start', title: 'Organizar pendientes',
        subtitle: 'Trabajo', kind: AgendaActivityKind.work,
        hour: 8, completed: true),
      DemoAgendaSeed(id: 's-day-dev', title: 'Preparar la demostración',
        subtitle: 'Estudio', kind: AgendaActivityKind.study,
        hour: 10, goalId: 'seba-demo', durationMinutes: 180),
      DemoAgendaSeed(id: 's-day-meet', title: 'Sincronización del equipo',
        subtitle: 'Trabajo', kind: AgendaActivityKind.work,
        hour: 12, minute: 30),
      DemoAgendaSeed(id: 's-day-calm', title: 'Pausa de movimiento',
        subtitle: 'Bienestar', kind: AgendaActivityKind.wellbeing,
        hour: 16),
    ],
    dailyFocusMinutes: [20,25,15,30,35,20,15,25,30,40,35,50,45,60],
    dailyMood: [3,4,3,4,4,4,3,4,4,4,3,4,4,5],
    dailyEnergy: [3,4,3,4,4,4,3,3,4,4,4,5,4,5],
    focusHour: 11, socialMinutes: 81,
    wellbeingStatus: 'Activo', wellbeingDetail: 'La rutina combina foco y pausas activas',
    usageChange: '-12%', focusChange: '+31%', 
    energyLabel: 'Con energía', consciousUseLabel: 'En equilibrio',
    messages: ['Priorizar también es decidir qué puede esperar.',
      'Un avance compartido ayuda a todo el equipo.',
      'Puedo sostener mi ritmo con descansos breves.'],
    interventions: [
      DemoInterventionSeed(title: 'Pausa sin pantalla',
        status: EunoraInterventionStatus.completed,
        reason: 'Llevabas varias actividades seguidas.'),
      DemoInterventionSeed(title: 'Respiración guiada',
        status: EunoraInterventionStatus.completed,
        reason: 'Se sugirió una pausa después de una sesión de foco.'),
      DemoInterventionSeed(title: 'Recordatorio de intención',
        status: EunoraInterventionStatus.completed,
        reason: 'Era un buen momento para revisar prioridades.'),
      DemoInterventionSeed(title: 'Pausa sin pantalla',
        status: EunoraInterventionStatus.postponed,
        reason: 'Tu agenda incluía un momento de descanso.'),
    ],
    suggestion: 'Reserva unos minutos para confirmar los avances del equipo.',
  );
}

class DemoHabitSeed {
  const DemoHabitSeed({required this.id, required this.title,
    required this.category, required this.frequency, required this.targetPerWeek,
    required this.completedWeekdays, this.scheduledDays = const [],
    this.previousWeekCompletions = const [],
    this.scheduledTime, this.relatedGoalId, this.agendaLinked = false});
  final String id, title, category;
  final HabitFrequency frequency;
  final int targetPerWeek;
  final List<int> completedWeekdays, scheduledDays;
  final List<List<int>> previousWeekCompletions;
  final String? scheduledTime, relatedGoalId;
  final bool agendaLinked;
}

class DemoAgendaSeed {
  const DemoAgendaSeed({required this.id, required this.title,
    required this.subtitle, required this.kind, this.hour, this.minute = 0,
    this.completed = false, this.goalId, this.durationMinutes = 30});
  final String id, title, subtitle;
  final AgendaActivityKind kind;
  final int? hour;
  final int minute;
  final int durationMinutes;
  final bool completed;
  final String? goalId;
}

class DemoInterventionSeed {
  const DemoInterventionSeed({required this.title, required this.status,
    required this.reason});
  final String title, reason;
  final EunoraInterventionStatus status;
}
