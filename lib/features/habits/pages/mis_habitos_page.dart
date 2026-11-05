import 'package:flutter/material.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../domain/habit.dart';
import '../domain/habit_repository.dart';
import '../../goals/domain/goals_data.dart';
import 'agregar_habito_page.dart';

part '../widgets/mis_habitos_page_widgets.dart';

/// Figma 03.10 · Estadísticas · Mis hábitos (360 × 800 de referencia).
/// La pantalla recibe los datos mediante HabitRepository; no contiene métricas fijas.
class EunoraMisHabitosPage extends StatefulWidget {
  const EunoraMisHabitosPage({
    super.key,
    required this.repository,
    required this.onTabSelected,
    this.goalsRepository,
    this.onBack,
  });

  final HabitRepository repository;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onBack;
  final GoalsRepository? goalsRepository;

  @override
  State<EunoraMisHabitosPage> createState() => _EunoraMisHabitosPageState();
}

class _EunoraMisHabitosPageState extends State<EunoraMisHabitosPage> {
  static const _bg = Color(0xFFFBFCFA);
  static const _ink = Color(0xFF26385A);
  static const _muted = Color(0xFF7C879A);
  static const _teal = Color(0xFF176B66);
  static const _border = Color(0xFFE4E9F0);
  static const _purple = Color(0xFF7C63C2);
  static const _pink = Color(0xFFD66EAB);
  static const _blue = Color(0xFF5F92DA);

  List<Habit> _habits = const [];
  bool _loading = true;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant EunoraMisHabitosPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final habits = await widget.repository.loadHabits();
      if (!mounted || request != _request) return;
      setState(() {
        _habits = habits;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  DateTime get _today => habitDay(DateTime.now());
  List<Habit> get _active => _habits.where((h) => h.active).toList();
  List<Habit> get _todayHabits => _active.where((habit) {
    if (habit.frequency == HabitFrequency.daily) return true;
    if (habit.frequency == HabitFrequency.specificDays) {
      return habit.scheduledDays.contains(_today.weekday);
    }
    return false;
  }).toList();

  List<Habit> get _flexibleHabits => _active
      .where((habit) => habit.frequency == HabitFrequency.timesPerWeek)
      .toList();

  Future<void> _toggle(Habit habit) async {
    final next = !habit.isCompletedOn(_today);
    await widget.repository.setCompleted(
      habitId: habit.id,
      date: _today,
      completed: next,
    );
    await _load();
  }

  Future<void> _openCreateHabit() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EunoraAgregarHabitoPage(
          habitRepository: widget.repository,
          goalsRepository: widget.goalsRepository,
          onTabSelected: widget.onTabSelected,
        ),
      ),
    );

    if (!mounted || result != true) return;

    await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: _bg),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: .20,
                        child: Image.asset(
                          'assets/images/analitica/hojas.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      _header(),
                      Expanded(
                        child: _loading
                            ? const Center(
                                child: CircularProgressIndicator(color: _teal),
                              )
                            : _failed
                            ? _state(
                                'No pudimos cargar tus hábitos.',
                                'Reintentar',
                                _load,
                              )
                            : _habits.isEmpty
                            ? _emptyState()
                            : SingleChildScrollView(
                                key: const ValueKey('habits_scroll'),
                                physics: const ClampingScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(
                                  18,
                                  0,
                                  18,
                                  constraints.maxHeight < 740 ? 8 : 14,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _weeklyCard(),
                                    const SizedBox(height: 22),
                                    _sectionTitle(
                                      'Hábitos de hoy',
                                      action: 'Ver todos',
                                      onAction: () => _showAll(),
                                    ),
                                    const SizedBox(height: 10),
                                    if (_todayHabits.isEmpty)
                                      _inlineEmpty(
                                        'No tienes hábitos programados para hoy.',
                                      )
                                    else
                                      for (final habit in _todayHabits) ...[
                                        _habitCard(habit),
                                        const SizedBox(height: 8),
                                      ],
                                    if (_flexibleHabits.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      _sectionTitle('Flexibles'),
                                      const SizedBox(height: 10),
                                      for (final habit in _flexibleHabits) ...[
                                        _habitCard(habit),
                                        const SizedBox(height: 8),
                                      ],
                                    ],
                                    const SizedBox(height: 8),
                                    _addButton(),
                                    const SizedBox(height: 8),
                                    _encouragement(),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: EunoraBottomNav(
              selectedIndex: 2,
              onDestinationSelected: widget.onTabSelected,
            ),
          ),
        ],
      ),
    ),
  );

}
