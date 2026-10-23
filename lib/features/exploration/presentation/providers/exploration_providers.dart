import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/exploration/data/mappers/exploration_catalog_mapper.dart';
import 'package:viaja_app/features/league/data/repositories/league_remote_repository.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_remote_repository.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_remote_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';

export 'package:viaja_app/features/exploration/data/repositories/exploration_remote_repository.dart';
export 'package:viaja_app/features/exploration/data/services/exploration_api_service.dart';
import 'package:viaja_app/features/exploration/domain/repositories/exploration_repository.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_active_mission_launcher.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_mission_launcher.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_route_launcher.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

final explorationRepositoryProvider = Provider<ExplorationRepository>((ref) {
  final details = ref.watch(searchRepositoryProvider);
  final builtIn = ExplorationRepositoryImpl.builtInIds;
  return ExplorationRepositoryImpl(
    overlay: ref.watch(destinationDirectoryProvider),
    catalogExtras: [
      for (final catalog in DestinationCatalog.all)
        if (!builtIn.contains(catalog.id))
          ExplorationCatalogMapper.fromCatalog(
            catalog,
            details.findDestination(catalog.id),
          ),
    ],
  );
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
  final arrival = ref.watch(homeArrivalViewModelProvider);
  return arrival.isAtDestination &&
      arrival.destinationId == DestinationCatalog.candiBorobudurId;
});

final explorationRouteLauncherProvider = Provider<ExplorationRouteLauncher>((
  ref,
) {
  return const DefaultExplorationRouteLauncher();
});

final explorationMissionLauncherProvider = Provider<ExplorationMissionLauncher>(
  (ref) {
    return const DefaultExplorationMissionLauncher();
  },
);

final explorationActiveMissionLauncherProvider =
    Provider<ExplorationActiveMissionLauncher>((ref) {
      return const DefaultExplorationActiveMissionLauncher();
    });

class CheckInOutcome {
  final CheckInResult? result;
  final String? error;

  const CheckInOutcome.success(CheckInResult this.result) : error = null;

  const CheckInOutcome.failure(String this.error) : result = null;

  bool get isSuccess => result != null;
}

class CheckedInDestinationsNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() {
    // Check-ins belong to the signed-in user: forget them on logout/expiry.
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) clear();
    });
    return const {};
  }

  /// Replaces local check-ins with the server's list for today (WIB), so the
  /// state survives an app restart and resets on a new day. Entries whose
  /// destination is unknown to [overlay] are skipped.
  void restoreFromServer(
    List<CheckInHistoryEntry> entries,
    DestinationOverlay overlay,
  ) {
    final times = <String, String>{};
    final xp = <String, int>{};
    for (final entry in entries) {
      final id = overlay.localIdForServerId(entry.destinationServerId);
      if (id == null) continue;
      times[id] = entry.wibTimeLabel;
      xp[id] = entry.xpAwarded;
    }
    state = Map.unmodifiable(times);
    ref.read(checkInXpAwardedProvider.notifier).replaceAll(xp);
  }

  /// Records a check-in locally (time label only). XP comes from [submit].
  void checkIn(String destinationId, {String? time}) {
    if (state.containsKey(destinationId)) return;
    final clock = ref.read(currentTimeProvider);
    final now = clock();
    final timeStr =
        time ??
        ((now.hour == 10 && now.minute == 0)
            ? '09:12'
            : '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}');
    final updated = Map<String, String>.from(state)..[destinationId] = timeStr;
    state = Map.unmodifiable(updated);
  }

  /// Checks in through the server (location checks first), then records the
  /// time and the XP the server awarded.
  Future<CheckInOutcome> submit(
    ExplorationDestination destination, {
    CheckInMethod method = CheckInMethod.gps,
    String? code,
  }) async {
    try {
      final result = await ref
          .read(checkInGatewayProvider)
          .submit(destination, method: method, code: code);
      if (!ref.mounted) return CheckInOutcome.success(result);
      checkIn(destination.id, time: result.wibTimeLabel);
      ref
          .read(checkInXpAwardedProvider.notifier)
          .record(destination.id, result.xpAwarded);
      ref
          .read(userProgressProvider.notifier)
          .applyCheckInXp(
            awarded: result.xpAwarded,
            newTotalXp: result.newTotalXp,
          );
      // A check-in can extend the streak, adds travel distance and
      // weekly XP for the league, and can open category badges.
      ref.read(serverStreakProvider.notifier).refresh();
      ref.read(serverJourneyProvider.notifier).refresh();
      ref.read(serverLeagueProvider.notifier).refresh();
      ref.read(serverBadgesProvider.notifier).refresh();
      return CheckInOutcome.success(result);
    } on CheckInFailure catch (failure) {
      return CheckInOutcome.failure(failure.message);
    }
  }

  void checkInDestination(String destinationId) => checkIn(destinationId);

  bool isCheckedIn(String destinationId) => state.containsKey(destinationId);

  String? getCheckInTime(String destinationId) => state[destinationId];

  void clear() {
    state = const {};
    ref.read(checkInXpAwardedProvider.notifier).replaceAll(const {});
  }
}

final checkedInDestinationsProvider =
    NotifierProvider<CheckedInDestinationsNotifier, Map<String, String>>(
      CheckedInDestinationsNotifier.new,
    );

class CheckInXpAwardedNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void record(String destinationId, int xp) {
    state = Map.unmodifiable({...state, destinationId: xp});
  }

  void replaceAll(Map<String, int> xpByDestination) {
    state = Map.unmodifiable(xpByDestination);
  }
}

/// XP the server awarded per checked-in destination (0 when already
/// awarded today).
final checkInXpAwardedProvider =
    NotifierProvider<CheckInXpAwardedNotifier, Map<String, int>>(
      CheckInXpAwardedNotifier.new,
    );

final isDestinationCheckedInProvider = Provider.family<bool, String>((ref, id) {
  final checkedIn = ref.watch(checkedInDestinationsProvider);
  return checkedIn.containsKey(id);
});

/// Position used by Exploration: the debug demo position, then the demo
/// arrival at Borobudur, then GPS / last known / simulated default.
final explorationUserLocationProvider = Provider<LatLng>((ref) {
  final location = ref.watch(userLocationProvider);
  if (!location.isDemo && ref.watch(isAtLocationProvider)) {
    return const LatLng(
      ExplorationRepositoryImpl.atLocationUserLatitude,
      ExplorationRepositoryImpl.atLocationUserLongitude,
    );
  }
  return location.effectiveFix.latLng;
});

final explorationRoadGraphProvider = Provider<ExplorationRoadGraph>((ref) {
  return ExplorationRoadGraph.instance;
});

final explorationActiveMissionViewModelProvider =
    NotifierProvider<
      ExplorationActiveMissionViewModel,
      ExplorationActiveMissionState
    >(ExplorationActiveMissionViewModel.new);
