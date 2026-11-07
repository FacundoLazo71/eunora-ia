import 'dart:convert';

import 'package:eunora/core/api/api_client.dart';
import 'package:eunora/core/api/api_focus_preparation.dart';
import 'package:eunora/core/api/api_focus_sessions.dart';
import 'package:eunora/core/api/api_repositories.dart';
import 'package:eunora/core/api/local_content.dart';
import 'package:eunora/features/focus/data/in_memory_focus_task_completion_store.dart';
import 'package:eunora/features/focus/domain/focus_preparation.dart';
import 'package:eunora/features/focus/domain/focus_session_plan.dart';
import 'package:eunora/features/home/domain/home_dashboard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.dart' show MemoryCredentials;

const sessionId = '00000000-0000-4000-8000-000000000001';
const activityId = '00000000-0000-4000-8000-000000000002';
const goalId = '00000000-0000-4000-8000-000000000003';
const taskId = '00000000-0000-4000-8000-000000000004';

FocusSessionPlan focusPlan({
  bool withTask = false,
  int focus = 30,
  int rest = 5,
}) => FocusSessionPlan(
  preparation: FocusPreparation(
    activity: withTask
        ? AgendaActivity(
            id: activityId,
            startsAt: DateTime.utc(2026),
            title: 'Título privado',
            category: AgendaCategory.study,
            completed: false,
          )
        : null,
    goalId: withTask ? goalId : null,
    steps: withTask
        ? const [FocusStep(id: taskId, title: 'Tarea privada')]
        : const [],
    suggestedFocusMinutes: focus,
    suggestedBreakMinutes: rest,
  ),
  focusMinutes: focus,
  breakMinutes: rest,
  quietNotificationsRequested: false,
  message: 'Mensaje privado',
);

/// Stateful wire fake: checks owner headers and exact replay bodies, rather than
/// replacing the repository, journal or elapsed-time calculation under test.
class FocusServer {
  String profile = 'profile';
  int? authStatus;
  DateTime time = DateTime.utc(2026, 11, 7, 10);
  bool offline = false;
  String? loseResponse;
  int? rejectEvent;
  Json? session;
  final events = <Json>[];
  final requests = <http.Request>[];
  final replayBodies = <String, String>{};
  final replayEvents = <String, Json>{};
  bool taskCompleted = false;

  http.Response response(Object value, [int status = 200]) => http.Response(
    jsonEncode(value),
    status,
    headers: {'content-type': 'application/json'},
  );

  Json get current {
    var seconds = 0;
    for (var i = 0; i < events.length; i++) {
      if (events[i]['phase_after'] != 'work') continue;
      final end = i + 1 < events.length
          ? DateTime.parse(events[i + 1]['occurred_at'] as String)
          : time;
      seconds += end
          .difference(DateTime.parse(events[i]['occurred_at'] as String))
          .inSeconds;
    }
    return {...session!, 'effective_duration_seconds': seconds};
  }

