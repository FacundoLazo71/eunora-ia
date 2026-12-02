/// Session-local feedback for the demo, separated by account.
/// Explicit preferences and feedback influence ranking, not the observed data.
enum LocalSupportKind {
  calm('Calmarme'),
  clear('Despejarme'),
  move('Moverme'),
  understand('Entenderme'),
  disconnect('Desconectarme');

  const LocalSupportKind(this.label);
  final String label;
}

class LocalSupportPreferences {
  static final Map<String, LocalSupportPreferences> _accounts = {};
  static LocalSupportPreferences forAccount(String account) =>
      _accounts.putIfAbsent(account, LocalSupportPreferences.new);

  Set<LocalSupportKind>? _selected;
  Set<LocalSupportKind>? get selected =>
      _selected == null ? null : Set.unmodifiable(_selected!);

  void choose(Set<LocalSupportKind> kinds) {
    _selected = Set.of(kinds);
  }

  // One current rating per intervention: changing a rating replaces it.
  final Map<String, ({String scenario, LocalSupportKind kind, int value})>
      _ratings = {};

  void rate(String id, String scenario, LocalSupportKind kind, String rating) {
    _ratings[id] = (scenario: scenario, kind: kind, value: switch (rating) {
      'useful' => 1,
      'not_useful' => -1,
      'incorrect' => -2,
      _ => 0,
    });
  }

  int kindScore(LocalSupportKind kind) =>
      (_selected?.contains(kind) == true ? 4 : 0) +
      _ratings.values.where((r) => r.kind == kind)
          .fold<int>(0, (sum, r) => sum + r.value).clamp(-3, 3).toInt();

  int scenarioScore(String scenario, LocalSupportKind kind) =>
      kindScore(kind) + _ratings.values.where((r) => r.scenario == scenario)
          .fold<int>(0, (sum, r) => sum + 3 * r.value).clamp(-9, 9).toInt();
}
