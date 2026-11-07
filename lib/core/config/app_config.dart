/// Configuración obtenida mediante `--dart-define`.
abstract final class AppConfig {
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

  /// Android Emulator accede al localhost del computador mediante 10.0.2.2.
  ///
  /// En un dispositivo físico debe proporcionarse la IP local:
  /// --dart-define=EUNORA_API_BASE_URL=http://192.168.1.10:8000/api/v1
  static const apiBaseUrl = String.fromEnvironment(
    'EUNORA_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const apiTimeoutSeconds = int.fromEnvironment(
    'EUNORA_API_TIMEOUT_SECONDS',
    defaultValue: 20,
  );

  static const apiTimeout = Duration(seconds: apiTimeoutSeconds);
}