  Future<http.Response> send(http.Request request) async {
    requests.add(request);
    if (offline) throw http.ClientException('offline');
    final path = request.url.path.replaceFirst('/api/v1/', '');
    if (path == 'sessions/anonymous') {
      return response({'profile_id': profile}, 201);
    }
    expect(request.headers['Authorization'], startsWith('Bearer bd_'));
    if (path == 'sessions/me') {
      return response({'id': profile}, authStatus ?? 200);
    }
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Json;
    if (path == 'focus-sessions' && request.method == 'POST') {
      final key = body['client_focus_id'] as String;
      if (replayBodies.containsKey(key)) {
        expect(request.body, replayBodies[key]);
        return response(current);
      }
      expect(session, isNull);
      replayBodies[key] = request.body;
      session = {
        ...body,
        'id': sessionId,
        'started_at': time.toIso8601String(),
        'ended_at': null,
        'outcome': 'active',
        'phase': 'work',
        'timing_version': 'focus-v1',
      };
      events.add({
        'id': 'event-0',
        'client_event_id': key,
        'action': 'start',
        'phase_after': 'work',
        'occurred_at': time.toIso8601String(),
        'sequence': 0,
      });
      if (loseResponse == 'start') {
        loseResponse = null;
        throw http.ClientException('lost');
      }
      return response(current, 201);
    }
    if (path == 'focus-sessions/active') {
      return session == null || session!['outcome'] != 'active'
          ? response({}, 404)
          : response(current);
    }
    if (path == 'focus-sessions/$sessionId') return response(current);
    if (path == 'focus-sessions/$sessionId/events' && request.method == 'GET') {
      return response(events);
    }
    if (path == 'focus-sessions/$sessionId/events' &&
        request.method == 'POST') {
      if (rejectEvent != null) return response({}, rejectEvent!);
      final key = body['client_event_id'] as String;
      if (replayEvents.containsKey(key)) {
        expect(request.body, replayBodies[key]);
        return response(replayEvents[key]!);
      }
      final phase = switch ((session!['phase'], body['action'])) {
        ('work', 'pause') => 'paused_work',
        ('paused_work', 'resume') => 'work',
        ('work', 'start_rest') => 'rest',
        ('rest', 'pause') => 'paused_rest',
        ('paused_rest', 'resume') => 'rest',
        ('rest', 'end_rest') => 'work',
        _ => throw StateError('Invalid wire transition: $body / $session'),
      };
      final at = DateTime.parse(body['occurred_at'] as String);
      expect(at.isAfter(time), isFalse);
      expect(
        at.isBefore(DateTime.parse(events.last['occurred_at'] as String)),
        isFalse,
      );
      final event = {
        ...body,
        'id': 'event-${events.length}',
        'phase_after': phase,
        'sequence': events.length,
      };
      events.add(event);
      session!['phase'] = phase;
      replayBodies[key] = request.body;
      replayEvents[key] = event;
      if (loseResponse == 'event') {
        loseResponse = null;
        throw http.ClientException('lost');
      }
      return response(event, 201);
    }
    if (path == 'focus-sessions/$sessionId/finish') {
      final key = body['client_finish_id'] as String;
      if (replayBodies.containsKey(key)) {
        expect(request.body, replayBodies[key]);
        return response(current);
      }
      replayBodies[key] = request.body;
      session!.addAll({
        'outcome': body['outcome'],
        'ended_at': body['ended_at'],
        'phase': 'ended',
      });
      events.add({
        ...body,
        'id': 'event-${events.length}',
        'action': body['outcome'],
        'occurred_at': body['ended_at'],
        'phase_after': 'ended',
        'sequence': events.length,
      });
      if (loseResponse == 'finish') {
        loseResponse = null;
        throw http.ClientException('lost');
      }
      return response(current);
    }
    if (path == 'goals/$goalId/tasks/$taskId' && request.method == 'PATCH') {
      taskCompleted = body['is_completed'] as bool;
      return response({'id': taskId});
    }
    if (path == 'agenda/items/$activityId') {
      return response({
        'id': activityId,
        'client_agenda_item_id': 'agenda-client',
        'goal_task_id': taskId,
      });
    }
    if (path == 'goals') {
      return response([
        {'id': goalId, 'client_goal_id': 'goal-client'},
      ]);
    }
    if (path == 'goals/$goalId/tasks') {
      return response([
        {
          'id': taskId,
          'client_task_id': 'task-client',
          'completed_at': taskCompleted ? time.toIso8601String() : null,
        },
      ]);
    }
    if (path == 'focus-sessions') {
      return response(session == null ? [] : [current]);
    }
    if (path == 'agenda/day') {
      return response({'scheduled_items': [], 'unscheduled_items': []});
    }
    if (path == 'habits/daily-summary') {
      return response({'completed_habits': 0, 'total_habits': 0});
    }
    if (path == 'guiding-intentions/current') return response({}, 404);
    throw StateError('Unexpected ${request.method} $path');
  }
}

class FocusHarness {
  FocusHarness(
    this.server, {
    MemoryCredentials? credentials,
    String baseUrl = 'http://focus/api/v1',
  }) {
    this.credentials = credentials ?? MemoryCredentials();
    final transport = ApiTransport(
      baseUrl: baseUrl,
      client: MockClient(server.send),
    );
    api = ApiClient(transport, AnonymousSessions(transport, this.credentials));
    local = LocalContent(api);
    goals = ApiGoalsRepository(api, local);
    sessions = ApiFocusSessions(
      api,
      local,
      goals,
      tasks,
      now: () => server.time,
    );
  }
  final FocusServer server;
  late final MemoryCredentials credentials;
  late final ApiClient api;
  late final LocalContent local;
  late final ApiGoalsRepository goals;
  late final ApiFocusSessions sessions;
  final tasks = InMemoryFocusTaskCompletionStore();
}

