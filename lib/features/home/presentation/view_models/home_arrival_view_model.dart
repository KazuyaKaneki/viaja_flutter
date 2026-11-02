import 'package:flutter/widgets.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/data/repositories/home_arrival_repository.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';
import 'package:viaja_app/features/home/domain/utils/home_destination_pool.dart';

/// The destination the user is at ("tiba"), or the nearest one. An arrival
/// ends by itself when the user moves [leaveDistanceMeters] away from the
/// destination or when the day (WIB) changes. The day is checked whenever
/// the position changes and when the app comes back to the foreground.
class HomeArrivalViewModel extends Notifier<HomeArrival> {
  static const double leaveDistanceMeters = 300;

  static const Duration wibOffset = Duration(hours: 7);

  static const Distance _distance = Distance();

  /// WIB day of the current arrival, e.g. 2026-10-23.
  String? _arrivalDay;

  @override
  HomeArrival build() {
    if (_hasWidgetsBinding) {
      final lifecycle = AppLifecycleListener(onResume: _endIfNewDay);
      ref.onDispose(lifecycle.dispose);
    }
    ref.listen<LatLng>(
      userLocationProvider.select((s) => s.effectiveFix.latLng),
      (previous, next) {
        _endIfNewDay();
        _leaveIfFarFrom(next);
      },
    );
    // Listen to the sources (not coarseUserLocationProvider) so updates never
    // land during a widget build.
    ref.listen<LatLng>(
      userLocationProvider.select(
        (s) => roundToCoarseGrid(s.effectiveFix.latLng),
      ),
      (previous, next) => _refreshNearest(),
    );
    ref.listen(destinationDirectoryProvider, (previous, next) {
      _refreshNearest();
    });
    return _nearest();
  }

  HomeArrival _nearest() {
    final repository = ref.read(homeArrivalRepositoryProvider);
    final user = ref.read(userLocationProvider).effectiveFix.latLng;
    // Every destination Eksplorasi knows, so approved server destinations
    // count too; the fixed catalog only stands in while none is loaded.
    final known = repository.nearestAmong(
      user,
      homeDestinationPool(
        ref.read(explorationRepositoryProvider).getAllDestinations(),
      ),
    );
    return known ??
        repository.nearestTo(
          user,
          overlay: ref.read(destinationDirectoryProvider),
        );
  }

  /// Keeps "Terdekat darimu" current while the user is not at a destination.
  void _refreshNearest() {
    if (state.isAtDestination) return;
    state = _nearest();
  }

  void markCheckedIn() {
    if (state.isCheckedIn) return;
    state = state.copyWith(isCheckedIn: true);
  }

  void setAtDestination(bool isAtDestination) {
    state = state.copyWith(isAtDestination: isAtDestination);
  }

  void arriveAt(CatalogDestination destination) {
    state = ref.read(homeArrivalRepositoryProvider).arrivalAt(destination);
    _simulatePositionAt(destination);
    _arrivalDay = wibDay(DateTime.now());
  }

  void leaveDestination() {
    _clearSimulatedPosition();
    _endArrival();
  }

  void reset() {
    _clearSimulatedPosition();
    _endArrival();
  }

  void _endArrival() {
    _arrivalDay = null;
    state = _nearest();
  }

  /// Plain unit tests have no widgets binding, so no lifecycle events.
  static bool get _hasWidgetsBinding {
    try {
      WidgetsBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Date on the WIB clock (UTC+7), e.g. 2026-10-23.
  static String wibDay(DateTime moment) {
    final wib = moment.toUtc().add(wibOffset);
    String two(int value) => value.toString().padLeft(2, '0');
    return '${wib.year}-${two(wib.month)}-${two(wib.day)}';
  }

  void _endIfNewDay() {
    final day = _arrivalDay;
    if (!ref.mounted || !state.isAtDestination || day == null) return;
    if (day != wibDay(DateTime.now())) _endArrival();
  }

  /// Ends the arrival once the position is clearly away from it.
  void _leaveIfFarFrom(LatLng position) {
    if (!state.isAtDestination) return;
    final destination = DestinationCatalog.byId(state.destinationId);
    if (destination == null) return;
    final target = ref.read(destinationDirectoryProvider).apply(destination);
    final meters = _distance.as(
      LengthUnit.Meter,
      position,
      LatLng(target.latitude, target.longitude),
    );
    if (meters > leaveDistanceMeters) _endArrival();
  }

  /// Demo arrivals (debug menu, simulated navigation) also fake the GPS
  /// position so check-in can be tried without travelling. Release builds
  /// keep the real position.
  void _simulatePositionAt(CatalogDestination destination) {
    if (!DemoConfig.isDemoMenuVisible) return;
    final isBorobudur = destination.id == DestinationCatalog.candiBorobudurId;
    ref
        .read(userLocationProvider.notifier)
        .simulateAt(
          isBorobudur
              ? ExplorationRepositoryImpl.atLocationUserLatitude
              : destination.latitude,
          isBorobudur
              ? ExplorationRepositoryImpl.atLocationUserLongitude
              : destination.longitude,
        );
  }

  void _clearSimulatedPosition() {
    if (!DemoConfig.isDemoMenuVisible) return;
    ref.read(userLocationProvider.notifier).clearSimulation();
  }
}

final homeArrivalViewModelProvider =
    NotifierProvider<HomeArrivalViewModel, HomeArrival>(
      HomeArrivalViewModel.new,
    );
