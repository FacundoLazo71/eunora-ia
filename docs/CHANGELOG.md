# Registro de cambios — Eunora Flutter

## 2026-10-31 — 03.12 a 03.15 · Mensajes e intervenciones

**Referencia visual:** Figma `02 · App Screens / 03 · Estadísticas`:
- 03.12 `Mis mensajes` (`217:2699`).
- 03.13 `Crear mensaje` (`220:2801`).
- 03.14 `Intervenciones` (`209:11`).
- 03.15 `Detalle de intervención` (`227:7`).

### Archivos nuevos
- `lib/features/analytics/domain/messages_interventions.dart`
- `lib/features/analytics/data/demo_messages_interventions_repository.dart`
- `lib/features/analytics/data/empty_messages_interventions_repository.dart`
- `lib/features/analytics/analytics_messages_page.dart`
- `lib/features/analytics/analytics_message_editor_page.dart`
- `lib/features/analytics/analytics_interventions_page.dart`
- `lib/features/analytics/analytics_intervention_detail_page.dart`

### Flujos y conexiones
- 03.6 “Mis mensajes / Ver todos” abre 03.12.
- 03.12 “Crear mensaje” abre 03.13; guardar vuelve a 03.12 y refresca la lista.
- Switch de cada tarjeta activa/desactiva el mensaje; lápiz abre edición.
- 03.6 “Intervenciones / Ver todas” abre 03.14.
- Filtros de 03.14 actualizan la lista; tocar una tarjeta abre 03.15.
- En 03.15, “Ver qué información utilizó Eunora” muestra los datos asociados al registro; “Ver otra pausa” regresa a 03.14.
- “Repetir actividad” actualiza el registro a aceptada nuevamente y vuelve a la lista; no inicia una pausa guiada porque el flujo 06 aún no está integrado en esta rama.

### Datos y límites
- `AppDependencies` inyecta una instancia compartida de `MessagesInterventionsRepository`.
- Demo mode utiliza ejemplos visuales de Figma; empty mode devuelve listas vacías.
- El guardado actual es en memoria; no representa persistencia real ni conexión con el backend.
- Se reutiliza `EunoraBottomNav` y los assets existentes de Analítica; no se duplican recursos de navegación.
- No se modifican endpoints FastAPI.

**Validación local pendiente:** `dart format`, `flutter analyze` y `flutter test`.

---

## 2026-10-26 — 02.2 Preparar sesión de enfoque (actualización previa)

**Referencia visual:** Figma `02 · App Screens / 02.2 · Enfoque · Preparar sesión` (`1:222`, 360 × 800).

- Añadida pantalla `lib/features/focus/prepare_focus_page.dart`, accesible desde `02.1 · Elegir actividad` mediante **Usar esta tarea** y **Iniciar un enfoque libre**.
- Actividad seleccionada identificada por `AgendaActivity.id`; **Cambiar** ofrece la lista de actividades elegibles y enfoque libre. La flecha vuelve a 02.1.
- Tarjeta de actividad, opciones de tiempo 25/5, 30/10, 45/15, diálogo para minutos personalizados; el tiempo recomendado procede del repositorio.
- Las tareas del objetivo se muestran desde `FocusPreparation.steps`; sin tareas se presenta estado vacío.
- Mensaje personal editable a través del repositorio de demo, en memoria (no persistente entre reinicios).
- Preferencia de silenciar notificaciones interactiva solo como demo; **NO** activa No molestar ni altera permisos Android.
- Acción **Iniciar enfoque** reservada para 02.3: aviso explícito, no crea ni simula sesión real.
- Iconos de diana y regreso reutilizados de 02.1. Solo tres imágenes específicas nuevas (banner, aura y campana). Los iconos de navegación siguen en `assets/images/shared`.
- Pruebas nuevas de contrato y navegación en `test/features/focus/`.

**Alcance de esta entrega:** parches de archivos existentes y nuevos. No cambia los endpoints FastAPI, la base PostgreSQL ni el archivo Figma.

## Entregas previas — inventario resumido

- **01 Inicio / Mi día:** primera reproducción de Figma con tarjetas, agenda, métricas y navegación.
- **Inicio dinámico:** modelos/repositorio para datos demo o vacíos, actividades con ID estable, preparado para el futuro adaptador FastAPI.
- **02.1 Elegir actividad:** selección de actividad elegible desde el mismo repositorio que Inicio y progreso de objetivos independiente.
- **Navegación compartida:** iconos reutilizables en `assets/images/shared` para no duplicarlos en cada pantalla.

*Las entregas previas se describen según su estado conocido; no implica una auditoría o recompilación de esas versiones.*


## 2026-10-31 — Corrección de análisis Dart

- Corregidos los cierres de `children` y widgets en los `build()` de 03.12,
  03.13, 03.14 y 03.15.
- Sustituidos los parámetros `__` y `___` de los `errorBuilder` por `_`.
- `_information()` ahora espera explícitamente la hoja modal.
- Las pantallas de mensajes e intervenciones esperan la recarga tras volver de
  sus pantallas de detalle/editor.
- No se cambió el contrato de los repositorios ni la navegación prevista.
- Pendiente: ejecutar `flutter analyze` y `flutter test` en el entorno local,
  ya que este entorno de generación no dispone de Flutter/Dart SDK.
