import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

class ResolvedFeedLocation {
  final String location;
  final String spot;
  final String destinationName;
  final bool hasGpsFix;
  final double? accuracyMeters;

  const ResolvedFeedLocation({
    required this.location,
    required this.spot,
    required this.destinationName,
    required this.hasGpsFix,
    this.accuracyMeters,
  });

  static const ResolvedFeedLocation empty = ResolvedFeedLocation(
    location: '',
    spot: '',
    destinationName: '',
    hasGpsFix: false,
  );
}

/// Resolves the initial post/story location from GPS and known destinations:
/// 1. Within check-in radius of a destination -> that destination.
/// 2. Otherwise, when GPS is active -> nearest computed Exploration region.
/// 3. GPS off/unavailable -> empty string so the user can choose or type.
ResolvedFeedLocation resolveFeedLocationFromState(
  UserLocationState locationState,
  List<ExplorationDestination> destinations,
) {
  final LocationFix? fix =
      locationState.demoFix ??
      (locationState.access == LocationAccess.granted
          ? locationState.fix
          : null);
  if (fix == null) {
    return ResolvedFeedLocation.empty;
  }

  ExplorationDestination? nearestWithinRadius;
  var nearestMeters = double.infinity;
  for (final destination in destinations) {
    final meters = HaversineDistanceCalculator.calculateDistanceMeters(
      fix.latitude,
      fix.longitude,
      destination.latitude,
      destination.longitude,
    );
    if (meters <= destination.checkInRadiusMeters && meters < nearestMeters) {
      nearestMeters = meters;
      nearestWithinRadius = destination;
    }
  }

  if (nearestWithinRadius != null) {
    final region = nearestWithinRadius.regionLabel?.trim() ?? '';
    final locationLabel = region.isNotEmpty
        ? '${nearestWithinRadius.name}, $region'
        : nearestWithinRadius.name;
    return ResolvedFeedLocation(
      location: locationLabel,
      spot: 'Spot: ${nearestWithinRadius.name}',
      destinationName: nearestWithinRadius.name,
      hasGpsFix: true,
      accuracyMeters: fix.accuracyMeters,
    );
  }

  final regions = ExplorationRegions.build(destinations);
  final nearestRegion = ExplorationRegions.nearest(
    regions,
    LatLng(fix.latitude, fix.longitude),
  );
  if (nearestRegion != null) {
    return ResolvedFeedLocation(
      location: nearestRegion.name,
      spot: '',
      destinationName: nearestRegion.city,
      hasGpsFix: true,
      accuracyMeters: fix.accuracyMeters,
    );
  }

  return ResolvedFeedLocation(
    location: '',
    spot: '',
    destinationName: '',
    hasGpsFix: true,
    accuracyMeters: fix.accuracyMeters,
  );
}

final feedResolvedLocationProvider = Provider<ResolvedFeedLocation>((ref) {
  final locationState = ref.watch(userLocationProvider);
  final destinations = ref
      .watch(explorationRepositoryProvider)
      .getAllDestinations();
  return resolveFeedLocationFromState(locationState, destinations);
});
