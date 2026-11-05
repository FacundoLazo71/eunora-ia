# Pendientes de Eunora Frontend

## Estado validado

- Estructura organizada por features.
- Modos locales `demo` y `empty`.
- Cliente HTTP común creado.
- Errores HTTP representados mediante `ApiException`.
- Encabezado Bearer centralizado mediante `AuthInterceptor`.
- Almacenamiento seguro disponible mediante `SecureSessionStorage`.
- URL y timeout configurables mediante `--dart-define`.
- Stores compartidos centralizados en `AppDependencies`.
- Formato, análisis, tests y compilación Android validados por CI.

## Integración futura con backend

- Confirmar con Sebastián los contratos definitivos antes de implementar cada endpoint.
- Crear un contrato y repositorio para la sesión anónima.
- Crear, recuperar, rotar y revocar la sesión.
- Incorporar el modo `api` en `AppDependencies`.
- Crear DTOs separados de los modelos usados por la interfaz.
- Crear implementaciones `Remote*Repository` dentro de `data/`.
- Mapear errores del backend a excepciones de frontend.
- Mantener las solicitudes HTTP fuera de páginas y widgets.

## Endpoints que deberán validarse

- Sesión anónima: `/sessions/anonymous`.
- Recuperación de sesión: `/sessions/me`.
- Intenciones: `/intentions` y `/guiding-intentions`.
- Sesiones de foco: `/focus-sessions`.
- Agenda: `/agenda`.
- Objetivos y tareas: `/goals`.
- Hábitos y completados: `/habits`.
- Mensajes personales: `/personal-messages`.
- Intervenciones, respuestas y feedback: `/interventions`.
- Métricas de uso: `/usage-metrics`.
- Analítica semanal: `/summaries/weekly`.
- Perfil y preferencias: `/profiles/me`.
- Privacidad y consentimientos: `/privacy`.
- Ejercicios y pausas: `/exercises`.

## Pruebas futuras

- Mapeo entre DTOs y modelos de dominio.
- Creación y recuperación de sesión.
- Rotación y revocación de sesión.
- Sesión expirada.
- Respuestas `401`, `403`, `404`, `409`, `422`, `429` y `503`.
- Reintentos controlados cuando corresponda.
- Integración de repositorios remotos con FastAPI.

## Seguridad

- No almacenar tokens en `SharedPreferences`.
- No registrar tokens ni cuerpos con datos personales.
- No incluir tokens en mensajes de error o capturas.
- Solicitar consentimiento antes de enviar métricas de uso.
- Utilizar HTTPS en producción.
- Mantener separación por propietario en todas las solicitudes autenticadas.

## Preparación para release

- Definir el `applicationId` oficial.
- Definir la firma Android de release.
- Configurar la URL HTTPS de producción.
- Revisar permisos Android definitivos.