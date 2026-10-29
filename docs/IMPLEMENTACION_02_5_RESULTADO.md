# 02.5 · Enfoque · Resultado (MVP Flutter)

Diseño: Figma nodo `1:125`. La pantalla resume una sesión local; todavía no existe persistencia del ciclo en FastAPI/PostgreSQL.

## Navegación vigente

1. 02.2 prepara `FocusSessionPlan` con actividad, duraciones y mensaje.
2. 02.3 mide el enfoque y registra cada bloque una sola vez en `FocusSessionProgress`.
3. Si termina un bloque y existe descanso, se abre 02.4. Al concluir el descanso, el usuario decide **Otro bloque** o **Ver resumen**. NO se encadenan bloques automáticamente.
4. Finalizar anticipadamente 02.3 cuenta el tiempo empleado, pero no suma un bloque completo.
5. 02.5 muestra bloques completos, minutos reales acumulados, tareas realizadas y porcentaje calculado por tareas marcadas.
6. Marcar/desmarcar una tarea actualiza `FocusTaskCompletionStore` para esa actividad. Se conserva mientras vive el proceso de la aplicación, también entre nuevas sesiones de la misma actividad.
7. **Continuar con otro bloque** inicia 02.3 conservando `FocusSessionProgress` del ciclo actual.
8. **Terminar por hoy**, la flecha superior y **Atrás de Android** llevan a la vista principal de Enfoque, sin volver a una pantalla de sesión obsoleta.

## Adaptación visual

`FocusCanvasViewport` conserva la relación de aspecto del lienzo y mantiene la barra de navegación como componente nativo en vez de estirarla. Los títulos largos se truncan con puntos suspensivos y disponen de Tooltip cuando corresponde. El contenido de tareas es desplazable dentro de su sección.

## Archivos y pruebas

- `domain/focus_session_progress.dart`: acumulación local de enfoque y estado de tareas.
- `focus_result_page.dart`: resumen, marcas y navegación.
- `focus_timer_page.dart`: registro y transición al resumen.
- `test/features/focus/focus_result_test.dart`: cálculos y navegación.
- `test/features/focus/focus_review_regressions_test.dart`: regresiones del PR.

## Fuera del alcance

Los valores representan solo el ciclo local, no indicadores persistidos del usuario. No hay integración con Android No molestar, objetivos persistentes, analítica, IA, historial ni autorización del backend. Los recursos visuales PNG/SVG del resultado se versionan en el repositorio.
