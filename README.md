# Eunora

Aplicación móvil de bienestar digital desarrollada en Flutter. Eunora apoya la gestión de intenciones, foco, hábitos, agenda, pausas conscientes, bienestar y uso responsable de la tecnología.

## Tecnologías

- Flutter y Dart
- FastAPI
- PostgreSQL
- API REST bajo `/api/v1`
- GitHub Actions para formato, análisis, pruebas y compilación Android

## Estructura principal

```text
lib/
├── main.dart
├── app/
│   ├── app_dependencies.dart
│   ├── eunora_app.dart
│   └── eunora_shell.dart
├── core/
│   ├── config/
│   ├── network/
│   ├── storage/
│   └── theme/
├── features/
│   ├── agenda/
│   ├── analytics/
│   ├── auth/
│   ├── focus/
│   ├── goals/
│   ├── habits/
│   ├── home/
│   ├── intentions/
│   ├── messages_interventions/
│   ├── onboarding/
│   ├── pause/
│   ├── profile/
│   └── wellbeing/
└── shared/
    └── widgets/
```

Cada feature separa, según corresponda:

- `domain/`: modelos y contratos.
- `data/`: implementaciones demo, locales o remotas.
- `pages/`: pantallas.
- `widgets/`: componentes visuales.
- Archivo barrel de la feature para centralizar exports.

## Modos de datos

Actualmente se encuentran disponibles:

```text
demo
empty
```

El modo se selecciona con `EUNORA_DATA_MODE`.

Ejecutar con datos demo:

```powershell
flutter run --dart-define=EUNORA_DATA_MODE=demo
```

Ejecutar con estados vacíos:

```powershell
flutter run --dart-define=EUNORA_DATA_MODE=empty
```

El modo remoto `api` se incorporará al conectar los adaptadores HTTP con FastAPI.

## Backend

El backend se ejecuta de manera independiente. No es necesario que ambos repositorios estén dentro de una misma carpeta.

URL esperada para Android Emulator:

```text
http://10.0.2.2:8000/api/v1
```

La URL puede configurarse al ejecutar Flutter:

```powershell
flutter run `
  --dart-define=EUNORA_API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Para un dispositivo físico debe utilizarse la IP local del computador que ejecuta FastAPI.

## Sesiones

El backend utiliza sesiones anónimas con token opaco y encabezado:

```text
Authorization: Bearer <session_token>
```

Los tokens deben persistirse mediante almacenamiento seguro. `SharedPreferences` solo se utiliza para información local no sensible.

## Validación

Antes de subir cambios:

```powershell
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

El workflow de GitHub ejecuta automáticamente estas comprobaciones en `main` y ramas `dev/**`.

## Documentación

La documentación complementaria se encuentra en `docs/`:

- `ARQUITECTURA.md`
- `NAVEGACION.md`
- `PENDIENTES.md`
- `CHANGELOG.md`
- Documentos técnicos de cada flujo implementado

## Estado de integración

La interfaz y los contratos de repositorio están implementados para los flujos principales. La siguiente etapa consiste en agregar adaptadores HTTP, sesión anónima segura, DTOs y mapeo de errores para conectar Flutter con FastAPI sin incorporar solicitudes HTTP directamente en los widgets.