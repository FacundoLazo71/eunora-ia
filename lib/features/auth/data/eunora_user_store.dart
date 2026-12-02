import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Estado único de la identidad visible en la aplicación.
///
/// Hoy se persiste localmente. Cuando se conecte el backend, esta clase puede
/// delegar la lectura y escritura a un repositorio sin cambiar las pantallas.
class EunoraUserStore extends ChangeNotifier {
  EunoraUserStore({
    String? initialDisplayName,
    bool initialHasAccount = false,
    this.persist = true,
  }) : _savedDisplayName =
           initialDisplayName == null || initialDisplayName.trim().isEmpty
           ? null
           : initialDisplayName.trim(),
       _hasAccount = initialHasAccount {
    ready = persist ? _restore() : Future<void>.value();
  }

  static final EunoraUserStore shared = EunoraUserStore();

  static const _displayNameKey = 'eunora.display_name';
  static const _hasAccountKey = 'eunora.has_account';

  final bool persist;
  late final Future<void> ready;
  String? _savedDisplayName;
  bool _hasAccount;
  int _revision = 0;
  bool _sessionEnded = false;

  String get displayName => _savedDisplayName ?? 'Alex';
  String? get savedDisplayName => _savedDisplayName;
  bool get hasAccount => _hasAccount;
  bool get sessionEnded => _sessionEnded;

  void setDisplayName(String value) {
    final normalized = _normalizeName(value);

    if (normalized.isEmpty || normalized == _savedDisplayName) {
      return;
    }

    _savedDisplayName = normalized;
    _revision++;
    notifyListeners();
    _save();
  }

  String _normalizeName(String value) {
    return value
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  void setHasAccount(bool value) {
    if (value == _hasAccount && !_sessionEnded) return;
    _sessionEnded = false;
    _hasAccount = value;
    _revision++;
    notifyListeners();
    _save();
  }

  /// Señala explícitamente la salida, incluso si se estaba usando sin cuenta.
  void endLocalSession() {
    _sessionEnded = true;
    _hasAccount = false;
    _revision++;
    notifyListeners();
    _save();
  }

  Future<void> _restore() async {
    final revisionBeforeLoad = _revision;
    try {
      final preferences = await SharedPreferences.getInstance();
      if (revisionBeforeLoad != _revision) return;
      final storedName = preferences.getString(_displayNameKey)?.trim();
      final storedAccount = preferences.getBool(_hasAccountKey);
      var changed = false;
      if (storedName != null &&
          storedName.isNotEmpty &&
          storedName != _savedDisplayName) {
        _savedDisplayName = storedName;
        changed = true;
      }
      if (storedAccount != null && storedAccount != _hasAccount) {
        _hasAccount = storedAccount;
        changed = true;
      }
      if (changed) notifyListeners();
    } catch (_) {
      // En tests o plataformas sin plugin se conserva el valor en memoria.
    }
  }

  Future<void> _save() async {
    if (!persist) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      final name = _savedDisplayName;
      if (name == null) {
        await preferences.remove(_displayNameKey);
      } else {
        await preferences.setString(_displayNameKey, name);
      }
      await preferences.setBool(_hasAccountKey, _hasAccount);
    } catch (_) {
      // La UI sigue funcionando aunque la persistencia no esté disponible.
    }
  }
}
