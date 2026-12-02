import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_anonymous_session_store.dart';

/// Identidad local para el recorrido sin conexión del prototipo.
/// No es un servicio de autenticación remoto ni sincroniza entre dispositivos.
class LocalAccount {
  const LocalAccount({
    required this.email,
    required this.displayName,
    this.isPrepared = false,
  });

  final String email;
  final String displayName;
  /// Las cuentas de ejemplo contienen un historial anterior al registro actual.
  final bool isPrepared;
}

class LocalAccountException implements Exception {
  const LocalAccountException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Almacén de cuentas verificables en el dispositivo. Mantiene la contraseña
/// fuera de la UI y guarda únicamente su resumen SHA-256 con sal individual.
/// Para producción debe sustituirse por el servicio de identidad del backend.
class LocalAccountStore {
  LocalAccountStore({this.seedAccounts = true});

  static final LocalAccountStore shared = LocalAccountStore();
  static const _accountsKey = 'eunora.local.accounts.v1';
  static const _activeEmailKey = 'eunora.local.active_email.v1';

  final bool seedAccounts;
  final Map<String, _SavedAccount> _accounts = {};
  SharedPreferences? _preferences;
  Future<void>? _loading;
  String? _activeEmail;

  String? get activeEmail => _activeEmail;
  LocalAccount? get activeAccount => _accounts[_activeEmail]?.publicAccount;
  Future<void> get ready => _loading ??= _load();

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static String _newSalt() {
    final random = Random.secure();
    return List<int>.generate(24, (_) => random.nextInt(256))
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  static String _digest(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  _SavedAccount _makeAccount(String name, String email, String password,
      {String? salt, bool prepared = false}) {
    final actualSalt = salt ?? _newSalt();
    return _SavedAccount(
      displayName: name.trim(),
      email: normalizeEmail(email),
      salt: actualSalt,
      hash: _digest(actualSalt, password),
      prepared: prepared,
    );
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    _preferences = preferences;
    final raw = preferences.getString(_accountsKey);
    if (raw != null) {
      try {
        final rows = jsonDecode(raw) as List<dynamic>;
        for (final value in rows) {
          final account = _SavedAccount.fromJson(value as Map<String, dynamic>);
          _accounts[account.email] = account;
        }
      } on FormatException {
        throw const LocalAccountException(
          'No se pudieron leer tus cuentas guardadas.',
        );
      } on TypeError {
        throw const LocalAccountException(
          'No se pudieron leer tus cuentas guardadas.',
        );
      }
    }
    // Agregar los nuevos perfiles también en instalaciones que ya tenían
    // cuentas guardadas (sin cambiar contraseñas ni nombres existentes).
    if (seedAccounts) {
      var added = false;
      for (final account in [
        _makeAccount('Camila Torres', 'camila.torres@eunora.cl',
            'Eunora2026!', salt: 'eunora-seed-camila-v1', prepared: true),
        _makeAccount('Nicolás Pérez', 'nicolas.perez@eunora.cl',
            'Eunora2026!', salt: 'eunora-seed-nicolas-v1', prepared: true),
        _makeAccount('Facundo Lazo', 'facundolazo71@gmail.com',
            'Eunora2026!', salt: 'eunora-seed-facundo-v1', prepared: true),
        _makeAccount('Tania Soto', 'tania.dp.soto@gmail.com',
            'Eunora2026!', salt: 'eunora-seed-tania-v1', prepared: true),
        _makeAccount('Sebastián Cortés', 'sebastiancortes98@gmail.com',
            'Eunora2026!', salt: 'eunora-seed-sebastian-v1', prepared: true),
      ]) {
        final existing = _accounts[account.email];
        if (existing == null) {
          _accounts[account.email] = account;
          added = true;
        } else if (!existing.prepared &&
            _isPersonalizedDemoEmail(account.email)) {
          // Si ese correo ya se registró con otra contraseña, preservarla.
          // Únicamente se habilitan los datos de presentación solicitados.
          _accounts[account.email] = existing.copyWith(prepared: true);
          added = true;
        }
      }
      if (added) await _saveAccounts();
    }
    final current = preferences.getString(_activeEmailKey);
    _activeEmail = current != null && _accounts.containsKey(current)
        ? current
        : null;
  }

  static bool _isPersonalizedDemoEmail(String email) =>
      email == 'facundolazo71@gmail.com' ||
      email == 'tania.dp.soto@gmail.com' ||
      email == 'sebastiancortes98@gmail.com';

  Future<void> _saveAccounts() async {
    await _preferences!.setString(
      _accountsKey,
      jsonEncode(_accounts.values.map((value) => value.toJson()).toList()),
    );
  }

  Future<void> _saveSession() async {
    if (_activeEmail == null) {
      await _preferences!.remove(_activeEmailKey);
    } else {
      await _preferences!.setString(_activeEmailKey, _activeEmail!);
    }
  }

  Future<LocalAccount?> restore() async {
    await ready;
    return activeAccount;
  }

  Future<LocalAccount> register(
    String displayName,
    String email,
    String password,
  ) async {
    await ready;
    final normalized = normalizeEmail(email);
    if (displayName.trim().isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized) ||
        password.length < 6) {
      throw const LocalAccountException('Revisa los datos de tu cuenta.');
    }
    if (_accounts.containsKey(normalized)) {
      throw const LocalAccountException(
        'Ya existe una cuenta con este correo. Inicia sesión.',
      );
    }
    final account = _makeAccount(displayName, normalized, password);
    _accounts[normalized] = account;
    await _saveAccounts();
    _activeEmail = normalized;
    await _saveSession();
    await LocalAnonymousSessionStore.clear();
    return account.publicAccount;
  }

  Future<LocalAccount> signIn(String email, String password) async {
    await ready;
    final normalized = normalizeEmail(email);
    final account = _accounts[normalized];
    if (account == null) {
      throw const LocalAccountException(
        'No existe una cuenta con ese correo electrónico.',
      );
    }
    if (_digest(account.salt, password) != account.hash) {
      throw const LocalAccountException('La contraseña es incorrecta.');
    }
    _activeEmail = normalized;
    await _saveSession();
    await LocalAnonymousSessionStore.clear();
    return account.publicAccount;
  }

  Future<void> updateDisplayName(String name) async {
    await ready;
    final current = _accounts[_activeEmail];
    if (current == null || name.trim().isEmpty) return;
    _accounts[current.email] = current.copyWith(displayName: name.trim());
    await _saveAccounts();
  }

  Future<void> signOut() async {
    await ready;
    _activeEmail = null;
    await _saveSession();
  }
}

class _SavedAccount {
  const _SavedAccount({
    required this.displayName,
    required this.email,
    required this.salt,
    required this.hash,
    this.prepared = false,
  });

  final String displayName;
  final String email;
  final String salt;
  final String hash;
  final bool prepared;

  LocalAccount get publicAccount => LocalAccount(
    email: email,
    displayName: displayName,
    isPrepared: prepared,
  );

  _SavedAccount copyWith({String? displayName, bool? prepared}) => _SavedAccount(
    displayName: displayName ?? this.displayName,
    email: email,
    salt: salt,
    hash: hash,
    prepared: prepared ?? this.prepared,
  );

  Map<String, dynamic> toJson() => {
    'name': displayName,
    'email': email,
    'salt': salt,
    'password_hash': hash,
    'prepared': prepared,
  };

  factory _SavedAccount.fromJson(Map<String, dynamic> json) => _SavedAccount(
    displayName: json['name'] as String,
    email: json['email'] as String,
    salt: json['salt'] as String,
    hash: json['password_hash'] as String,
    prepared: json['prepared'] == true,
  );
}
