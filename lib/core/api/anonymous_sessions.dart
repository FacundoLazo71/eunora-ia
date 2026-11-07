part of 'api_client.dart';

class SessionRecoveryException extends ApiException {
  const SessionRecoveryException(String message) : super(null, message);
}

/// One durable journal serializes creation, recovery, rotation and revocation.
/// A failed request never authorizes replacing an existing credential.
class AnonymousSessions extends ChangeNotifier {
  AnonymousSessions(
    this.transport,
    this.store, {
    this.noticeVersion = 'privacy-v1',
  });

  final ApiTransport transport;
  final CredentialStore store;
  final String noticeVersion;
  Future<void> _tail = Future.value();
  String? _token;
  String? _profileId;
  bool _unavailable = false;

  String? get profileId => _profileId;
  bool get canStartNew => _unavailable;

  /// Local partition only; this does not authenticate or authorize HTTP requests.
  Future<String?> localProfileId() async {
    final saved = await _read();
    if (saved?['revoked'] == true || saved?['revocation_pending'] == true) {
      throw const SessionRecoveryException('La sesión está cerrada.');
    }
    return saved?['profile_id'] as String?;
  }

  Future<T> _serial<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return result;
  }

  Future<Json?> _read() async {
    final saved = await store.read();
    if (saved == null) return null;
    try {
      final value = jsonDecode(saved);
      if (value is! Json ||
          value['token'] is! String ||
          (value['token'] as String).isEmpty ||
          (value['profile_id'] != null &&
              (value['profile_id'] is! String ||
                  (value['profile_id'] as String).isEmpty)) ||
          (value['pending_rotation'] != null &&
              (value['pending_rotation'] is! String ||
                  (value['pending_rotation'] as String).isEmpty))) {
        throw const FormatException();
      }
      return value;
    } on FormatException {
      _unavailable = true;
      throw const SessionRecoveryException(
        'No pudimos leer la credencial guardada. Se conservó sin reemplazarla.',
      );
    }
  }

  Future<bool> restore() => _serial(() async {
    if (await _read() == null) return false;
    await _checkedConnect();
    return true;
  });

  Future<String> connect() => _serial(_checkedConnect);

  Future<String> _checkedConnect() async {
    try {
      return await _connect();
    } on ApiException catch (error) {
      if (error.status == 401) _unavailable = true;
      rethrow;
    }
  }

  String _profile(dynamic response, String field, [String? expected]) {
    final id = response is Json ? response[field] : null;
    if (id is! String || id.isEmpty || (expected != null && id != expected)) {
      throw const SessionRecoveryException(
        'El servidor no confirmó la misma sesión. Conservamos tu credencial para reintentar.',
      );
    }
    return id;
  }

  Future<String> _activate(String token, String profileId) async {
    await store.write(
      jsonEncode({
        'token': token,
        'profile_id': profileId,
        'notice_version': noticeVersion,
      }),
    );
    _token = token;
    _profileId = profileId;
    _unavailable = false;
    return token;
  }

  Future<String> _connect() async {
    if (_token != null) return _token!;
    var saved = await _read();
    if (saved?['revocation_pending'] == true) {
      await _completeRevocation(saved!);
      saved = await _read();
    }
    if (saved?['revoked'] == true) {
      _unavailable = true;
      throw const SessionRecoveryException(
        'Esta sesión fue cerrada. Los datos del servidor no se han borrado, pero sin otra credencial no podrás recuperarlos.',
      );
    }
    if (saved?['pending_rotation'] != null) return _recoverRotation(saved!);
    if (saved == null) {
      saved = {'token': newSessionToken(), 'notice_version': noticeVersion};
      await store.write(jsonEncode(saved));
    }
    final token = saved['token'] as String;
    final profileId = saved['profile_id'] as String?;
    if (profileId != null) {
      final profile = await transport.send('GET', 'sessions/me', token: token);
      return _activate(token, _profile(profile, 'id', profileId));
    }
    final created = await transport.send(
      'POST',
      'sessions/anonymous',
      body: {
        'privacy_notice_acknowledged': true,
        'privacy_notice_version': saved['notice_version'] ?? noticeVersion,
        'client_session_token': token,
      },
    );
    return _activate(token, _profile(created, 'profile_id'));
  }

  Future<void> rotate() => _serial(() async {
    final existing = await _read();
    if (existing?['pending_rotation'] != null) {
      await _recoverRotation(existing!);
      return;
    }
    await _checkedConnect();
    final saved = (await _read())!;
    final pending = {...saved, 'pending_rotation': newSessionToken()};
    await store.write(jsonEncode(pending));
    _token = null;
    await _recoverRotation(pending);
  });

  Future<String> _recoverRotation(Json saved) async {
    final next = saved['pending_rotation'] as String;
    final expected = saved['profile_id'] as String;
    try {
      final profile = await transport.send('GET', 'sessions/me', token: next);
      return await _activate(next, _profile(profile, 'id', expected));
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
    }
    try {
      final rotated = await transport.send(
        'POST',
        'sessions/me/rotate',
        token: saved['token'] as String,
        body: {'new_session_token': next},
      );
      return await _activate(next, _profile(rotated, 'profile_id', expected));
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
      // A previous request may have committed after the first recovery GET.
      final profile = await transport.send('GET', 'sessions/me', token: next);
      return _activate(next, _profile(profile, 'id', expected));
    }
  }

  Future<void> revoke() => _serial(() async {
    var saved = await _read();
    if (saved?['revoked'] == true) return;
    if (saved?['revocation_pending'] != true) {
      await _checkedConnect();
      saved = {...(await _read())!, 'revocation_pending': true};
      await store.write(jsonEncode(saved));
    }
    _token = null;
    await _completeRevocation(saved!);
  });

  Future<void> _completeRevocation(Json saved) async {
    try {
      await transport.send(
        'DELETE',
        'sessions/me',
        token: saved['token'] as String,
      );
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
    }
    await store.write(
      jsonEncode({...saved, 'revocation_pending': false, 'revoked': true}),
    );
    _token = null;
    _unavailable = true;
    if (saved['revoked'] != true) notifyListeners();
  }

  void invalidate() {
    _token = null;
    _unavailable = true;
    notifyListeners();
  }

  /// Called only after explicit confirmation on the unavailable-session screen.
  Future<void> startNew() => _serial(() async {
    if (!_unavailable) {
      throw StateError('The current credential must not be discarded.');
    }
    await store.delete();
    _token = null;
    _profileId = null;
    _unavailable = false;
  });

  Future<void> forgetDeletedProfile() => _serial(() async {
    await store.delete();
    _token = null;
    _profileId = null;
    _unavailable = false;
  });
}
