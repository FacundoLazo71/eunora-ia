# Arquitectura móvil y contratos

## Flujo

`EunoraShell` → `EunoraFocusPage` (02.1) → `Navigator.push` → `EunoraPrepareFocusPage` (02.2).
La selección conserva `AgendaActivity.id`; al regresar de 02.2, 02.1 puede conservar la última actividad escogida.

## Datos

- `HomeRepository`: Inicio y actividades de la agenda.
- `FocusRepository`: lista de actividades elegibles y progreso de objetivos.
- `FocusPreparationRepository`: contenido de preparación por actividad o enfoque libre, mensaje personal.
- `AppDependencies`: inyecta los repositorios. La pantalla no crea repositorios demo ni llama a HTTP.
- `DemoFocusPreparationRepository`: datos de **Trabajo proyecto** y ejemplo del mensaje, en memoria; otras actividades sin tareas inventadas.
- `EmptyFocusPreparationRepository`: sin tareas ni mensajes; útil para probar estados vacíos.

**No es una base de datos.** Los datos finales serán provistos por FastAPI/PostgreSQL; aquí no guardar credenciales ni tokens opacos sin almacenamiento seguro.

## Recursos

- `assets/images/shared`: iconos de navegación por estado (una copia por icono/estado).
- `assets/images/inicio`: exclusivos de Inicio.
- `assets/images/enfoque`: exclusivos de Enfoque 02.1 y 02.2, reutilizando `opcion_objetivo.png` y `volver.svg`.

**No copiar frames completos como imágenes de UI**; se usan widgets Flutter y solo recursos visuales originales de Figma.

---

## 03.12–03.15 · Mensajes e intervenciones

`EunoraShell` inyecta un único `MessagesInterventionsRepository` a través de `AppDependencies`; 03.12–03.15 consumen esa misma instancia.

- `HomeRepository`: provee la intención activa que se muestra en 03.13.
- `GoalsRepository`: provee los objetivos seleccionables para asociar un mensaje.
- `MessagesInterventionsRepository`: contrato de mensajes, estados activo/inactivo e historial de intervenciones.
- `DemoMessagesInterventionsRepository`: ejemplos ilustrativos basados en Figma, solo para modo demo.
- `EmptyMessagesInterventionsRepository`: devuelve listas vacías en modo empty.

### Pantallas y navegación

- **03.12 Mis mensajes** (`217:2699`): lista mensajes, contador de activos, activar/desactivar y editar.
- **03.13 Crear mensaje** (`220:2801`): texto, intención actual, objetivo opcional y momentos de aparición.
- **03.14 Intervenciones** (`209:11`): filtros por estado y acceso al detalle.
- **03.15 Detalle de intervención** (`227:7`): motivo, respuesta, resultado e información utilizada.

03.6 → 03.12 → 03.13 → 03.12; 03.6 → 03.14 → 03.15. Las pantallas reutilizan `EunoraBottomNav` y assets existentes de Analítica.

### Límite de datos

Los mensajes e intervenciones de demo no son registros reales del usuario. El guardado actual es en memoria y no se conecta a endpoints de FastAPI. Se requiere implementar un adaptador HTTP cuando estén definidos los contratos backend. La acción “Repetir actividad” actualiza el registro a aceptado nuevamente; no inicia una pausa guiada porque el flujo 06 aún no existe en la rama consultada.
