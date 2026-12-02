import '../../../core/demo/local_support_preferences.dart';

/// Fictional observations and user-facing copy for the manual demo only.
/// The notification does not inspect real usage or run a prediction.
class DemoInterventionScenario {
  const DemoInterventionScenario(this.title, this.body, this.observation, this.kind);

  final String title;
  final String body;
  final String observation;
  final LocalSupportKind kind;
}

const _byArea = <String, Map<String, List<DemoInterventionScenario>>>{
  "redes": {
    "Usar las redes con más conciencia": [
      DemoInterventionScenario("¿Era esto lo que buscabas?", "Abriste redes cinco veces en diez minutos. ¿Sigues buscando algo concreto o te gustaría cerrar por ahora?", "5 aperturas de redes en 10 min", LocalSupportKind.understand),
      DemoInterventionScenario("Elige antes de seguir", "Llevas varios minutos pasando publicaciones. Si ya viste lo que querías, puedes salir cuando quieras.", "8 min de navegación en redes", LocalSupportKind.disconnect),
      DemoInterventionScenario("Un momento para decidir", "Volviste a las redes poco después de cerrarlas. ¿Te apetece seguir o prefieres hacer otra cosa?", "Reapertura de redes tras 1 min", LocalSupportKind.clear),
    ],
    "Cuidar el tiempo que paso en el teléfono": [
      DemoInterventionScenario("Un respiro del teléfono", "Llevas 20 minutos seguidos con la pantalla encendida. ¿Probamos cinco minutos sin el teléfono?", "20 min de pantalla continua", LocalSupportKind.disconnect),
      DemoInterventionScenario("Recupera unos minutos", "Has consultado el teléfono seis veces en los últimos 15 minutos. ¿Lo dejas a un lado un rato?", "6 consultas en 15 min", LocalSupportKind.disconnect),
      DemoInterventionScenario("Tú eliges cuándo parar", "Los vídeos llevan 15 minutos ocupando tu atención. ¿Terminas este y haces una pausa?", "15 min de vídeos", LocalSupportKind.clear),
    ],
    "Desconectarme cuando necesite descansar": [
      DemoInterventionScenario("Descansa también de la pantalla", "Has pasado tu pausa mirando publicaciones. ¿Qué tal descansar la vista un par de minutos?", "10 min de redes durante una pausa", LocalSupportKind.disconnect),
      DemoInterventionScenario("Una pausa de verdad", "Después de un rato de pantalla, puedes dejar el móvil y estirarte un momento.", "25 min de pantalla continua", LocalSupportKind.move),
      DemoInterventionScenario("Menos estímulos por un momento", "Llevas un rato alternando entre vídeos y mensajes. ¿Te apetece un descanso sin notificaciones?", "4 cambios entre vídeos y mensajes", LocalSupportKind.disconnect),
    ],
  },
  "enfoque": {
    "Enfocarme en una cosa a la vez": [
      DemoInterventionScenario("Una cosa a la vez", "Cambiaste de aplicación varias veces en pocos minutos. Cierra lo que no necesitas y elige una sola tarea.", "6 cambios de aplicación en 10 min", LocalSupportKind.clear),
      DemoInterventionScenario("Vuelve a ese pequeño paso", "Has alternado entre mensajes y otras aplicaciones. ¿Retomas una tarea durante diez minutos?", "4 cambios entre mensajería y otras apps", LocalSupportKind.clear),
      DemoInterventionScenario("Menos cosas abiertas", "Varias consultas al teléfono interrumpieron tu atención. ¿Dejas los mensajes para después?", "3 consultas durante un período de trabajo", LocalSupportKind.disconnect),
    ],
    "Estudiar con más calma y atención": [
      DemoInterventionScenario("Retoma por donde ibas", "Los vídeos ocuparon parte de tu tiempo de estudio. ¿Probamos leer una página y resumirla en dos líneas?", "7 min de vídeos durante un bloque de estudio", LocalSupportKind.calm),
      DemoInterventionScenario("Estudia sin apuro", "Has alternado entre material de estudio y mensajes. Prueba diez minutos con un solo tema.", "4 cambios entre estudio y mensajería", LocalSupportKind.calm),
      DemoInterventionScenario("Un tema es suficiente", "Las redes interrumpieron tu repaso. ¿Vuelves a una pregunta del tema que estabas estudiando?", "2 aperturas de redes durante un repaso", LocalSupportKind.clear),
    ],
    "Respetar mis tiempos de concentración": [
      DemoInterventionScenario("Protege tu bloque", "Entraste a mensajería varias veces durante el bloque. ¿Dejas esas respuestas para el descanso?", "3 aperturas de mensajería durante el bloque", LocalSupportKind.disconnect),
      DemoInterventionScenario("Recupera el hilo", "Una consulta rápida se convirtió en varios minutos de vídeos. ¿Retomas el bloque por el tiempo restante?", "6 min de vídeos durante el bloque", LocalSupportKind.clear),
      DemoInterventionScenario("Dale espacio al enfoque", "Cambiaste de aplicación en mitad del bloque. ¿Silencias las alertas hasta tu próxima pausa?", "5 cambios de aplicación durante el bloque", LocalSupportKind.disconnect),
    ],
  },
  "descanso": {
    "Dar espacio a mis momentos de descanso": [
      DemoInterventionScenario("Un momento solo para ti", "Tu pausa lleva varios minutos de vídeos. ¿La cambiamos por un paseo breve o un vaso de agua?", "8 min de vídeos durante una pausa", LocalSupportKind.move),
      DemoInterventionScenario("Reserva un poco de silencio", "Has estado respondiendo mensajes durante tu descanso. ¿Te tomas cinco minutos sin pendientes?", "6 min de mensajería durante una pausa", LocalSupportKind.calm),
      DemoInterventionScenario("Disfruta de tu pausa", "Llevas un rato viendo contenido sin parar. ¿Prefieres cerrar la pantalla y descansar la vista?", "12 min de contenido continuo", LocalSupportKind.disconnect),
    ],
    "Desconectarme para recuperar energía": [
      DemoInterventionScenario("Baja un poco el ritmo", "Llevas media hora frente a la pantalla. ¿Te vendría bien levantarte y estirar el cuerpo?", "30 min de pantalla continua", LocalSupportKind.move),
      DemoInterventionScenario("Cambia de estímulo", "Has pasado varios minutos entre vídeos y redes. Prueba respirar despacio durante dos minutos.", "10 min alternando vídeos y redes", LocalSupportKind.calm),
      DemoInterventionScenario("Un descanso para recargar", "Volviste al teléfono después de una pausa muy breve. ¿Reservas cinco minutos para caminar?", "Reapertura tras una pausa de 1 min", LocalSupportKind.move),
    ],
    "Descansar sin sentir que debo hacer más": [
      DemoInterventionScenario("También vale parar", "Has vuelto a revisar tareas durante tu pausa. No necesitas terminar otra cosa para poder descansar.", "3 consultas de planificación durante una pausa", LocalSupportKind.calm),
      DemoInterventionScenario("Los pendientes pueden esperar", "Llevas varios minutos revisando mensajes de trabajo. ¿Te das permiso para retomarlos más tarde?", "7 min de mensajería de trabajo en una pausa", LocalSupportKind.disconnect),
      DemoInterventionScenario("Descansa a tu manera", "Has alternado entre la agenda y el teléfono. ¿Te regalas un momento sin organizar nada?", "4 consultas de agenda y otras apps", LocalSupportKind.calm),
    ],
  },
  "organizacion": {
    "Organizar mi día sin exigirme de más": [
      DemoInterventionScenario("Haz espacio en tu día", "Has revisado la agenda varias veces. ¿Eliges un pendiente para hoy y dejas el resto para después?", "4 consultas de agenda en 10 min", LocalSupportKind.clear),
      DemoInterventionScenario("No todo tiene que ser ahora", "Has saltado entre mensajes y tareas. ¿Anotas lo pendiente y vuelves a lo que estabas haciendo?", "5 cambios entre mensajería y tareas", LocalSupportKind.clear),
      DemoInterventionScenario("Un plan que te acomode", "Llevas varios minutos revisando listas. ¿Reservas un descanso antes de elegir tu próxima actividad?", "8 min revisando listas", LocalSupportKind.calm),
    ],
    "Avanzar paso a paso hacia mis objetivos": [
      DemoInterventionScenario("Solo el siguiente paso", "Los vídeos ocuparon parte de tu tiempo de trabajo. ¿Dedicas diez minutos a una tarea pequeña de tu objetivo?", "7 min de vídeos durante tiempo de trabajo", LocalSupportKind.clear),
      DemoInterventionScenario("Hazlo más pequeño", "Has alternado entre tu lista y otras apps. ¿Divides el próximo paso en una acción que puedas terminar hoy?", "5 cambios entre lista y otras apps", LocalSupportKind.clear),
      DemoInterventionScenario("Un avance cuenta", "Los mensajes interrumpieron tu tarea. ¿Retomas una parte concreta antes de pasar a otra cosa?", "3 aperturas de mensajes durante la tarea", LocalSupportKind.clear),
    ],
    "Priorizar lo que realmente importa": [
      DemoInterventionScenario("Vuelve a tu prioridad", "Has consultado varios mensajes seguidos. ¿Cuáles necesitan respuesta ahora y cuáles pueden esperar?", "6 consultas de mensajería en 10 min", LocalSupportKind.understand),
      DemoInterventionScenario("Dale tiempo a lo importante", "Las publicaciones ocuparon parte de tu bloque de trabajo. ¿Retomas la tarea que elegiste como prioridad?", "9 min de redes durante tiempo de trabajo", LocalSupportKind.clear),
      DemoInterventionScenario("Elige qué merece tu atención", "Has cambiado varias veces de actividad. ¿Revisas tu agenda y eliges una sola prioridad?", "7 cambios de aplicación en 15 min", LocalSupportKind.clear),
    ],
  },
  "bienestar": {
    "Escuchar cómo me siento cada día": [
      DemoInterventionScenario("¿Cómo estás ahora?", "Llevas un rato con la pantalla encendida. ¿Te tomas un minuto para notar y registrar tu ánimo y energía?", "18 min de pantalla continua", LocalSupportKind.understand),
      DemoInterventionScenario("Un momento para escucharte", "Has pasado de una aplicación a otra varias veces. ¿Qué necesitas en este momento: seguir, moverte o descansar?", "6 cambios de aplicación en 10 min", LocalSupportKind.understand),
      DemoInterventionScenario("Observa tu ritmo", "Volviste al teléfono tras una pausa corta. ¿Te apetece registrar cómo te sientes antes de continuar?", "Reapertura tras una pausa de 2 min", LocalSupportKind.understand),
    ],
    "Tratarme con más paciencia": [
      DemoInterventionScenario("No necesitas ir más rápido", "Has alternado entre tareas y mensajes. Puedes elegir un paso pequeño y darte tiempo para hacerlo.", "5 cambios entre tareas y mensajes", LocalSupportKind.calm),
      DemoInterventionScenario("Date un momento", "Llevas varios minutos de pantalla sin pausa. Prueba relajar los hombros y respirar despacio.", "24 min de pantalla continua", LocalSupportKind.calm),
      DemoInterventionScenario("Puedes volver a empezar", "Las redes interrumpieron tu actividad. No pasa nada: ¿retomas cuando te sientas listo?", "2 aperturas de redes durante una actividad", LocalSupportKind.clear),
    ],
    "Cuidar mi bienestar sin compararme": [
      DemoInterventionScenario("Tu ritmo es tuyo", "Llevas un rato viendo publicaciones de otras personas. ¿Te gustaría dedicar unos minutos a algo que disfrutes?", "12 min de publicaciones en redes", LocalSupportKind.understand),
      DemoInterventionScenario("Vuelve a lo que te importa", "Has pasado varios minutos viendo perfiles. Si quieres, cierra las redes y elige algo para ti.", "8 min navegando perfiles", LocalSupportKind.disconnect),
      DemoInterventionScenario("Un momento fuera de las redes", "Has vuelto al contenido después de una pausa breve. ¿Pruebas música, una caminata o respirar un momento?", "Reapertura de redes tras 2 min", LocalSupportKind.move),
    ],
  },
};

