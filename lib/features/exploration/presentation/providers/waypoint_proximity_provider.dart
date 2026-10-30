import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

/// How close the user is to the waypoint the active mission waits for.
class WaypointProximity {
  /// Metres to the waypoint; null without an accurate GPS position.
  final double? distanceMeters;

  /// Accurate position inside the waypoint's scan radius.
  final bool inRange;

  /// Scan radius of the waypoint (from the server), in metres.
  final int radiusMeters;

  /// Why the user is not in range, in words for the user.
  final String? reason;

  const WaypointProximity({
    this.distanceMeters,
    this.inRange = false,
    this.radiusMeters = 0,
    this.reason,
  });

  /// Farther than this from the waypoint counts as "walked away".
  bool get hasWalkedAway {
    final distance = distanceMeters;
    return distance != null && distance > radiusMeters * 1.5;
  }

  @override
  bool operator ==(Object other) =>
      other is WaypointProximity &&
      other.distanceMeters == distanceMeters &&
      other.inRange == inRange &&
      other.radiusMeters == radiusMeters &&
      other.reason == reason;

  @override
  int get hashCode =>
      Object.hash(distanceMeters, inRange, radiusMeters, reason);
}

/// Distance to the current waypoint of the active mission. Only an accurate
/// GPS position counts: tapping the map never "arrives" anywhere.
final waypointProximityProvider = Provider.autoDispose<WaypointProximity>((
  ref,
) {
  final mission = ref.watch(explorationActiveMissionViewModelProvider);
  if (mission.destination == null || mission.waypoints.isEmpty) {
    return const WaypointProximity();
  }
  final waypoint = mission.currentWaypoint;
  final radius = waypoint.scanRadiusMeters;
  final location = ref.watch(userLocationProvider);
  final position = location.demoFix ?? location.fix;
  if (position == null || !location.hasAccurateFix) {
    final issue = location.checkInIssue(DateTime.now());
    return WaypointProximity(
      radiusMeters: radius,
      reason:
          issue?.message ?? 'Sedang mencari sinyal GPS. Coba lagi sebentar.',
    );
  }
  final distance = HaversineDistanceCalculator.calculateDistanceMeters(
    position.latitude,
    position.longitude,
    waypoint.latitude,
    waypoint.longitude,
  );
  final inRange = distance <= radius;
  return WaypointProximity(
    distanceMeters: distance,
    inRange: inRange,
    radiusMeters: radius,
    reason: inRange
        ? null
        : 'Belum dalam jangkauan waypoint '
              '(${HaversineDistanceCalculator.formatDistance(distance)} lagi, '
              'radius $radius m).',
  );
});
