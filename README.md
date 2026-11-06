# Eunora · Entrega 03.12–03.15

## Conexión local con FastAPI

Esta rama incluye el modo `EUNORA_DATA_MODE=api` para pruebas web sin Android
Studio. Véase [integración, ejecución y límites](docs/INTEGRACION_API.md).

Rama de referencia: `dev/facundo` · commit consultado `6464870a8bedffbd17d6b2a4e0009ab1c7373aa8`.
Figma: `02 · App Screens / 03 · Estadísticas`.

## Árbol de archivos

```text
lib/
├── app/app_dependencies.dart                         REEMPLAZO COMPLETO
└── features/analytics/
    ├── analytics_messages_page.dart                  NUEVO · 03.12
    ├── analytics_message_editor_page.dart            NUEVO · 03.13
    ├── analytics_interventions_page.dart             NUEVO · 03.14
    ├── analytics_intervention_detail_page.dart       NUEVO · 03.15
    ├── data/
    │   ├── demo_messages_interventions_repository.dart NUEVO
    │   └── empty_messages_interventions_repository.dart NUEVO
    └── domain/messages_interventions.dart            NUEVO

integracion/
├── main.dart.fragment
├── analytics_page.dart.fragment
├── analytics_progress_page.dart.fragment
└── pubspec_assets.txt

docs/
├── ARQUITECTURA.md
├── CHANGELOG.md
└── PENDIENTES.md

test/features/analytics/messages_interventions_repository_test.dart
```

## Integración local

1. Copia las carpetas `lib/features/analytics/...` nuevas respetando las rutas.
2. Reemplaza `lib/app/app_dependencies.dart` por el incluido.
3. Aplica los fragmentos de `integracion/` en `main.dart`, `analytics_page.dart` y `analytics_progress_page.dart`. Son bloques puntuales, no reemplazos completos de esos archivos.
4. Actualiza los tres documentos de `docs/` con las versiones incluidas.
5. No se modifica `pubspec.yaml`: los directorios de assets usados ya están declarados.
6. Ejecuta:

```powershell
dart format lib/app lib/features/analytics test/features/analytics
flutter analyze
flutter test
```

## Flujos

- 03.6 “Mis mensajes / Ver todos” abre 03.12.
- 03.12 “Crear mensaje” abre 03.13; guardar vuelve a 03.12 y refresca la lista.
- Switch activa/desactiva mensajes; lápiz abre edición.
- 03.6 “Intervenciones / Ver todas” abre 03.14.
- Filtros actualizan la lista; tocar una tarjeta abre 03.15.
- En 03.15 se puede consultar la información usada, volver a la lista o marcar la sugerencia como aceptada nuevamente.

## Datos

03.13 consulta la intención vigente en `HomeRepository` y los objetivos en `GoalsRepository`. Mensajes e intervenciones comparten una instancia de `MessagesInterventionsRepository`.

Los ejemplos de Figma se cargan solo en modo demo. No son datos reales del usuario. El modo empty devuelve listas vacías. La persistencia es temporal en memoria: aún no hay endpoints de mensajes/intervenciones conectados en la rama consultada.

## Límites y validación

La acción “Repetir actividad” de 03.15 actualiza el registro a aceptado nuevamente; no inicia la pausa porque el flujo 06 no existe todavía en la rama consultada. No se modificó GitHub. No se ejecutó Flutter en el entorno de generación: valida localmente con los comandos anteriores y comparte cualquier error para ajustar los archivos exactos.


## Corrección de sintaxis (31-10-2026)

Esta versión corrige los cierres de listas/widgets en los `build()` de 03.12,
03.13, 03.14 y 03.15, que provocaban `Expected to find ']'` y
`Expected to find ')'`. También reemplaza los parámetros `__` y `___` de
`errorBuilder` por comodines `_` para eliminar `unnecessary_underscores`.

Se ajustó además `_information()` para esperar el `showModalBottomSheet`
explícitamente y se esperan las recargas posteriores a la navegación.

La verificación estructural de delimitadores de los archivos Dart del paquete
quedó equilibrada. Este entorno no tiene Flutter/Dart SDK instalado, por lo que
no se afirma que `flutter analyze` o `flutter test` hayan sido ejecutados aquí.
