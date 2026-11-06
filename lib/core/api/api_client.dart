import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

String newClientId() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

String newSessionToken() {
  final random = Random.secure();
  return 'bd_${base64Url.encode(List.generate(32, (_) => random.nextInt(256))).replaceAll('=', '')}';
}

class ApiException implements Exception {
  const ApiException(this.status, this.message);
  final int? status;
  final String message;
  @override
  String toString() => message;
}

abstract class CredentialStore {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> delete();
}

class ApiTransport {
  ApiTransport({required String baseUrl, http.Client? client})
    : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
      client = client ?? http.Client();
  final String baseUrl;
  final http.Client client;

  Future<dynamic> send(
    String method,
    String path, {
    Json? body,
    String? token,
  }) async {
    final request = http.Request(method, Uri.parse('$baseUrl/$path'));
    request.headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    http.Response response;
    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException(
        null,
        'El servidor tardó demasiado. Intenta nuevamente.',
      );
    } on http.ClientException {
      throw const ApiException(
        null,
        'No pudimos conectar con el servidor. Revisa tu conexión.',
      );
    }
    final dynamic data;
    try {
      data = response.body.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(
        response.statusCode,
        'El servidor devolvió una respuesta no válida.',
      );
    }
    if (response.statusCode >= 400) {
      if (response.statusCode == 401) {
        throw const ApiException(
          401,
          'La sesión ya no está disponible. Vuelve a iniciar sesión.',
        );
      }
      throw ApiException(
        response.statusCode,
        'No pudimos completar la operación (${response.statusCode}).',
      );
    }
    return data;
  }
}

/// Persists the credential before POST so a lost response can be retried safely.
/// A rejected active session is never silently replaced with another profile.
class AnonymousSessions {
  AnonymousSessions(
    this.transport,
    this.store, {
    this.noticeVersion = 'privacy-v1',
  });
  final ApiTransport transport;
  final CredentialStore store;
  final String noticeVersion;
  String? _token;
  String? _profileId;
  Future<String>? _connecting;

  String? get profileId => _profileId;
  Future<bool> restore() async {
    final saved = await store.read();
    if (saved == null || (jsonDecode(saved) as Json)['profile_id'] == null) {
      return false;
    }
    await connect();
    return true;
  }

  Future<String> connect() {
    if (_token != null) return Future.value(_token);
    return _connecting ??= _connect().whenComplete(() => _connecting = null);
  }

  Future<String> _connect() async {
    final saved = await store.read();
    final credential = saved == null
        ? <String, dynamic>{}
        : jsonDecode(saved) as Json;
    final token = credential['token'] as String? ?? newSessionToken();
    if (credential['profile_id'] != null) {
      final profile =
          await transport.send('GET', 'sessions/me', token: token) as Json;
      _profileId = profile['id'] as String;
    } else {
      await store.write(jsonEncode({'token': token}));
      final created = await transport.send(
        'POST',
        'sessions/anonymous',
        body: {
          'privacy_notice_acknowledged': true,
          'privacy_notice_version': noticeVersion,
          'client_session_token': token,
        },
      ) as Json;
      _profileId = created['profile_id'] as String;
      await store.write(jsonEncode({'token': token, 'profile_id': _profileId}));
    }
    _token = token;
    return token;
  }

  Future<void> forgetDeletedProfile() async {
    _token = null;
    _profileId = null;
    await store.delete();
  }
}

class ApiClient {
  ApiClient(this.transport, this.sessions);
  final ApiTransport transport;
  final AnonymousSessions sessions;

  Future<dynamic> request(String method, String path, {Json? body}) async =>
      transport.send(method, path, body: body, token: await sessions.connect());

  Future<List<Json>> list(String path) async {
    final result = <Json>[];
    var offset = 0;
    while (true) {
      final separator = path.contains('?') ? '&' : '?';
      final page = (await request(
        'GET',
        '$path${separator}limit=100&offset=$offset',
      ) as List).cast<Json>();
      result.addAll(page);
      if (page.length < 100) return result;
      offset += page.length;
    }
  }
}
