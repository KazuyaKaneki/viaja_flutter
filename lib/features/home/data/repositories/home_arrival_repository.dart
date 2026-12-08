import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_info.dart';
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
    Iterable<ExplorationDestination> destinations, {
    DateTime? now,
  });
}

class MockHomeArrivalRepository implements HomeArrivalRepository {
  static const double walkingMetersPerMinute = 80;
  static const double drivingMetersPerMinute = 500;
  static const double maxWalkingMeters = 2000;

  const MockHomeArrivalRepository();

  static const Distance _distance = Distance();

  /// [destinations] sorted by distance (metres) from [user].
  static List<(ExplorationDestination, double)> rank(
    LatLng user,
    Iterable<ExplorationDestination> destinations,
  ) => TravelFormatters.rank(user, destinations);

  static String formatDistance(double meters) =>
      TravelFormatters.formatDistance(meters);

  static String travelLabelFor(double meters) =>
      TravelFormatters.travelLabelFor(meters);

  /// "Buka sampai 17.00" while open, "Tutup · Buka besok 08.00" while
  /// closed; [fallback] when [schedule] cannot tell.
  static String openLabel(
    WeeklySchedule? schedule,
    DateTime now, {
    String fallback = '',
  }) {
    final isOpen = schedule?.isOpenAt(now);
    if (schedule == null || isOpen == null) return fallback;
    final next = schedule.nextChangeText(now);
    if (!isOpen) return next == null ? 'Tutup' : 'Tutup · $next';
    return next!.startsWith('Tutup ')
        ? next.replaceFirst('Tutup', 'Buka sampai')
        : next;
  }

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
      openUntilLabel: openLabel(destination.info?.schedule, DateTime.now()),
      categoryLabel: destination.categoryName,
      isAtDestination: false,
    );
  }

  @override
  HomeArrival? nearestAmong(
    LatLng user,
    Iterable<ExplorationDestination> destinations, {
    DateTime? now,
  }) {
    final ranked = rank(user, destinations);
    if (ranked.isEmpty) return null;
    final (destination, meters) = ranked.first;
    final categoryName = destination.categoryName?.trim() ?? '';
    return HomeArrival(
      destinationId: destination.id,
      destinationName: destination.name,
      photoAsset: destination.assetPath ?? '',
      xpReward: destination.xpReward,
      distanceLabel: formatDistance(meters),
      travelLabel: travelLabelFor(meters),
      openUntilLabel: openLabel(
        destination.schedule,
        now ?? DateTime.now(),
        fallback: destination.openingHours,
      ),
      categoryLabel: categoryName.isNotEmpty
          ? categoryName
          : destination.category.trim(),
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
      openUntilLabel: openLabel(
        WeeklySchedule.parseText(destination.openingHours),
        DateTime.now(),
        fallback: destination.openingHours,
      ),
      categoryLabel: destination.category,
    );
  }
}

final homeArrivalRepositoryProvider = Provider<HomeArrivalRepository>((ref) {
  return const MockHomeArrivalRepository();
});
