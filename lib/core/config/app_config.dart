/// Separa los ambientes sin introducir condicionales de demostración en UI.
/// Ejecutar: flutter run --dart-define=EUNORA_DATA_MODE=empty
/// Por defecto conserva el contenido de muestra para validar Figma.
abstract final class AppConfig {
  static const dataMode = String.fromEnvironment(
    'EUNORA_DATA_MODE',
    defaultValue: 'demo',
  );
}
