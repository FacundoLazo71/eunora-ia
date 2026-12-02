import 'package:shared_preferences/shared_preferences.dart';

/// Acceso local con nombre, sin correo ni contraseña.
/// Esta sesión es distinta de una cuenta registrada.
abstract final class LocalAnonymousSessionStore {
  static const _key = 'eunora.local.anonymous_display_name.v1';
  static bool _active = false;
  static bool get isActive => _active;

  static Future<String?> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key)?.trim();
    _active = value != null && value.isNotEmpty;
    return _active ? value : null;
  }

  static Future<void> save(String name) async {
    final normalized = name.trim();
    if (normalized.isEmpty) throw ArgumentError('Se necesita un nombre');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, normalized);
    _active = true;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    _active = false;
  }
}
