import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// Personal labels stay on this device and are partitioned by API and profile.
class LocalContent {
  LocalContent(this.api);
  final ApiClient api;
  Future<void> _writing = Future.value();

  Future<String> _key() async {
    final profile = await api.sessions.localProfileId();
    if (profile == null) await api.sessions.connect();
    return 'eunora.content.${api.transport.baseUrl}.${profile ?? api.sessions.profileId}';
  }

  Future<Json> read(String kind, String id) async {
    await _writing;
    return _read(kind, id);
  }

  Future<Json> _read(String kind, String id) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString('${await _key()}.$kind.$id');
    return raw == null ? {} : jsonDecode(raw) as Json;
  }

  Future<void> write(String kind, String id, Json value) {
    final operation = _writing.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.setString(
        '${await _key()}.$kind.$id',
        jsonEncode(value),
      )) {
        throw StateError(
          'No pudimos guardar el contenido en este dispositivo.',
        );
      }
    });
    _writing = operation.catchError((Object _) {});
    return operation;
  }

  Future<String> clientId(String kind, String localId) async {
    final saved = await read('client_ids', '$kind.$localId');
    if (saved['id'] != null) return saved['id'] as String;
    final id = newClientId();
    await write('client_ids', '$kind.$localId', {'id': id});
    return id;
  }
}

bool isServerId(String id) => RegExp(
  r'^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$',
).hasMatch(id);

String localDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
