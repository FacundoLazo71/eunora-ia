import 'package:flutter/material.dart';

import '../../../core/demo/ai_mockup.dart';
import '../../../core/demo/local_support_preferences.dart';
import '../../../core/demo/demo_personas.dart';
import '../../auth/data/local_account_store.dart';
import '../../agenda/domain/agenda_item.dart';
import '../../wellbeing/data/mood_energy_store.dart';
import '../models/pause_models.dart';
import 'pause_catalog_data.dart';

class LocalPauseSuggestion {
  const LocalPauseSuggestion(this.spec, this.reason);
  final PauseSpec spec;
  final String reason;
}

/// Local demonstration of contextual recommendations. No sensors or remote calls.
abstract final class LocalPauseSuggestions {
  static final Map<String, Map<PauseKind, int>> _choices = {};
  static final Set<String> _handled = {};

  static String _key(String account, DateTime date) =>
      '$account:${date.year}-${date.month}-${date.day}';

  static String? get _account => LocalAccountStore.shared.activeEmail;

  static void dismiss() {
    final account = _account;
    if (account != null) _handled.add(_key(account, DateTime.now()));
  }

  // Record the user's choice, not a claim that the exercise was completed.
  static void choose(PauseKind kind) {
    final account = _account;
    if (!AiMockup.enabled || account == null) return;
    final counts = _choices.putIfAbsent(account, () => {});
    counts.update(kind, (count) => count + 1, ifAbsent: () => 1);
    dismiss();
  }

  static LocalPauseSuggestion? current({
    required List<AgendaItem> items,
    required MoodEnergyEntry? latest,
    DateTime? clock,
  }) {
    final account = _account;
    final now = clock ?? DateTime.now();
    if (!AiMockup.enabled || account == null ||
        _handled.contains(_key(account, now))) {
      return null;
    }
    final persona = AiMockup.persona;
    final today = latest != null &&
        DateUtils.isSameDay(latest.recordedAt.toLocal(), now) ? latest : null;
    // Prepared histories are fictional; later choices take precedence.
    final preferred = identical(persona, DemoPersona.tania)
        ? PauseKind.breathing
        : identical(persona, DemoPersona.facundo)
        ? PauseKind.screenBreak
        : identical(persona, DemoPersona.sebastian)
        ? PauseKind.stretch : null;
    final preferences = _choices[account] ?? <PauseKind, int>{
      ?preferred: 1,
    };
    return suggest(
      now: now, items: items,
      energy: today?.energy ?? persona?.dailyEnergy.last,
      mood: today?.mood ?? persona?.dailyMood.last,
      lowSleep: AiMockup.sleepBelowUsual,
      screenMinutes: persona?.socialMinutes,
      preferences: preferences,
      support: LocalSupportPreferences.forAccount(account),
    );
  }

  static LocalSupportKind _supportKind(PauseKind kind) => switch (kind) {
    PauseKind.breathing || PauseKind.meditation => LocalSupportKind.calm,
    PauseKind.stretch || PauseKind.walk => LocalSupportKind.move,
    PauseKind.emotion || PauseKind.situation => LocalSupportKind.understand,
    PauseKind.screenBreak => LocalSupportKind.disconnect,
    _ => LocalSupportKind.clear,
  };

  static LocalPauseSuggestion? suggest({
    required DateTime now,
    required List<AgendaItem> items,
    int? energy,
    int? mood,
    bool lowSleep = false,
    int? screenMinutes,
    Map<PauseKind, int> preferences = const {},
    LocalSupportPreferences? support,
  }) {
    final seconds = (now.hour * 60 + now.minute) * 60 + now.second;
    // Do not interrupt scheduled activities or recommend a pause that overlaps
    // the next commitment. Completed tasks need no further reservation.
    var free = (86400 - seconds).clamp(0, 600).toInt();
    for (final item in items) {
      final time = item.time;
      if (item.completed || time == null ||
          !DateUtils.isSameDay(item.scheduledDate ?? now, now)) {
        continue;
      }
      final start = (time.hour * 60 + time.minute) * 60;
      final end = start + (item.durationMinutes ?? 30) * 60;
      if (seconds >= start && seconds < end) return null;
      if (start > seconds && start - seconds < free) free = start - seconds;
    }
    if (free < 60) return null;
    late final List<PauseKind> candidates;
    late final String reason;
    if (mood != null && mood <= 2) {
      candidates = [PauseKind.emotion, PauseKind.breathing, PauseKind.sensory];
      reason = 'Hoy tu ánimo está bajo.';
    } else if ((energy != null && energy <= 2) || lowSleep) {
      candidates = [PauseKind.breathing, PauseKind.stretch, PauseKind.meditation];
      reason = energy != null && energy <= 2
          ? 'Hoy tienes poca energía.' : 'Dormiste menos de lo habitual.';
    } else if (screenMinutes != null && screenMinutes >= 60) {
      candidates = [PauseKind.screenBreak, PauseKind.stretch, PauseKind.walk, PauseKind.breathing];
      reason = 'Has dedicado tiempo a las redes.';
    } else {
      return null;
    }
    PauseSpec? best;
    int? bestScore;
    for (final kind in candidates) {
      final spec = pauseSpecs.firstWhere((s) => s.kind == kind);
      if (spec.durationSeconds > free) continue;
      final score = (preferences[kind] ?? 0) +
          (support?.kindScore(_supportKind(kind)) ?? 0);
      if (bestScore == null || score > bestScore) {
        best = spec;
        bestScore = score;
      }
    }
    if (best == null) return null;
    return LocalPauseSuggestion(best,
        (preferences[best.kind] ?? 0) > 0
            ? '$reason Es una pausa habitual.'
            : (support?.selected?.contains(_supportKind(best.kind)) ?? false)
                ? '$reason Va con el apoyo que prefieres.' : reason);
  }
}