const _areaFallbacks = <String, List<DemoInterventionScenario>>{
  "redes": [
    DemoInterventionScenario("Tú decides si continuar", "Llevas varios minutos en redes. ¿Sigues con lo que buscabas o prefieres salir?", "10 min de redes", LocalSupportKind.understand),
    DemoInterventionScenario("Un momento sin pantalla", "Has consultado el teléfono varias veces. ¿Lo dejas a un lado unos minutos?", "5 consultas en 10 min", LocalSupportKind.disconnect),
  ],
  "enfoque": [
    DemoInterventionScenario("Recupera el hilo", "Has cambiado varias veces de aplicación. ¿Vuelves a una sola tarea durante diez minutos?", "5 cambios de aplicación en 10 min", LocalSupportKind.clear),
    DemoInterventionScenario("Protege tu atención", "Los mensajes han ocupado parte de tu tiempo. ¿Los dejas para después?", "6 min de mensajería", LocalSupportKind.disconnect),
  ],
  "descanso": [
    DemoInterventionScenario("Haz espacio para descansar", "Llevas un rato con la pantalla encendida. ¿Te apetece un descanso sin teléfono?", "25 min de pantalla continua", LocalSupportKind.disconnect),
    DemoInterventionScenario("Una pausa tranquila", "Has pasado varios minutos viendo vídeos. ¿Pruebas estirarte o respirar un momento?", "10 min de vídeos", LocalSupportKind.calm),
  ],
  "organizacion": [
    DemoInterventionScenario("Elige tu siguiente paso", "Has alternado entre listas y mensajes. ¿Revisas una prioridad antes de continuar?", "5 cambios entre listas y mensajes", LocalSupportKind.clear),
    DemoInterventionScenario("Un plan más ligero", "Llevas varios minutos consultando tareas. ¿Reservas tiempo para una sola actividad?", "8 min de consultas de tareas", LocalSupportKind.clear),
  ],
  "bienestar": [
    DemoInterventionScenario("Un momento para ti", "Llevas un rato frente a la pantalla. ¿Te tomas un minuto para notar cómo estás?", "20 min de pantalla continua", LocalSupportKind.understand),
    DemoInterventionScenario("A tu ritmo", "Has cambiado varias veces de aplicación. ¿Te gustaría hacer una pausa consciente?", "5 cambios de aplicación en 10 min", LocalSupportKind.calm),
  ],
};

const _neutral = <DemoInterventionScenario>[
  DemoInterventionScenario("¿Seguimos o hacemos una pausa?", "Llevas un rato con la pantalla encendida. ¿Quieres hacer una pausa y elegir qué hacer ahora?", "15 min de pantalla continua", LocalSupportKind.understand),
  DemoInterventionScenario("Tómate un momento", "Has consultado el teléfono varias veces. ¿Prefieres seguir o dedicar tiempo a otra cosa?", "5 consultas en 10 min", LocalSupportKind.disconnect),
];

DemoInterventionScenario demoInterventionScenario({
  required String? areaId,
  required String? intention,
  required int turn,
  LocalSupportPreferences? preferences,
}) {
  final choices = _byArea[areaId]?[intention] ??
      _areaFallbacks[areaId] ?? _neutral;
  if (preferences == null) return choices[turn % choices.length];
  final scores = [for (final choice in choices)
    preferences.scenarioScore(choice.title, choice.kind)];
  final best = scores.reduce((a, b) => a > b ? a : b);
  final eligible = [for (var i = 0; i < choices.length; i++)
    if (scores[i] == best) choices[i]];
  return eligible[turn % eligible.length];
}
