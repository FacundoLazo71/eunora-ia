import '../core/config/app_config.dart';
import '../features/focus/data/home_backed_focus_repository.dart';
import '../features/focus/domain/focus_repository.dart';
import '../features/focus/data/demo_focus_preparation_repository.dart';
import '../features/focus/domain/focus_preparation_repository.dart';
import '../features/home/data/demo_home_repository.dart';
import '../features/home/domain/home_repository.dart';

/// Inyección centralizada: la UI nunca instancia datos demo ni HTTP.
class AppDependencies {
  AppDependencies({
    required this.homeRepository,
    FocusRepository? focusRepository,
    FocusPreparationRepository? focusPreparationRepository,
  }) : focusRepository = focusRepository ??
            HomeBackedFocusRepository(homeRepository: homeRepository),
       focusPreparationRepository = focusPreparationRepository ?? EmptyFocusPreparationRepository();

  final HomeRepository homeRepository;
  final FocusRepository focusRepository;
  final FocusPreparationRepository focusPreparationRepository;

  factory AppDependencies.forEnvironment() {
    switch (AppConfig.dataMode) {
      case 'demo':
        final home = DemoHomeRepository();
        return AppDependencies(
          homeRepository: home,
          focusRepository: HomeBackedFocusRepository(
            homeRepository: home,
            previewCompletedGoals: 2,
            previewTotalGoals: 3,
          ),
          focusPreparationRepository: DemoFocusPreparationRepository(),
        );
      case 'empty':
        final home = EmptyHomeRepository();
        return AppDependencies(
          homeRepository: home,
          focusRepository: HomeBackedFocusRepository(homeRepository: home),
          focusPreparationRepository: EmptyFocusPreparationRepository(),
        );
      default:
        throw StateError('EUNORA_DATA_MODE no soportado: ${AppConfig.dataMode}');
    }
  }
}
