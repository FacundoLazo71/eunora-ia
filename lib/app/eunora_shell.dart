import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../features/agenda/agenda.dart';
import '../features/analytics/analytics.dart';
import '../features/focus/focus.dart';
import '../features/goals/goals.dart';
import '../features/habits/habits.dart';
import '../features/home/home.dart';
import '../features/intentions/intentions.dart';
import '../features/messages_interventions/messages_interventions.dart';
import '../features/pause/pause.dart';
import '../features/profile/profile_pages.dart';
import '../features/wellbeing/wellbeing.dart';
import 'app_dependencies.dart';

/// Controlador de navegación entre Inicio, Enfoque y Analítica.
/// Las rutas secundarias se cierran antes de cambiar de pestaña para evitar
/// que una pantalla hija permanezca encima de la sección seleccionada.
class EunoraShell extends StatefulWidget {
  const EunoraShell({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<EunoraShell> createState() => _EunoraShellState();
}

class _EunoraShellState extends State<EunoraShell> {
  int _selectedIndex = 0;
  final MoodEnergyStore _moodEnergyStore = MoodEnergyStore.shared;
  final AgendaSessionStore _agendaStore = AgendaSessionStore();

  void _selectTab(int index) {
    if (index == 0 || index == 1 || index == 2 || index == 3) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      if (index == _selectedIndex) return;
      setState(() => _selectedIndex = index);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${['Inicio', 'Enfoque', 'Analítica', 'Perfil'][index]}: '
              'pantalla pendiente.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<bool> _isAnalyticsDemo() async {
    try {
      return (await widget.dependencies.analyticsRepository.loadSummary())
          .isDemo;
    } catch (_) {
      return false;
    }
  }

  WellbeingRepository _wellbeingRepository(bool demo) =>
      MoodEnergyWellbeingRepository(
        base: demo ? DemoWellbeingRepository() : EmptyWellbeingRepository(),
        store: _moodEnergyStore,
      );

  void _openAnalyticsSection(String section) {
    if (!mounted) return;
    if (section == 'Resumen') {
      _selectTab(2);
    } else if (section == 'Tiempos') {
      _openFocusTimes();
    } else if (section == 'Bienestar') {
      _openConsciousUse();
    } else if (section == 'Progreso') {
      _openProgressFromShortcut();
    }
  }

  // Mantiene las dependencias compartidas al navegar desde Inicio hacia 03.6.
  // La ruta se apila sobre Tiempos/Bienestar para conservar la flecha Volver.
  Future<void> _openProgressFromShortcut() async {
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsProgressPage(
          repository: widget.dependencies.progressRepository,
          goalsRepository: widget.dependencies.goalsRepository,
          homeRepository: widget.dependencies.homeRepository,
          habitRepository: widget.dependencies.habitRepository,
          messagesInterventionsRepository:
              widget.dependencies.messagesInterventionsRepository,
          onTabSelected: _selectTab,
          onSelectSection: _openAnalyticsSection,
        ),
      ),
    );
  }

  Future<void> _openFocusTimes() async {
    final demo = await _isAnalyticsDemo();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsTimesPage(
          isDemo: demo,
          onTabSelected: _selectTab,
          onSelectSection: _openAnalyticsSection,
        ),
      ),
    );
  }

  Future<void> _openConsciousUse() async {
    final demo = await _isAnalyticsDemo();
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsWellbeingPage(
          repository: _wellbeingRepository(demo),
          moodEnergyStore: _moodEnergyStore,
          onTabSelected: _selectTab,
          onSelectSection: _openAnalyticsSection,
        ),
      ),
    );
  }

  Future<void> _openMoodEnergy() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EunoraRegistrarAnimoEnergiaPage(
          store: _moodEnergyStore,
          onTabSelected: _selectTab,
        ),
      ),
    );
  }

  Future<void> _openIntention() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EunoraMiIntencionPage(
          repository: widget.dependencies.intentionRepository,
        ),
      ),
    );
  }

  Future<void> _openAgenda() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAgendaPage(
          onTabSelected: _selectTab,
          store: _agendaStore,
          goalsRepository: widget.dependencies.goalsRepository,
        ),
      ),
    );
  }

  Future<void> _openPause() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const EunoraPauseCatalogPage()),
    );
  }

  Future<void> _openInterventionsHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsInterventionsPage(
          repository: widget.dependencies.messagesInterventionsRepository,
          onTabSelected: _selectTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => switch (_selectedIndex) {
    1 => EunoraFocusPage(
      repository: widget.dependencies.focusRepository,
      preparationRepository: widget.dependencies.focusPreparationRepository,
      taskCompletionStore: widget.dependencies.taskCompletionStore,
      onTabSelected: _selectTab,
      onGoHome: () => _selectTab(0),
    ),
    2 => EunoraAnalyticsPage(
      repository: widget.dependencies.analyticsRepository,
      goalsRepository: widget.dependencies.goalsRepository,
      progressRepository: widget.dependencies.progressRepository,
      homeRepository: widget.dependencies.homeRepository,
      habitRepository: widget.dependencies.habitRepository,
      messagesInterventionsRepository:
          widget.dependencies.messagesInterventionsRepository,
      wellbeingRepository: _wellbeingRepository(AppConfig.dataMode == 'demo'),
      moodEnergyStore: _moodEnergyStore,
      onTabSelected: _selectTab,
    ),
    3 => EunoraProfilePage(
      onTabSelected: _selectTab,
      userStore: widget.dependencies.userStore,
      onOpenInterventionsHistory: _openInterventionsHistory,
    ),
    _ => EunoraHomePage(
      repository: widget.dependencies.homeRepository,
      agendaStore: _agendaStore,
      onTabSelected: _selectTab,
      onOpenFocusTimes: _openFocusTimes,
      onOpenMoodEnergy: _openMoodEnergy,
      moodEnergyStore: _moodEnergyStore,
      userStore: widget.dependencies.userStore,
      onOpenConsciousUse: _openConsciousUse,
      onOpenAgenda: _openAgenda,
      onOpenPause: _openPause,
      onOpenIntention: _openIntention,
      onOpenHabits: () async {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (pageContext) => EunoraMisHabitosPage(
              repository: widget.dependencies.habitRepository,
              goalsRepository: widget.dependencies.goalsRepository,
              onTabSelected: _selectTab,
              onBack: () => Navigator.of(pageContext).pop(),
            ),
          ),
        );
      },
    ),
  };
}

