import 'dart:math' as math;

import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';

/// Where the user is along a route: the closest point on the route, how far
/// they are from it, how much is left, and whether they reached the target.
class RouteProgress {
  static const double offRouteMeters = 50;

  /// Routes use the OSRM foot profile, so time is estimated on foot.
  static const double walkingMetersPerMinute = 80;

  /// Index of the route segment start the user is on (0 = first segment).
  final int segmentIndex;
  final LatLng snapped;
  final double distanceFromRouteMeters;
  final double remainingMeters;
  final double distanceToTargetMeters;
  final bool hasArrived;

  const RouteProgress({
    required this.segmentIndex,
    required this.snapped,
    required this.distanceFromRouteMeters,
    required this.remainingMeters,
    required this.distanceToTargetMeters,
    required this.hasArrived,
  });

  bool get isOffRoute => distanceFromRouteMeters > offRouteMeters;

  /// Minutes left on foot.
  int get remainingMinutes {
    return math.max(1, (remainingMeters / walkingMetersPerMinute).ceil());
  }

  static double _meters(LatLng a, LatLng b) {
    return HaversineDistanceCalculator.calculateDistanceMeters(
      a.latitude,
      a.longitude,
      b.latitude,
      b.longitude,
    );
  }

  /// Projects [user] on segment [a]-[b] in a local flat frame (fine for
  /// segments of a few kilometres) and returns the closest point.
  static LatLng _project(LatLng user, LatLng a, LatLng b) {
    final cosLat = math.cos(a.latitude * math.pi / 180);
    final bx = (b.longitude - a.longitude) * cosLat;
    final by = b.latitude - a.latitude;
    final ux = (user.longitude - a.longitude) * cosLat;
    final uy = user.latitude - a.latitude;
    final lengthSquared = bx * bx + by * by;
    if (lengthSquared == 0) return a;
    final t = ((ux * bx + uy * by) / lengthSquared).clamp(0.0, 1.0);
    return LatLng(
      a.latitude + by * t,
      a.longitude + (cosLat == 0 ? 0 : bx * t / cosLat),
    );
  }

  static RouteProgress compute({
    required List<ExplorationRoadNode> path,
    required LatLng user,
    required LatLng target,
    required int arrivalRadiusMeters,
  }) {
    final distanceToTarget = _meters(user, target);
    final hasArrived = distanceToTarget <= arrivalRadiusMeters;
    final points = [for (final n in path) LatLng(n.latitude, n.longitude)];

    if (points.length < 2) {
      return RouteProgress(
        segmentIndex: 0,
        snapped: points.isEmpty ? user : points.first,
        distanceFromRouteMeters: points.isEmpty
            ? 0
            : _meters(user, points.first),
        remainingMeters: distanceToTarget,
        distanceToTargetMeters: distanceToTarget,
        hasArrived: hasArrived,
      );
    }

    var bestIndex = 0;
    var bestPoint = points.first;
    var bestDistance = double.infinity;
    for (var i = 0; i < points.length - 1; i++) {
      final candidate = _project(user, points[i], points[i + 1]);
      final distance = _meters(user, candidate);
      // "<=" so a point exactly on a joint counts as the later segment,
      // which keeps progress moving forward.
      if (distance <= bestDistance) {
        bestDistance = distance;
        bestIndex = i;
        bestPoint = candidate;
      }
    }

    var remaining = _meters(bestPoint, points[bestIndex + 1]);
    for (var i = bestIndex + 1; i < points.length - 1; i++) {
      remaining += _meters(points[i], points[i + 1]);
    }

    return RouteProgress(
      segmentIndex: bestIndex,
      snapped: bestPoint,
      distanceFromRouteMeters: bestDistance,
      remainingMeters: hasArrived ? distanceToTarget : remaining,
      distanceToTargetMeters: distanceToTarget,
      hasArrived: hasArrived,
    );
  }
}

/// Decides when to fetch a new route after the user left the current one:
/// several off-route updates in a row, at most once per [minInterval].
class RerouteTracker {
  static const int requiredOffRouteUpdates = 3;
  static const Duration minInterval = Duration(seconds: 30);

  int _offRouteCount = 0;
  DateTime? _lastReroute;

  bool shouldReroute(RouteProgress progress, DateTime now) {
    if (progress.hasArrived || !progress.isOffRoute) {
      _offRouteCount = 0;
      return false;
    }
    _offRouteCount++;
    if (_offRouteCount < requiredOffRouteUpdates) return false;
    final last = _lastReroute;
    if (last != null && now.difference(last) < minInterval) return false;
    _lastReroute = now;
    _offRouteCount = 0;
    return true;
  }
}
