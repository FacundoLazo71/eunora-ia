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
api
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

El modo `api` conecta los adaptadores HTTP con FastAPI y usa sesión anónima real.
Consulta [P-02: sesión anónima](docs/SESION_ANONIMA_P02.md) y
[pruebas de integración](docs/INTEGRACION_API.md). Las cuentas demo no se muestran
en el recorrido API; no hay recuperación entre dispositivos en esta versión.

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

El recorrido API guarda la credencial y sus operaciones pendientes en almacenamiento
seguro mediante `SecureCredentialStore`. `SharedPreferences` conserva texto privado
local de los adaptadores, separado por servidor/perfil; no contiene el Bearer.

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

El modo API conecta sesión anónima persistente y adaptadores de intención, objetivos,
tareas, hábitos, mensajes y agenda básica. P-02 completa recuperación, rotación y
revocación de sesión. [P-05 conecta foco y recuperación](docs/FOCO_API_P05.md).
[P-06 alinea objetivos, tareas y hábitos](docs/OBJETIVOS_HABITOS_P06.md).
Captura de uso, analítica completa y los demás
pendientes se entregan por separado; las pruebas con mocks no certifican Android real.
