# 02.4 — Descanso entre bloques (Flutter)

Diseño: Figma, nodo `1:175`, base 360 × 800.

## Componentes involucrados

- `focus_timer_page.dart` (02.3): cuando un bloque de enfoque agota su tiempo, abre la pantalla de descanso si se configuró una duración mayor que cero. Al volver del descanso, reinicia otro bloque o cierra el ciclo según el resultado. No modifica el backend.
- `focus_break_page.dart` (02.4): muestra mensaje, tiempo de descanso, objetivo y tareas ya seleccionadas. Permite pausar, reanudar, saltar, terminar y expandir tareas. Pausa al ir a segundo plano.
- `presentation/focus_timer_controller.dart`: reutiliza la medición basada en Stopwatch/Timer; se añadió una duración opcional que permite contar el descanso sin implementar un segundo reloj.
- `presentation/focus_ring_painter.dart`: extrae el mismo anillo gráfico de 02.3 y permite usarlo en ambas pantallas.
- `domain/focus_session_plan.dart`: se mantiene sin cambios. Lleva el objetivo, mensaje, foco y descanso desde 02.2.
- `test/features/focus/focus_break_test.dart`: pruebas de presentación, pausa, tareas y resultado de navegación.

## Flujo local

`02.2 Preparar` → `02.3 Enfoque` → (foco termina, descanso > 0) → `02.4 Descanso` → (tiempo de descanso termina o se pulsa Saltar) → nuevo bloque `02.3`.

`Terminar por hoy` requiere confirmación, sale del descanso y regresa a 02.2 (en esta versión). Esto **NO** implica que la sesión esté guardada ni completada en FastAPI. La pantalla de resultados 02.5 y la integración API quedan pendientes.

Si el descanso configurado es de cero minutos, no se abre 02.4: 02.3 ofrece iniciar otro bloque al terminar el tiempo.

## Recursos

- `assets/images/enfoque/descanso_fondo.png`: imagen original de Figma 02.4.
- `assets/images/enfoque/descanso_notificacion.png`: icono específico de 02.4.
- `assets/images/enfoque/volver.svg`: reutilizado de las pantallas anteriores.
- Anillo circular: `FocusRingPainter`, común a 02.3 y 02.4, en lugar de duplicar gráficos.

Los dos recursos nuevos deben descargarse **antes** de ejecutar Flutter mediante `tools/descargar_recursos_descanso.ps1`. Los enlaces son temporales. La carpeta `assets/images/enfoque/` ya está en pubspec.yaml.

## Pendientes

- Persistir sesiones y estados reales en FastAPI y PostgreSQL.
- Definir el flujo final al terminar una sesión (02.5 Resultado).
- Sincronizar datos después de salir del dispositivo, e integrar las notificaciones Android.
- Probar en diversos tamaños de pantalla y accesibilidad.
