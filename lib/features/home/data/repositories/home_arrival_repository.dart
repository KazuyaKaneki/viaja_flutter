import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';

abstract class HomeArrivalRepository {
  HomeArrival getCurrentArrival();

  /// Nearest catalog destination to [user], using server coordinates from
  /// [overlay] when available.
  HomeArrival nearestTo(
    LatLng user, {
    DestinationOverlay overlay = const DestinationOverlay.empty(),
  });

  HomeArrival arrivalAt(CatalogDestination destination);

  /// Nearest of [destinations] (catalog and server ones) to [user], or null
  /// when the list is empty.
  HomeArrival? nearestAmong(
    LatLng user,
    Iterable<ExplorationDestination> destinations,
  );
}

class MockHomeArrivalRepository implements HomeArrivalRepository {
  static const double walkingMetersPerMinute = 80;
  static const double drivingMetersPerMinute = 500;
  static const double maxWalkingMeters = 2000;

  const MockHomeArrivalRepository();

  static const Distance _distance = Distance();

  /// Catalog destinations sorted by distance from [user].
  static List<(CatalogDestination, double)> nearestCatalog(
    LatLng user, {
    DestinationOverlay overlay = const DestinationOverlay.empty(),
    int count = 1,
  }) {
    final ranked = [
      for (final destination in DestinationCatalog.all.map(overlay.apply))
        (
          destination,
          _distance.as(
            LengthUnit.Meter,
            user,
            LatLng(destination.latitude, destination.longitude),
          ),
        ),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return ranked.take(count).toList();
  }

  /// [destinations] sorted by distance (metres) from [user].
  static List<(ExplorationDestination, double)> rank(
    LatLng user,
    Iterable<ExplorationDestination> destinations,
  ) {
    return [
      for (final destination in destinations)
        (
          destination,
          _distance.as(
            LengthUnit.Meter,
            user,
            LatLng(destination.latitude, destination.longitude),
          ),
        ),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
  }

  static String formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000;
    final text = km >= 100 ? km.round().toString() : km.toStringAsFixed(1);
    return '${text.replaceAll('.', ',')} km';
  }

  static String travelLabelFor(double meters) {
    if (meters <= maxWalkingMeters) {
      final minutes = (meters / walkingMetersPerMinute).ceil().clamp(1, 999);
      return 'Jalan kaki $minutes mnt';
    }
    final minutes = (meters / drivingMetersPerMinute).ceil();
    if (minutes < 60) return 'Berkendara $minutes mnt';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0
        ? 'Berkendara $hours jam'
        : 'Berkendara $hours jam $rest mnt';
  }

  static String _openUntil(CatalogDestination destination) =>
      'Buka sampai ${destination.openingHours.split('–').last}';

  @override
  HomeArrival getCurrentArrival() {
    return nearestTo(
      const LatLng(
        DestinationCatalog.simulatedUserLatitude,
        DestinationCatalog.simulatedUserLongitude,
      ),
    );
  }

  @override
  HomeArrival nearestTo(
    LatLng user, {
    DestinationOverlay overlay = const DestinationOverlay.empty(),
  }) {
    final (destination, meters) = nearestCatalog(user, overlay: overlay).single;
    return HomeArrival(
      destinationId: destination.id,
      destinationName: destination.name,
      photoAsset: destination.imagePath,
      xpReward: destination.xpReward,
      distanceLabel: formatDistance(meters),
      travelLabel: travelLabelFor(meters),
      openUntilLabel: _openUntil(destination),
      isAtDestination: false,
    );
  }

  @override
  HomeArrival? nearestAmong(
    LatLng user,
    Iterable<ExplorationDestination> destinations,
  ) {
    final ranked = rank(user, destinations);
    if (ranked.isEmpty) return null;
    final (destination, meters) = ranked.first;
    return HomeArrival(
      destinationId: destination.id,
      destinationName: destination.name,
      photoAsset: destination.assetPath ?? '',
      xpReward: destination.xpReward,
      distanceLabel: formatDistance(meters),
      travelLabel: travelLabelFor(meters),
      openUntilLabel: destination.openingHours.contains('–')
          ? 'Buka sampai ${destination.openingHours.split('–').last}'
          : destination.openingHours,
      isAtDestination: false,
    );
  }

  @override
  HomeArrival arrivalAt(CatalogDestination destination) {
    return HomeArrival(
      destinationId: destination.id,
      destinationName: destination.name,
      photoAsset: destination.imagePath,
      xpReward: destination.xpReward,
      openUntilLabel: _openUntil(destination),
    );
  }
}

final homeArrivalRepositoryProvider = Provider<HomeArrivalRepository>((ref) {
  return const MockHomeArrivalRepository();
});
