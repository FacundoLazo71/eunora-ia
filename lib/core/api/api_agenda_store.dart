import 'package:flutter/material.dart';

import '../../features/agenda/agenda_models.dart';
import '../config/app_config.dart';
import 'api_client.dart';
import 'local_content.dart';

class ApiAgendaStore extends AgendaSessionStore {
  ApiAgendaStore(this.api, this.local) : super(seedDemo: false);
  final ApiClient api;
  final LocalContent local;
  @override
  bool get supportsLocalReplanning => false;

  @override
  Future<void> load() async {
    final loaded = <AgendaItem>[];
    for (final row in await api.list('agenda/items')) {
      final label = await local.read(
        'agenda',
        row['client_agenda_item_id'] as String,
      );
      final parts = (row['start_time'] as String?)?.split(':');
      loaded.add(
        AgendaItem(
          id: row['id'] as String,
          title: label['title'] as String? ?? 'Actividad sin texto local',
          subtitle: label['subtitle'] as String? ?? 'Actividad',
          kind: AgendaActivityKind.values.firstWhere(
            (v) => v.name == label['kind'],
            orElse: () => AgendaActivityKind.personal,
          ),
          time: parts == null
              ? null
              : TimeOfDay(
                  hour: int.parse(parts[0]),
                  minute: int.parse(parts[1]),
                ),
          completed: row['completed_at'] != null,
          scheduledDate: DateTime.parse(row['scheduled_date'] as String),
          durationMinutes: label['duration_minutes'] as int?,
          goalId: label['goal_id'] as String?,
        ),
      );
    }
    items
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Json _schedule(AgendaItem item) {
    final time = item.time;
    final start = time == null
        ? null
        : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
    final endMinutes = time == null
        ? 0
        : time.hour * 60 + time.minute + (item.durationMinutes ?? 30);
    if (endMinutes >= 24 * 60) {
      throw const ApiException(
        422,
        'La actividad debe terminar antes de medianoche.',
      );
    }
    return {
      'scheduled_date': localDate(item.scheduledDate ?? DateTime.now()),
      'time_zone': AppConfig.timeZone,
      'start_time': start,
      'end_time': time == null
          ? null
          : '${(endMinutes ~/ 60).toString().padLeft(2, '0')}:${(endMinutes % 60).toString().padLeft(2, '0')}:00',
    };
  }

  Future<void> _saveLabel(String clientId, AgendaItem item) =>
      local.write('agenda', clientId, {
        'title': item.title,
        'subtitle': item.subtitle,
        'kind': item.kind.name,
        'duration_minutes': item.durationMinutes,
        'goal_id': item.goalId,
      });

  @override
  Future<void> add(AgendaItem item) async {
    final clientId = await local.clientId('agenda', item.id);
    final schedule = _schedule(item);
    await _saveLabel(clientId, item);
    await api.request(
      'POST',
      'agenda/items',
      body: {
        ...schedule,
        'client_agenda_item_id': clientId,
        'source_kind': 'personal_activity',
        'label_kind': 'custom_local',
      },
    );
    await load();
  }

  @override
  Future<void> update(AgendaItem updated) async {
    final item = updated;
    final row = await api.request('GET', 'agenda/items/${item.id}') as Json;
    await _saveLabel(row['client_agenda_item_id'] as String, item);
    await api.request(
      'PATCH',
      'agenda/items/${item.id}',
      body: {..._schedule(item), 'is_completed': item.completed},
    );
    await load();
  }

  @override
  Future<void> remove(String id) async {
    await api.request('DELETE', 'agenda/items/$id');
    await load();
  }

  @override
  Future<void> toggleCompleted(String id) async {
    final item = items.firstWhere((i) => i.id == id);
    await api.request(
      'PATCH',
      'agenda/items/$id',
      body: {'is_completed': !item.completed},
    );
    await load();
  }
}
