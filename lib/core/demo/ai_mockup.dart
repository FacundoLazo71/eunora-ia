import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../theme/eunora_tokens.dart';
import '../theme/eunora_typography.dart';
import '../../features/auth/data/local_account_store.dart';
import 'demo_personas.dart';
import '../../features/agenda/domain/agenda_item.dart';
import '../../features/agenda/domain/contextual_agenda_plan.dart';
import '../../features/wellbeing/data/mood_energy_store.dart';

/// Conceptual UI only. No inference, remote calls or real health data.
abstract final class AiMockup {
  static const enabled = AppConfig.dataMode == 'demo';
  static bool get prepared => LocalAccountStore.shared.activeAccount?.isPrepared ?? false;
  static DemoPersona? get persona => DemoPersona.forEmail(LocalAccountStore.shared.activeEmail);
  static final Map<String, Set<String>> _permissions = {};
  static final Map<String, DateTime> _healthUpdates = {};
  static String? get _account => LocalAccountStore.shared.activeEmail;
  static bool get hasAccount => _account != null;
  static final changes = ValueNotifier<int>(0);
  static Set<String> get permissions => Set.unmodifiable(_permissions[_account] ?? <String>{});
  static bool get connected => permissions.isNotEmpty;
  static void setPermissions(Set<String> value) {
    final account = _account;
    if (account == null) return;
    _permissions[account] = value.intersection(healthTypes.toSet());
    if (_permissions[account]!.isEmpty) {
      _healthUpdates.remove(account);
    } else {
      _healthUpdates[account] = DateTime.now();
    }
    changes.value++;
  }
  static DateTime? get healthUpdatedAt => connected ? _healthUpdates[_account] : null;
  static void refreshHealth() {
    final account = _account;
    if (account == null || !connected) return;
    _healthUpdates[account] = DateTime.now();
    changes.value++;
  }
  static int get sleepMinutes => identical(persona, DemoPersona.tania) ? 335 : identical(persona, DemoPersona.sebastian) ? 370 : 410;
  static String formatSleep(int minutes) => '${minutes ~/ 60} h ${minutes % 60} min';
  static String get sleepLabel => formatSleep(sleepMinutes);

  // Seven previous nights, separate from last night's sample. Fictional data
  // for the prepared profiles; new accounts have no personal baseline yet.
  static List<int> get previousSleepMinutes {
    if (identical(persona, DemoPersona.tania)) return const [440, 455, 450, 460, 435, 465, 445];
    if (identical(persona, DemoPersona.facundo)) return const [420, 435, 440, 425, 430, 445, 425];
    if (identical(persona, DemoPersona.sebastian)) return const [390, 405, 400, 395, 410, 385, 400];
    return const [];
  }
  static int? get sleepAverageMinutes {
    if (!permissions.contains('Sueño')) return null;
    final nights = previousSleepMinutes;
    if (nights.length < 3) return null;
    return (nights.reduce((a, b) => a + b) / nights.length).round();
  }
  static bool get sleepBelowUsual => permissions.contains('Sueño') &&
      AgendaPlanContext.sleepRequiresRest(sleepMinutes, sleepAverageMinutes);

