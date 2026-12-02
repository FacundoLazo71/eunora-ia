import '../core/demo/ai_mockup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import '../features/analytics/domain/analytics_report.dart';

import '../features/agenda/agenda.dart';
import '../features/analytics/analytics.dart';
import '../features/focus/focus.dart';
import '../features/goals/goals.dart';
import '../features/habits/habits.dart';
import '../features/home/home.dart';
import '../features/intentions/intentions.dart';
import '../features/messages_interventions/messages_interventions.dart';
import '../features/messages_interventions/widgets/intervention_inbox.dart';
import '../features/pause/pause.dart';
import '../features/profile/profile.dart';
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
  static const _notifications = MethodChannel('eunora/demo_notifications');
  bool _sendingNotice = false;
  bool _openingNotice = false;
  bool _openingRestAgenda = false;
  bool get _nativeDemo => AiMockup.enabled && !kIsWeb && defaultTargetPlatform == TargetPlatform.android && widget.dependencies.messagesInterventionsRepository is DemoMessagesInterventionsRepository;

  Future<void> _openNotice(String id) async {
    if (!mounted || !_nativeDemo || _openingNotice) return;
    _openingNotice = true;
    try {
      final repo = widget.dependencies.messagesInterventionsRepository;
      final item = await repo.loadIntervention(id);
      if (!mounted) return;
      await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => EunoraAnalyticsInterventionDetailPage(intervention: item, repository: repo, onTabSelected: _selectTab)));
    } catch (_) {
      // A notification from a previous local session has no matching item.
    } finally { _openingNotice = false; }
  }

  @override
  void dispose() {
    if (_nativeDemo) _notifications.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadWellbeing();
    if (_nativeDemo) {
      _notifications.setMethodCallHandler((call) async {
        if (call.method == 'opened' && call.arguments is String) {
          _openNotice(call.arguments as String);
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        try {
          final id = await _notifications.invokeMethod<String>('takeOpened');
          if (id != null && mounted) _openNotice(id);
        } on PlatformException { /* No pending notification. */ }
        on MissingPluginException { /* Android channel unavailable. */ }
      });
    }
  }

  Future<void> _loadWellbeing() async {
    if (!widget.dependencies.moodEnergyStore.persistent) return;
    try {
      await widget.dependencies.moodEnergyStore.load();
    } catch (_) {
      return;
    }
    if (mounted) setState(() {});
  }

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
          historyRepository:
              widget.dependencies.analyticsRepository
                  is AnalyticsHistoryRepository
              ? widget.dependencies.analyticsRepository
                    as AnalyticsHistoryRepository
              : null,
          isDemo: demo,
          onTabSelected: _selectTab,
          onSelectSection: _openAnalyticsSection,
        ),
      ),
    );
  }

  Future<void> _openConsciousUse() async {
    if (!mounted) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsWellbeingPage(
          repository: widget.dependencies.wellbeingRepository,
          moodEnergyStore: widget.dependencies.moodEnergyStore,
          onReviewRest: _openRestAgenda,
          onReviewPlanning: () => _openAgenda(),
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
          store: widget.dependencies.moodEnergyStore,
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

  Future<void> _openRestAgenda() async {
    if (_openingRestAgenda || !AiMockup.visibleRestRecommendation || widget.dependencies.agendaStore.usesServerData) return;
    _openingRestAgenda = true;
    try {
      await _openAgenda(reviewRest: true);
    } finally {
      _openingRestAgenda = false;
    }
  }

  Future<void> _openAgenda({bool reviewRest = false}) async {
    try {
      if (!widget.dependencies.agendaStore.usesServerData) {
        await widget.dependencies.agendaStore.load();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No pudimos cargar tu agenda. Intenta nuevamente.'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAgendaPage(
          onTabSelected: _selectTab,
          store: widget.dependencies.agendaStore,
          moodEnergyStore: widget.dependencies.moodEnergyStore,
          goalsRepository: widget.dependencies.goalsRepository,
          intentionRepository: widget.dependencies.intentionRepository,
          reviewRestOnOpen: reviewRest,
        ),
      ),
    );
  }

  Future<void> _openPause() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraPauseCatalogPage(
          api: widget.dependencies.pauseExecutions,
          focusSessionId: widget.dependencies.focusSessions?.activeServerId,
        ),
      ),
    );
  }

  Future<void> _openInterventionsHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EunoraAnalyticsInterventionsPage(
          pauseExecutions: widget.dependencies.pauseExecutions,
          repository: widget.dependencies.messagesInterventionsRepository,
          onTabSelected: _selectTab,
        ),
      ),
    );
  }

  Future<void> _simulateIntervention() async {
    if (_sendingNotice || !_nativeDemo) return;
    final repo = widget.dependencies.messagesInterventionsRepository;
    if (repo is! DemoMessagesInterventionsRepository) return;
    _sendingNotice = true;
    try {
      final allowed = await _notifications.invokeMethod<bool>('requestPermission');
      if (!mounted) return;
      if (allowed != true) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Activa las notificaciones de Eunora en Android.')));
        return;
      }
      final selection = await widget.dependencies.intentionRepository.loadSelection();
      if (!mounted) return;
      final today = await widget.dependencies.homeRepository.loadToday();
      if (!mounted) return;
      final next = today.activities.where((a) => !a.completed).firstOrNull;
      final item = repo.simulateIntervention(
        intention: selection?.title,
        categoryId: selection?.categoryId,
        activity: next?.title,
      );
      await _notifications.invokeMethod<void>('show', {
        'id': item.id,
        'title': item.title,
        'body': item.reason,
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No pudimos mostrar la notificación. Revisa los permisos.')));
    } finally { _sendingNotice = false; }
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _page(),
      if (widget
          .dependencies
          .messagesInterventionsRepository
          .usesServerInterventions)
        Positioned(
          left: 16,
          right: 16,
          bottom: 76,
          child: InterventionInbox(
            key: ObjectKey(widget.dependencies.messagesInterventionsRepository),
            pauseExecutions: widget.dependencies.pauseExecutions,
            repository: widget.dependencies.messagesInterventionsRepository,
            uploader: widget.dependencies.usageCapture?.uploader,
            onTabSelected: _selectTab,
          ),
        ),
    ],
  );

  Widget _page() => switch (_selectedIndex) {
    1 => EunoraFocusPage(
      sessions: widget.dependencies.focusSessions,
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
      wellbeingRepository: widget.dependencies.wellbeingRepository,
      moodEnergyStore: widget.dependencies.moodEnergyStore,
      onReviewRest: _openRestAgenda,
      onReviewPlanning: () => _openAgenda(),
      onTabSelected: _selectTab,
    ),
    3 => EunoraProfilePage(
      historyRepository:
          widget.dependencies.analyticsRepository is AnalyticsHistoryRepository
          ? widget.dependencies.analyticsRepository
                as AnalyticsHistoryRepository
          : null,
      usageCapture: widget.dependencies.usageCapture,
      api: widget.dependencies.api,
      sessions: widget.dependencies.api?.sessions,
      onTabSelected: _selectTab,
      userStore: widget.dependencies.userStore,
      onOpenInterventionsHistory: _openInterventionsHistory,
      onSimulateIntervention: _nativeDemo ? _simulateIntervention : null,
    ),
    _ => EunoraHomePage(
      contextSupport: widget.dependencies.contextSupport,
      repository: widget.dependencies.homeRepository,
      agendaStore: widget.dependencies.api == null
          ? widget.dependencies.agendaStore
          : null,
      onTabSelected: _selectTab,
      onOpenFocusTimes: _openFocusTimes,
      onOpenMoodEnergy: _openMoodEnergy,
      moodEnergyStore: widget.dependencies.moodEnergyStore,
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
