import 'dart:convert';

import 'package:eunora/core/api/api_client.dart';
import 'package:eunora/features/wellbeing/data/mood_energy_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.dart' show MemoryCredentials;

class WellbeingServer {
  final requests = <http.Request>[];
  final rows = <String, Json>{};
  bool active = false, losePut = false, offline = false, loseDelete = false;
  bool badAck = false;
  int? failure;
  String profile = 'profile-a';
  String grant = '2026-11-10T12:00:00Z';
  http.Response json(Object? data, [int status = 200]) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json'},
  );

  Future<http.Response> send(http.Request request) async {
    requests.add(request);
    if (offline) throw http.ClientException('offline');
    final path = request.url.path.replaceFirst('/api/v1/', '');
    if (path == 'sessions/anonymous') return json({'profile_id': profile}, 201);
    if (path == 'sessions/me') return json({'id': profile});
    if (path == 'privacy/consents') {
      return json([
        {
          'consent_type': 'wellbeing_history',
          'is_active': active,
          'is_current': true,
          'last_action': active ? 'granted' : null,
          'required_notice_version': 'wellbeing-v1',
          'occurred_at': active ? grant : null,
        },
      ]);
    }
    if (path == 'privacy/consent-events') {
      active = (jsonDecode(request.body) as Json)['action'] == 'granted';
      return json({}, 201);
    }
    if (path == 'wellbeing-check-ins') {
      final offset = int.parse(request.url.queryParameters['offset'] ?? '0');
      return json(rows.values.skip(offset).take(100).toList());
    }
    if (failure != null) return json({}, failure!);
    final id = path.split('/').last;
    if (request.method == 'DELETE') {
      rows.remove(id);
      if (loseDelete) {
        loseDelete = false;
        throw http.ClientException('lost delete');
      }
      return http.Response('', 204);
    }
    final body = jsonDecode(request.body) as Json;
    rows.putIfAbsent(id, () => {'id': id, ...body});
    if (losePut) {
      losePut = false;
      throw http.ClientException('lost put');
    }
    return json({...rows[id]!, if (badAck) 'mood': 1}, 201);
  }
}

