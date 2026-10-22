import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/demo_config.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/home/data/repositories/home_arrival_repository.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';

class HomeArrivalViewModel extends Notifier<HomeArrival> {
  @override
  HomeArrival build() {
    return ref.read(homeArrivalRepositoryProvider).getCurrentArrival();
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
  }

  void leaveDestination() {
    state = ref.read(homeArrivalRepositoryProvider).getCurrentArrival();
    _clearSimulatedPosition();
  }

  void reset() {
    state = ref.read(homeArrivalRepositoryProvider).getCurrentArrival();
    _clearSimulatedPosition();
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