  // Keep the choice per account and calendar day, not per widget instance.
  // Session-local, like the agenda and wearable connection in this backup.
  static final Set<String> _handledRest = {};
  static String? restRecommendationKey({DateTime? day}) {
    final account = _account;
    if (account == null) return null;
    final date = DateUtils.dateOnly(day ?? DateTime.now());
    return '$account:${date.year}-${date.month}-${date.day}';
  }
  static bool get visibleRestRecommendation => enabled && sleepBelowUsual &&
      !_handledRest.contains(restRecommendationKey());
  static void dismissRestRecommendation({String? key}) {
    final target = key ?? restRecommendationKey();
    if (target != null && _handledRest.add(target)) changes.value++;
  }
  static void restoreRestRecommendation(String key) {
    if (_handledRest.remove(key)) changes.value++;
  }
  // The energy recommendation is acknowledged only after an actual plan change.
  static final Set<String> _handledEnergy = {};
  static bool get visibleEnergyRecommendation => enabled && prepared &&
      !_handledEnergy.contains(restRecommendationKey());
  static void dismissEnergyRecommendation(String key) {
    if (_handledEnergy.add(key)) changes.value++;
  }
  static void restoreEnergyRecommendation(String key) {
    if (_handledEnergy.remove(key)) changes.value++;
  }
  static String get stepsLabel => identical(persona, DemoPersona.tania) ? '4.200 pasos' : '6.350 pasos';
  static String get heartLabel => identical(persona, DemoPersona.tania) ? '68 lpm' : '65 lpm';
  static const healthTypes = ['Sueño', 'Actividad física', 'Frecuencia cardíaca'];
  static String get sleepReason {
    final average = sleepAverageMinutes;
    if (average == null) return '';
    return 'Dormiste $sleepLabel (habitual: ${formatSleep(average)}). ¿Prefieres un día más liviano?';
  }
  static List<AgendaItem> _planned(List<AgendaItem> items, DateTime day) => items.where((i) => !i.completed && i.time != null && DateUtils.isSameDay(i.scheduledDate ?? DateTime.now(), day)).toList();
  static bool _flexible(AgendaItem i) => i.goalId != null && i.source != AgendaSource.habit;
  static int _start(AgendaItem i) => i.time!.hour * 60 + i.time!.minute;
  static bool _overlap(AgendaItem x, AgendaItem y) => _start(x) < _start(y) + (y.durationMinutes ?? 30) && _start(y) < _start(x) + (x.durationMinutes ?? 30);
  static AgendaItem? _conflictingTask(List<AgendaItem> planned) {
    for (var a = 0; a < planned.length; a++) {
      for (var b = a + 1; b < planned.length; b++) {
        final x = planned[a], y = planned[b];
        if (_overlap(x, y)) {
          if (_flexible(x)) return x;
          if (_flexible(y)) return y;
        }
      }
    }
    return null;
  }
  static AgendaItem? suggestedAgendaTask(List<AgendaItem> items, DateTime day) {
    final planned = _planned(items, day);
    final conflict = _conflictingTask(planned);
    if (conflict != null) return conflict;
    final candidates = planned.where(_flexible).toList()
      ..sort((a, b) => (b.durationMinutes ?? 30).compareTo(a.durationMinutes ?? 30));
    return candidates.firstOrNull;
  }
  static String? overloadReason(List<AgendaItem> items, DateTime day, MoodEnergyEntry? entry) {
    if (!DateUtils.isSameDay(day, DateTime.now())) return null;
    final planned = _planned(items, day);
    if (!planned.any(_flexible)) return null;
    if (_conflictingTask(planned) != null) return 'Dos actividades coinciden en el horario.';
    final energy = entry != null && DateUtils.isSameDay(entry.recordedAt.toLocal(), day) ? entry.energy : persona?.dailyEnergy.last;
    final work = planned.fold<int>(0, (sum, i) => sum + (i.durationMinutes ?? 30));
    final lowSleep = sleepBelowUsual;
    if (work >= 120 && ((energy != null && energy <= 2) || lowSleep)) {
      return energy != null && energy <= 2 ? 'Tienes varias actividades pendientes y poca energía.' : 'Dormiste menos de lo habitual y tienes varias actividades pendientes.';
    }
    if (work > 360) return 'Tienes más de seis horas de actividades pendientes.';
    return null;
  }
  static final Set<String> _hiddenOverload = {};
  static String _overloadKey(List<AgendaItem> items, DateTime day) => '${_account ?? "anonymous"}:${day.year}-${day.month}-${day.day}:${items.where((i) => !i.completed && i.time != null && DateUtils.isSameDay(i.scheduledDate ?? DateTime.now(), day)).map((i) => '${i.id}/${i.time}/${i.durationMinutes}').join("|")}';
  static String? visibleOverload(List<AgendaItem> items, DateTime day, MoodEnergyEntry? entry) => _hiddenOverload.contains(_overloadKey(items, day)) ? null : overloadReason(items, day, entry);
  static void dismissOverload(List<AgendaItem> items, DateTime day) {
    _hiddenOverload.add(_overloadKey(items, day));
    changes.value++;
  }
}

/// Reusable card for all simulated recommendations, preserving Eunora tokens.
class AiSuggestionCard extends StatefulWidget {
  const AiSuggestionCard({super.key, required this.title, required this.body, this.action, this.onAction, this.secondaryAction, this.onSecondary, this.compactTypography = false});
  final String title, body;
  final bool compactTypography;
  final String? action, secondaryAction;
  final VoidCallback? onAction, onSecondary;
  @override
  State<AiSuggestionCard> createState() => _AiSuggestionCardState();
}
class _AiSuggestionCardState extends State<AiSuggestionCard> {
  bool _hidden = false;
  @override
  void didUpdateWidget(covariant AiSuggestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title || oldWidget.body != widget.body) _hidden = false;
  }
  @override
  Widget build(BuildContext context) => _hidden ? const SizedBox.shrink() : Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: EunoraTokens.purple50, border: Border.all(color: EunoraTokens.purple300), borderRadius: BorderRadius.circular(EunoraTokens.radiusLg)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Image.asset('assets/icons/decorative/sparkles.png', width: 22, height: 22, fit: BoxFit.contain), const SizedBox(width: 8), Expanded(child: Text(widget.title, style: EunoraTypography.sectionTitleStyle.copyWith(color: EunoraTokens.ink, fontSize: widget.compactTypography ? 12 : null)))]),
      const SizedBox(height: 6),
      Text(widget.body, style: EunoraTypography.bodyStyle.copyWith(color: EunoraTokens.textSecondary, fontSize: widget.compactTypography ? 11 : null, height: widget.compactTypography ? 1.25 : null)),
      if (widget.action != null) ...[const SizedBox(height: 8), SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: EunoraTokens.brandPurple, foregroundColor: Colors.white, shape: const StadiumBorder(), textStyle: widget.compactTypography ? EunoraTypography.bodyStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600) : null), onPressed: widget.onAction, child: Text(widget.action!)))],
      if (widget.secondaryAction != null) Align(alignment: Alignment.center, child: TextButton(
        style: TextButton.styleFrom(foregroundColor: EunoraTokens.purple700, minimumSize: const Size(48, 36), tapTargetSize: MaterialTapTargetSize.shrinkWrap, textStyle: widget.compactTypography ? EunoraTypography.bodyStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w500) : null),
        onPressed: widget.onSecondary == null ? null : () { setState(() => _hidden = true); widget.onSecondary!(); },
        child: Text(widget.secondaryAction!),
      )),
    ]),
  );
}
