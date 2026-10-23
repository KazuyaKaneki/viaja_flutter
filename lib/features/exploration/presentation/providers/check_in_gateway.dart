import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/repositories/check_in_repository.dart';
import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';

/// Point and radius the server measures a check-in against: the curated
/// check-in point when the server has one, otherwise the destination pin.
class CheckInTarget {
  final double latitude;
  final double longitude;
  final int radiusMeters;

  const CheckInTarget({
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  factory CheckInTarget.of(
    ExplorationDestination destination,
    DestinationOverlay overlay,
  ) {
    final serverId = destination.serverId;
    final remote = serverId == null ? null : overlay.byServerId(serverId);
    return CheckInTarget(
      latitude: remote?.checkInLatitude ?? destination.latitude,
      longitude: remote?.checkInLongitude ?? destination.longitude,
      radiusMeters: destination.checkInRadiusMeters,
    );
  }

  double distanceFrom(LatLng position) {
    return HaversineDistanceCalculator.calculateDistanceMeters(
      position.latitude,
      position.longitude,
      latitude,
      longitude,
    );
  }
}

abstract class CheckInGateway {
  /// Throws [CheckInFailure] with a user-facing message when refused.
  Future<CheckInResult> submit(
    ExplorationDestination destination, {
    CheckInMethod method = CheckInMethod.gps,
    String? code,
  });
}

class ServerCheckInGateway implements CheckInGateway {
  static const String signInRequiredMessage =
      'Masuk dulu untuk check-in dan mendapatkan XP.';

  final Ref ref;

  const ServerCheckInGateway(this.ref);

  static String notOnServerMessage(String name) =>
      '$name belum terdaftar di server, jadi belum bisa check-in.';

  static String tooFarMessage(String name, double distance, int radius) =>
      'Kamu ${distance.round()} m dari titik check-in $name (maks $radius m).';

  @override
  Future<CheckInResult> submit(
    ExplorationDestination destination, {
    CheckInMethod method = CheckInMethod.gps,
    String? code,
  }) async {
    final session = ref.read(sessionProvider).value;
    if (session == null || !session.hasAccessToken) {
      throw const CheckInFailure(signInRequiredMessage);
    }
    final serverId = destination.serverId;
    if (serverId == null) {
      throw CheckInFailure(notOnServerMessage(destination.name));
    }

    final fix = await ref.read(userLocationProvider.notifier).refreshFix();
    final issue = ref.read(userLocationProvider).checkInIssue(DateTime.now());
    if (issue != null) throw CheckInFailure(issue.message);
    if (fix == null) {
      throw CheckInFailure(CheckInLocationIssue.waitingForFix.message);
    }

    final target = CheckInTarget.of(
      destination,
      ref.read(destinationDirectoryProvider),
    );
    final distance = target.distanceFrom(fix.latLng);
    if (distance > target.radiusMeters) {
      throw CheckInFailure(
        tooFarMessage(destination.name, distance, target.radiusMeters),
      );
    }

    return ref
        .read(checkInRepositoryProvider)
        .checkIn(
          destinationServerId: serverId,
          fix: fix,
          method: method,
          code: code,
        );
  }
}

final checkInGatewayProvider = Provider<CheckInGateway>(
  (ref) => ServerCheckInGateway(ref),
);
