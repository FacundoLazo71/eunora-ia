import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app_dependencies.dart';
import 'core/theme/eunora_tokens.dart';
import 'features/analytics/analytics_page.dart';
import 'features/focus/focus_page.dart';
import 'features/home/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFFF0F6F8),
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFF7FAF9),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(EunoraApp(dependencies: AppDependencies.forEnvironment()));
}

class EunoraApp extends StatelessWidget {
  const EunoraApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eunora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: EunoraTokens.brandTeal,
          surface: EunoraTokens.surface,
        ),
      ),
      home: EunoraShell(dependencies: dependencies),
    );
  }
}

/// Controlador de navegación entre Inicio, Enfoque y Analítica.
class EunoraShell extends StatefulWidget {
  const EunoraShell({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<EunoraShell> createState() => _EunoraShellState();
}

class _EunoraShellState extends State<EunoraShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    if (index == 0 || index == 1 || index == 2) {
      setState(() => _selectedIndex = index);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${['Inicio', 'Enfoque', 'Analítica', 'Perfil'][index]}: pantalla pendiente.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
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
      onTabSelected: _selectTab,
    ),
    _ => EunoraHomePage(
      repository: widget.dependencies.homeRepository,
      onTabSelected: _selectTab,
    ),
  };
}
