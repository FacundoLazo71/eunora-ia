# Correcciones — Enfoque 02.2 y 02.3

## 02.2 · Preparar sesión
- Los tiempos de Clásico, Equilibrado y Profundo se almacenan en un mapa local editable por nombre del preset.
- Al personalizar un preset se actualizan los minutos seleccionados **y** su texto visible; otros presets conservan sus propios valores.
- Al cambiar la actividad dentro de 02.2 se conserva la duración que el usuario eligió mientras la pantalla esté abierta.
- La recomendación «Eunora te sugiere» sigue siendo independiente del tiempo seleccionado (proviene del repositorio).
- Se completó la función `_customizeDuration`, que había quedado sin una llave de cierre tras una edición parcial.

## 02.3 · Temporizador
- «Ver más» y «Ver menos» usan un único control `InkWell` que incluye el texto y está por encima de la lista desplegada.
- La lista solo aparece cuando hay tareas y el usuario la expande; no se cambia la lógica de cronometraje.

## Alcance y límites
- Los presets se mantienen durante la vida de la pantalla; **no** quedan guardados tras reiniciar la aplicación ni al volver a crear 02.2.
- La sesión es local; no se registra en FastAPI/PostgreSQL.
- La validación con `flutter analyze`, `flutter test` y el emulador debe ejecutarse en el entorno Flutter local antes del commit.
