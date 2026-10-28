# 02.5 · Enfoque · Resultado (Figma nodo 1:125)

## Propósito

Mostrar un resumen **local y verificable** después de que el usuario elija finalizar
la sesión. No sustituye todavía la persistencia en FastAPI ni registra métricas reales
en PostgreSQL. No se guarda progreso si se cierra la aplicación.

## Flujo con 02.3 y 02.4

- 02.2 crea `FocusSessionPlan` (duración, objetivo/actividad, tareas, mensaje).
- 02.3 crea `FocusSessionProgress` al iniciar; registra el tiempo al finalizar
  cada bloque, una sola vez. Solo suma un bloque **completo** cuando el temporizador
  llega a cero; al finalizar antes, suma tiempo pero no un bloque completo.
- Al llegar a cero, 02.3 sigue abriendo 02.4, si existe descanso configurado.
  02.4 sigue regresando automáticamente al siguiente bloque cuando termina el
  descanso. **Este comportamiento existente no se modifica.**
- Al elegir `Finalizar sesión` en 02.3 o `Terminar por hoy` en 02.4, se abre 02.5.
- `Continuar con otro bloque` inicia otro 02.3 con el mismo `FocusSessionProgress`
  (mantiene minutos, bloques y estados locales de tareas).
- `Terminar por hoy` cierra la navegación hasta la pestaña Enfoque.

## Archivos y responsabilidades

| Ruta | Responsabilidad |
| --- | --- |
| `domain/focus_session_progress.dart` | Modelo acumulador local de minutos, bloques y tareas marcadas |
| `focus_result_page.dart` | UI de 02.5, selección de tareas y navegación |
| `focus_timer_page.dart` | Añade registro de cada bloque y abre 02.5 |
| `focus_page.dart` y `prepare_focus_page.dart` | Transmiten callback de la navegación inferior |
| `test/features/focus/focus_result_test.dart` | Pruebas de datos, tareas y acciones de resultado |
| `test/features/focus/focus_timer_navigation_test.dart` | Ajuste del recorrido tras finalizar sesión |
| `tools/descargar_recursos_resultado.ps1` | Obtiene PNG/SVG originales del frame de Figma |

## Datos, precisión y limitaciones

- Los números `2`, `60` y `50%` en Figma son ilustrativos, **no datos del usuario**.
- Los minutos en el resultado derivan de `Stopwatch` mediante los bloques que
  han terminado; se muestran minutos enteros (`Duration.inMinutes`).
- El porcentaje del objetivo **no** es el progreso verdadero del objetivo en el
  backend: en esta etapa solo indica el porcentaje de tareas marcadas localmente
  en 02.5. Se evita afirmar que se sincronizaron con un objetivo real.
- No hay detección por IA, sincronización, actualización de agenda ni historial.
- Se respetan estados vacíos: si no hay tareas, se presenta texto, sin inventarlas.
- La barra inferior reutiliza `EunoraBottomNav` y el icono volver reutiliza `volver.svg`.
- Los nuevos recursos de `assets/images/enfoque/` son los PNG/SVG exportados de
  Figma. El script usa URLs temporales y deben descargarse al instalar.

## Qué comprobar

1. 02.3 → 02.4 sigue funcionando con 1 min de enfoque + 1 min de descanso.
2. Tras terminar por hoy en 02.4, aparece 02.5 con **1 bloque** completado.
3. Marcar tareas cambia contador y porcentaje y se puede desmarcar.
4. Continuar con otro bloque vuelve a 02.3; al cerrar la sesión más tarde,
   el resumen conserva el conteo acumulado.
5. Finalizar 02.3 anticipadamente muestra 02.5 y no cuenta un bloque completo.
6. Terminar por hoy vuelve a Enfoque; la barra inferior funciona igual que en 02.1.
