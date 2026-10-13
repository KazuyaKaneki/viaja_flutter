import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/domain/repositories/exploration_repository.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_mission_launcher.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_route_launcher.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';

final explorationRepositoryProvider = Provider<ExplorationRepository>((ref) {
  return const ExplorationRepositoryImpl();
});

class ExplorationFavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) {
    if (state.contains(id)) {
      final updated = Set<String>.from(state)..remove(id);
      state = Set.unmodifiable(updated);
    } else {
      final updated = Set<String>.from(state)..add(id);
      state = Set.unmodifiable(updated);
    }
  }

  bool isFavorite(String id) => state.contains(id);

  void clear() => state = const {};
}

final explorationFavoritesProvider =
    NotifierProvider<ExplorationFavoritesNotifier, Set<String>>(
  ExplorationFavoritesNotifier.new,
);

final isDetailSheetOpenProvider = Provider<bool>((ref) {
  return ref.watch(
    explorationViewModelProvider.select(
      (s) => s.isCompactSheetOpen && s.selectedDestination != null,
    ),
  );
});

final isListSheetOpenProvider = Provider<bool>((ref) {
  return ref.watch(
    explorationViewModelProvider.select(
      (s) => s.viewMode == ExplorationViewMode.map && s.isListSheetOpen,
    ),
  );
});

final isExplorationNavbarHiddenProvider = Provider<bool>((ref) {
  final isDetailOpen = ref.watch(isDetailSheetOpenProvider);
  final isListSheetOpen = ref.watch(isListSheetOpenProvider);
  return isDetailOpen || isListSheetOpen;
});

final isAtLocationProvider = Provider<bool>((ref) {
  final homeState = ref.watch(homeViewModelProvider);
  return homeState.variation == HomeVariation.secondaryV2;
});

final explorationRouteLauncherProvider =
    Provider<ExplorationRouteLauncher>((ref) {
  return const DefaultExplorationRouteLauncher();
});

final explorationMissionLauncherProvider =
    Provider<ExplorationMissionLauncher>((ref) {
  return const DefaultExplorationMissionLauncher();
});