class Harness {
  final server = WellbeingServer();
  late final ApiClient api;
  late MoodEnergyStore store;
  Harness() {
    final transport = ApiTransport(
      baseUrl: 'http://localhost/api/v1',
      client: MockClient(server.send),
    );
    api = ApiClient(
      transport,
      AnonymousSessions(transport, MemoryCredentials()),
    );
    restart();
  }
  void restart() => store = MoodEnergyStore(api: api);
  Future<void> share() => store.save(
    mood: 4,
    energy: 2,
    note: 'NOTA PRIVADA',
    share: true,
    noticeVersion: 'wellbeing-v1',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<Harness> setup() async {
    final h = Harness();
    await h.api.sessions.connect();
    return h;
  }

  test(
    'local refusal survives restart and sends no wellbeing requests',
    () async {
      final h = await setup();
      h.server.requests.clear();
      h.server.offline = true;
      await h.store.save(mood: 5, energy: 3, note: 'privada');
      h.restart();
      await h.store.load();
      expect(h.store.latest!.mood, 5);
      expect(h.store.latest!.note, 'privada');
      expect(h.server.requests, isEmpty);
    },
  );

  test(
    'lost upload replays exact UUID/payload after restart; note never leaves',
    () async {
      final h = await setup();
      h.server.losePut = true;
      await h.share();
      expect(h.store.latest!.pending, true);
      h.restart();
      await h.store.retrySync();
      expect(h.store.latest!.synced, true);
      final puts = h.server.requests.where((r) => r.method == 'PUT').toList();
      expect(puts.length, 2);
      expect(puts[0].url, puts[1].url);
      expect(puts[0].body, puts[1].body);
      expect(h.server.rows.length, 1);
      expect((jsonDecode(puts[0].body) as Json).keys.toSet(), {
        'recorded_at',
        'time_zone',
        'mood',
        'energy',
      });
      expect(
        h.server.requests.any((r) => r.body.contains('NOTA PRIVADA')),
        false,
      );
      expect(h.store.latest!.note, 'NOTA PRIVADA');
    },
  );

  test(
    'revocation cancels pending values without regrant or later silent upload',
    () async {
      final h = await setup();
      h.server.losePut = true;
      await h.share();
      h.server.active = false;
      h.server.requests.clear();
      h.restart();
      await h.store.retrySync();
      expect(h.store.latest!.pending, false);
      expect(
        h.server.requests.any((r) => r.method == 'PUT' || r.method == 'POST'),
        false,
      );
      h.server.active = true;
      await h.store.retrySync();
      expect(h.server.requests.any((r) => r.method == 'PUT'), false);
    },
  );

  test(
    'new grant shares only selected record, never historical local entries',
    () async {
      final h = await setup();
      await h.store.save(mood: 1, energy: 1);
      await h.share();
      expect(h.server.rows.length, 1);
      expect(h.store.entries.first.synced, false);
    },
  );

  for (final status in [401, 403, 409, 422, 429, 503]) {
    test(
      'HTTP $status preserves local data and never marks an upload confirmed',
      () async {
        final h = await setup();
        h.server.failure = status;
        await h.share();
        expect(h.store.latest!.synced, false);
        expect(h.store.latest!.note, 'NOTA PRIVADA');
        expect(h.store.latest!.pending, true);
      },
    );
  }

  test('bad acknowledgement remains pending', () async {
    final h = await setup();
    h.server.badAck = true;
    await h.share();
    expect(h.store.latest!.pending, true);
    h.server.badAck = false;
    await h.store.retrySync();
    expect(h.store.latest!.synced, true);
  });

  test('a new grant cannot revive an old pending upload', () async {
    final h = await setup();
    h.server.losePut = true;
    await h.share();
    h.server.requests.clear();
    h.server.grant = '2026-11-10T13:00:00Z';
    h.restart();
    await h.store.retrySync();
    expect(h.store.latest!.pending, false);
    expect(h.server.requests.any((r) => r.method == 'PUT'), false);
    // The lost response may have left a row remotely. Deletion must still cover it.
    final id = h.store.latest!.id!;
    await h.store.remove(id);
    expect(h.server.rows, isEmpty);
  });

  test(
    'lost delete persists tombstone and cannot restore row on history refresh',
    () async {
      final h = await setup();
      await h.share();
      final id = h.store.latest!.id!;
      h.server.loseDelete = true;
      await h.store.remove(id);
      h.restart();
      await h.store.load();
      expect(h.store.entries, isEmpty);
      await h.store.retrySync();
      expect(h.server.rows, isEmpty);
      expect(h.server.requests.where((r) => r.method == 'DELETE').length, 2);
    },
  );

  test(
    'local export excludes notes by default and includes them only on request',
    () async {
      final store = MoodEnergyStore(persistenceKey: 'local');
      await store.save(mood: 3, energy: 3, note: 'privada');
      expect(await store.exportJson(), isNot(contains('privada')));
      expect(await store.exportJson(includeNotes: true), contains('privada'));
      final restarted = MoodEnergyStore(persistenceKey: 'local');
      await restarted.load();
      expect(restarted.latest!.note, 'privada');
      await restarted.remove(restarted.latest!.id!);
      await store.load();
      expect(store.entries, isEmpty);
    },
  );

  test(
    'history paginates and merges by UUID preserving own private note',
    () async {
      final h = await setup();
      await h.share();
      for (var i = 0; i < 101; i++) {
        h.server.rows['remote-$i'] = {
          'id': 'remote-$i',
          'recorded_at': DateTime.now().toUtc().toIso8601String(),
          'time_zone': 'UTC',
          'mood': 2,
          'energy': 3,
        };
      }
      await h.store.refreshHistory();
      expect(h.store.entries.length, 102);
      await h.store.refreshHistory();
      expect(h.store.entries.length, 102);
      expect(
        h.store.entries.where((e) => e.note != null).single.note,
        'NOTA PRIVADA',
      );
    },
  );
}
