# Registro de cambios — Eunora Flutter

## 2026-10-26 — 02.2 Preparar sesión de enfoque (actualización actual)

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
