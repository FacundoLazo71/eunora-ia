import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show parseHttpDate;

part 'anonymous_sessions.dart';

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
  const ApiException(this.status, this.message, {this.retryAfter});
  final int? status;
  final String message;
  final Duration? retryAfter;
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
        retryAfter: _retryAfter(response.headers['retry-after']),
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
        retryAfter: _retryAfter(response.headers['retry-after']),
      );
    }
    return data;
  }

  Duration? _retryAfter(String? value) {
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    if (seconds != null) return Duration(seconds: seconds < 0 ? 0 : seconds);
    try {
      final wait = parseHttpDate(value).difference(DateTime.now().toUtc());
      return wait.isNegative ? Duration.zero : wait;
    } on FormatException {
      return null;
    }
  }
}

class ApiClient {
  ApiClient(this.transport, this.sessions);
  final ApiTransport transport;
  final AnonymousSessions sessions;

  Future<dynamic> request(
    String method,
    String path, {
    Json? body,
    String? expectedProfileId,
  }) async {
    try {
      final token = await sessions.connect();
      if (expectedProfileId != null &&
          sessions.profileId != expectedProfileId) {
        throw const SessionRecoveryException(
          'El perfil cambió; conservamos el envío en su sesión original.',
        );
      }
      return await transport.send(method, path, body: body, token: token);
    } on ApiException catch (error) {
      if (error.status == 401) sessions.invalidate();
      rethrow;
    }
  }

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
