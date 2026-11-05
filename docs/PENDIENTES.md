# Pendientes de Eunora Frontend

## Prioridad 0 · Estabilidad

- Ejecutar `dart format lib test`.
- Confirmar que `flutter analyze` finalice sin problemas.
- Confirmar que todos los tests sean exitosos.
- Confirmar compilación Android mediante `flutter build apk --debug`.
- Mantener verde el workflow Flutter CI.
- Eliminar archivos duplicados u obsoletos que no sean importados.

## Prioridad 1 · Infraestructura de integración

- Crear un cliente HTTP común para `/api/v1`.
- Normalizar errores `401`, `403`, `404`, `409`, `422`, `429`, `500` y `503`.
- Agregar automáticamente `Authorization: Bearer <token>`.
- Guardar el token opaco mediante almacenamiento seguro.
- Configurar URL y timeout mediante `--dart-define`.
- Incorporar un modo de datos `api` en `AppDependencies`.
- Restaurar y validar la sesión al iniciar la aplicación.
- Implementar rotación y revocación de sesión.

## Prioridad 2 · Adaptadores remotos

- Sesión anónima: `/sessions`.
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

## Prioridad 3 · Arquitectura

- Evitar que las páginas creen repositorios `Demo` o `Empty`.
- Entregar todas las dependencias mediante `AppDependencies`.
- Crear contratos para Agenda, Sesiones, Mood/Energy, Profile, Privacy y Exercises.
- Separar DTOs de API de los modelos utilizados por la interfaz.
- Sustituir errores genéricos por excepciones tipadas.
- Reducir imports entre páginas de distintas features.
- Centralizar progresivamente la navegación entre features.
- Mantener el dominio independiente de widgets y tipos de Flutter cuando sea posible.

## Prioridad 4 · Mantenibilidad

- Dividir páginas o widgets que superen aproximadamente 600 líneas cuando vuelvan a modificarse.
- Agregar pruebas para autenticación, almacenamiento seguro y cliente HTTP.
- Agregar pruebas de mapeo entre respuestas JSON y modelos de dominio.
- Agregar pruebas de sesión expirada y errores del backend.
- Actualizar documentación al integrar cada endpoint.

## Seguridad

- No almacenar tokens en `SharedPreferences`.
- No registrar cuerpos completos que puedan contener datos personales.
- No incluir tokens en logs, mensajes de error o capturas.
- Solicitar consentimiento antes de enviar métricas de uso.
- Mantener separación por propietario en todas las solicitudes autenticadas.