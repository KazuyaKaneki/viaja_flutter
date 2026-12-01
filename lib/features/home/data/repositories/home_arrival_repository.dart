import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/utils/travel_formatters.dart';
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
  ) => TravelFormatters.rank(user, destinations);

  static String formatDistance(double meters) =>
      TravelFormatters.formatDistance(meters);

  static String travelLabelFor(double meters) =>
      TravelFormatters.travelLabelFor(meters);

  static String _openUntil(CatalogDestination destination) =>
      'Buka sampai ${destination.openingHours.split('–').last}';

  @override
  HomeArrival getCurrentArrival() {
    return const HomeArrival.empty();
  }

  @override
  HomeArrival nearestTo(
    LatLng user, {
    DestinationOverlay overlay = const DestinationOverlay.empty(),
  }) {
    final candidates = <RemoteDestination>[
      ...overlay.byCatalogId.values,
      ...overlay.extras,
    ].where((destination) => destination.hasCoordinates).toList();
    if (candidates.isEmpty) return const HomeArrival.empty();
    candidates.sort((a, b) {
      final aDistance = _distance.as(
        LengthUnit.Meter,
        user,
        LatLng(a.latitude!, a.longitude!),
      );
      final bDistance = _distance.as(
        LengthUnit.Meter,
        user,
        LatLng(b.latitude!, b.longitude!),
      );
      return aDistance.compareTo(bDistance);
    });
    final destination = candidates.first;
    final meters = _distance.as(
      LengthUnit.Meter,
      user,
      LatLng(destination.latitude!, destination.longitude!),
    );
    return HomeArrival(
      destinationId: destination.catalogStyleId,
      destinationName: destination.name,
      photoAsset: destination.coverImageUrl ?? '',
      xpReward: destination.xpReward,
      distanceLabel: formatDistance(meters),
      travelLabel: travelLabelFor(meters),
      openUntilLabel: destination.info?.hoursText(DateTime.now()) ?? '',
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
