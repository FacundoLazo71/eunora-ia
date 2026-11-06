/// Separa los ambientes sin introducir condicionales de demostración en UI.
/// Ejecutar: flutter run --dart-define=EUNORA_DATA_MODE=empty
/// Por defecto conserva el contenido de muestra para validar Figma.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'EUNORA_API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );
  static const privacyNoticeVersion = String.fromEnvironment(
    'EUNORA_PRIVACY_NOTICE_VERSION',
    defaultValue: 'privacy-v1',
  );
  static const timeZone = String.fromEnvironment(
    'EUNORA_TIME_ZONE',
    defaultValue: 'America/Santiago',
  );
  static const dataMode = String.fromEnvironment(
    'EUNORA_DATA_MODE',
    defaultValue: 'demo',
  );
}
