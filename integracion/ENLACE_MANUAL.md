# Navegación 03.6 -> 03.8 y uso de repositorio compartido

Si `git apply --check --unidiff-zero ENLAZAR_MAIN_Y_ANALITICA.patch` no funciona, NO fuerces la aplicación.

### `lib/main.dart`
En `EunoraShell`, busca la construcción `2 => EunoraAnalyticsPage(` y agrega:

```dart
      goalsRepository: widget.dependencies.goalsRepository,
      progressRepository: widget.dependencies.progressRepository,
      homeRepository: widget.dependencies.homeRepository,
```

### `lib/features/analytics/analytics_page.dart`
Agrega imports:

```dart
import 'domain/goals_data.dart';
import 'domain/progress_data.dart';
import '../home/domain/home_repository.dart';
```

Dentro de `EunoraAnalyticsPage` agrega parámetros opcionales al constructor:

```dart
this.goalsRepository,
this.progressRepository,
this.homeRepository,
```

Y dentro de la clase agrega campos:

```dart
final GoalsRepository? goalsRepository;
final ProgressRepository? progressRepository;
final HomeRepository? homeRepository;
```

Modifica el getter `_progressRepository` para que utilice primero la dependencia compartida:

```dart
ProgressRepository get _progressRepository => widget.progressRepository ??
  ((_summary?.isDemo ?? false)
      ? DemoProgressRepository()
      : EmptyProgressRepository());
```

En `_openProgress()`, dentro de `EunoraAnalyticsProgressPage(`, agrega:

```dart
goalsRepository: widget.goalsRepository,
homeRepository: widget.homeRepository,
```

La página 03.6 incluida en este ZIP ya contiene el botón `progress_all_goals` que abre 03.8 y permite volver. Sus tarjetas de objetivos abren directamente el editor del objetivo correcto.
