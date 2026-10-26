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

**No es una base de datos.** Los datos finales serán provistos por FastAPI/PostgreSQL; no guardar credenciales ni tokens opacos sin almacenamiento seguro.

## Recursos

- `assets/images/shared`: iconos de navegación por estado (una copia por icono/estado).
- `assets/images/inicio`: exclusivos de Inicio.
- `assets/images/enfoque`: exclusivos de Enfoque 02.1 y 02.2, reutilizando `opcion_objetivo.png` y `volver.svg`.

**No copiar frames completos como imágenes de UI**; se usan widgets Flutter y solo recursos visuales originales de Figma.