class FailingFocusContent extends LocalContent {
  FailingFocusContent(super.api);
  @override
  Future<void> write(String kind, String id, Json value) async {
    if (kind == 'focus') throw StateError('disk unavailable');
    await super.write(kind, id, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('storage failure sends no focus operation and cannot claim a running session', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    final focus = ApiFocusSessions(
      h.api,
      FailingFocusContent(h.api),
      h.goals,
      h.tasks,
    );
    await expectLater(focus.start(focusPlan()), throwsA(isA<StateError>()));
    expect(focus.exists, isFalse);
    expect(server.session, isNull);
  });

  test('Home shows effective focus confirmed by API rather than wall-clock duration', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan());
    server.time = server.time.add(const Duration(minutes: 10));
    await h.sessions.event('pause');
    server.time = server.time.add(const Duration(minutes: 5));
    await h.sessions.finish();
    final home = ApiHomeRepository(
      h.api,
      h.local,
      ApiIntentionRepository(h.api, h.local),
      focusSessions: h.sessions,
    );
    expect(
      (await home.loadToday()).metrics.focusDuration,
      const Duration(minutes: 10),
    );
  });

  test('lost start response reuses its UUID after process recreation; private text stays local', () async {
    final server = FocusServer()..loseResponse = 'start';
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan(withTask: true));
    expect(h.sessions.pending, isTrue);
    final restored = FocusHarness(server, credentials: h.credentials);
    await restored.sessions.restore();
    expect(restored.sessions.pending, isFalse);
    expect(restored.sessions.plan.title, 'Título privado');
    expect(restored.sessions.plan.message, 'Mensaje privado');
    expect(server.events, hasLength(1));
    final starts = server.requests.where(
      (r) => r.method == 'POST' && r.url.path.endsWith('/focus-sessions'),
    );
    expect(starts, hasLength(2));
    expect(starts.first.body, starts.last.body);
    expect(starts.first.body, isNot(contains('privad')));
    expect(jsonDecode(starts.first.body)['agenda_item_id'], activityId);
  });

  test('10 work + 5 pause + 10 work survives offline restart as 1200 effective seconds', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan());
    server.time = server.time.add(const Duration(minutes: 10));
    server.offline = true;
    await h.sessions.event('pause');
    server.time = server.time.add(const Duration(minutes: 5));
    final restarted = FocusHarness(server, credentials: h.credentials);
    await restarted.sessions.restore();
    expect(restarted.sessions.phase, 'paused_work');
    expect(restarted.sessions.workElapsed.inSeconds, 600);
    await restarted.sessions.event('resume');
    server.time = server.time.add(const Duration(minutes: 10));
    await restarted.sessions.finish();
    expect(restarted.sessions.workElapsed.inSeconds, 1200);
    expect(restarted.sessions.pending, isTrue);
    server.offline = false;
    await restarted.sessions.retry();
    expect(restarted.sessions.pending, isFalse);
    expect(server.events.map((e) => e['action']), [
      'start',
      'pause',
      'resume',
      'completed',
    ]);
    expect(server.current['effective_duration_seconds'], 1200);
  });

  for (final kind in ['event', 'finish']) {
    test(
      'lost $kind response replays once with unchanged key and timestamp',
      () async {
        final server = FocusServer();
        final h = FocusHarness(server);
        await h.sessions.start(focusPlan());
        server.time = server.time.add(const Duration(minutes: 1));
        server.loseResponse = kind;
        if (kind == 'event') {
          await h.sessions.event('pause');
        } else {
          await h.sessions.finish();
        }
        expect(h.sessions.pending, isTrue);
        server.time = server.time.add(const Duration(minutes: 1));
        final restarted = FocusHarness(server, credentials: h.credentials);
        await restarted.sessions.restore();
        expect(restarted.sessions.pending, isFalse);
        expect(server.events, hasLength(2));
        expect(restarted.sessions.workElapsed.inMinutes, 1);
      },
    );
  }

  test('process death settles the work deadline and paused rest without inventing work', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan(focus: 10, rest: 5));
    server.time = server.time.add(const Duration(hours: 1));
    final restarted = FocusHarness(server, credentials: h.credentials);
    await restarted.sessions.restore();
    expect(restarted.sessions.workElapsed.inMinutes, 10);
    expect(restarted.sessions.restElapsed.inMinutes, 5);
    expect(restarted.sessions.phase, 'paused_rest');
    expect(restarted.sessions.completedBlocks, 1);
    await restarted.sessions.retry();
    expect(restarted.sessions.completedBlocks, 1);
    expect(server.events, hasLength(3));
    await restarted.sessions.nextBlock();
    expect(restarted.sessions.phase, 'work');
    expect(restarted.sessions.blockElapsed, Duration.zero);
    server.time = server.time.add(const Duration(minutes: 2));
    expect(restarted.sessions.workElapsed.inMinutes, 12);
  });

  test('rest pause and resume never adds work time', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan(focus: 10, rest: 5));
    server.time = server.time.add(const Duration(minutes: 10));
    await h.sessions.settleDeadline();
    server.time = server.time.add(const Duration(minutes: 2));
    await h.sessions.event('pause');
    server.time = server.time.add(const Duration(minutes: 20));
    await h.sessions.event('resume');
    server.time = server.time.add(const Duration(minutes: 1));
    expect(h.sessions.restElapsed.inMinutes, 3);
    expect(h.sessions.workElapsed.inMinutes, 10);
  });

  test('409 retains conflicting operation and blocks new actions; retry is not success', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan());
    server.rejectEvent = 409;
    await h.sessions.event('pause');
    expect(h.sessions.blocked, isTrue);
    await h.sessions.retry();
    expect(h.sessions.pending, isTrue);
    await expectLater(h.sessions.event('resume'), throwsA(isA<ApiException>()));
    await expectLater(
      h.sessions.start(focusPlan()),
      throwsA(isA<ApiException>()),
    );
    expect(server.events, hasLength(1));
  });

  test(
    'archived legacy focus keeps unknown timing and remains finishable',
    () async {
      final server = FocusServer();
      final h = FocusHarness(server);
      await h.sessions.start(focusPlan());
      server.session!['timing_version'] = null;
      server.events.clear();
      await h.sessions.restore();
      expect(h.sessions.timingKnown, isFalse);
      expect(h.sessions.progress().durationKnown, isFalse);
      await h.sessions.finish(abandoned: true);
      expect(server.session!['outcome'], 'abandoned');
    },
  );

  test('completed focus does not auto-complete tasks; explicit check updates real GoalTask', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan(withTask: true));
    await h.sessions.finish();
    expect(server.taskCompleted, isFalse);
    await h.sessions.toggleTask(taskId);
    expect(server.taskCompleted, isTrue);
    expect(h.sessions.progress().isStepCompleted(taskId), isTrue);
    expect(server.requests.last.body, '{"is_completed":true}');
  });

  test(
    'preparation resolves owned task, persisted title, and local message',
    () async {
      final server = FocusServer();
      final h = FocusHarness(server);
      await h.api.sessions.connect();
      await h.local.write('tasks', 'task-client', {'title': 'Tarea privada'});
      final repository = ApiFocusPreparationRepository(
        h.api,
        h.local,
        h.goals,
        h.tasks,
      );
      final activity = focusPlan(withTask: true).preparation.activity!;
      await repository.saveMessage(
        activity: activity,
        message: 'Mensaje privado',
      );
      final prepared = await repository.load(activity: activity);
      expect(prepared.goalId, goalId);
      expect(prepared.steps.single.id, taskId);
      expect(prepared.steps.single.title, 'Tarea privada');
      expect(prepared.personalMessage, 'Mensaje privado');
      expect(
        server.requests.where((r) => r.method == 'POST'),
        hasLength(1),
      ); // anonymous session only
    },
  );

  test(
    'another API partition cannot restore the previous focus journal',
    () async {
      final server = FocusServer();
      final h = FocusHarness(server);
      await h.sessions.start(focusPlan());
      final other = FocusHarness(FocusServer(), baseUrl: 'http://other/api/v1');
      await other.sessions.restore();
      expect(other.sessions.exists, isFalse);
    },
  );

  test('backward clock is rejected before persisting a new event', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan());
    server.time = server.time.subtract(const Duration(seconds: 1));
    await expectLater(h.sessions.event('pause'), throwsA(isA<ApiException>()));
    expect(h.sessions.pending, isFalse);
    expect(server.events, hasLength(1));
  });

  test('explicit conflict recovery fetches server state before discarding pending changes', () async {
    final server = FocusServer();
    final h = FocusHarness(server);
    await h.sessions.start(focusPlan());
    server.rejectEvent = 409;
    await h.sessions.event('pause');
    server.offline = true;
    await expectLater(
      h.sessions.recoverServerState(),
      throwsA(isA<ApiException>()),
    );
    expect(h.sessions.pending, isTrue);
    server.offline = false;
    await h.sessions.recoverServerState();
    expect(h.sessions.pending, isFalse);
    expect(h.sessions.phase, 'work');
    expect(h.sessions.blocked, isFalse);
    expect(server.events, hasLength(1));
  });

  test('another profile on the same API does not receive the saved focus or private labels', () async {
    final h = FocusHarness(FocusServer());
    await h.sessions.start(focusPlan(withTask: true));
    final other = FocusHarness(FocusServer()..profile = 'other');
    await other.sessions.restore();
    expect(other.sessions.exists, isFalse);
    expect(await other.local.read('focus', 'session'), isEmpty);
  });

  test(
    'corrupt local journal is preserved and cannot be replaced by a new start',
    () async {
      final h = FocusHarness(FocusServer());
      await h.local.write('focus', 'session', {'version': 99});
      await expectLater(h.sessions.restore(), throwsA(isA<ApiException>()));
      await expectLater(
        h.sessions.start(focusPlan()),
        throwsA(isA<ApiException>()),
      );
      expect(await h.local.read('focus', 'session'), {'version': 99});
      expect(h.server.events, isEmpty);
    },
  );
}
