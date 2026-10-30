import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

/// Where the user is in the visit of one destination. It decides the single
/// main button of the destination (Navigasi, Check-in, Mulai Misi, ...).
enum DestinationStage {
  /// No accurate GPS position yet (or none at all).
  locating,

  /// Accurate position, outside the check-in radius.
  away,

  /// Accurate position inside the check-in radius, not checked in today.
  canCheckIn,

  /// Checked in, and the destination has a mission still to do.
  canStartMission,

  /// A mission of this destination is running.
  missionActive,

  /// Every mission of this destination is finished.
  missionDone,

  /// Checked in, and the destination has no mission.
  checkedIn,
}

class DestinationStageInfo {
  final DestinationStage stage;

  /// Metres to the check-in point; null while there is no accurate position.
  final double? distanceMeters;

  /// Accurate position inside the check-in radius (checked in or not).
  final bool isAtLocation;

  /// Why a location action is disabled, in words for the user.
  final String? reason;

  const DestinationStageInfo({
    required this.stage,
    this.distanceMeters,
    this.isAtLocation = false,
    this.reason,
  });

  @override
  bool operator ==(Object other) =>
      other is DestinationStageInfo &&
      other.stage == stage &&
      other.distanceMeters == distanceMeters &&
      other.isAtLocation == isAtLocation &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(stage, distanceMeters, isAtLocation, reason);
}

/// The stage of [destination] for the signed-in user right now. Everything
/// is worked out per destination: another destination's check-in, arrival or
/// finished mission never changes it.
final destinationStageProvider = Provider.autoDispose
    .family<DestinationStageInfo, ExplorationDestination>((ref, destination) {
      final location = ref.watch(userLocationProvider);
      final overlay = ref.watch(destinationDirectoryProvider);
      final checkedIn = ref.watch(
        isDestinationCheckedInProvider(destination.id),
      );
      final serverId = destination.serverId;
      final runs = serverId == null
          ? const []
          : ref.watch(serverMissionRunsProvider(serverId)).value ?? const [];
      final hasMission =
          runs.isNotEmpty ||
          ref.watch(destinationMissionProvider(destination)) != null;
      final active = ref.watch(explorationActiveMissionViewModelProvider);
      final activeHere = active.destination?.id == destination.id;

      final inProgress =
          runs.any((run) => run.isInProgress) ||
          (activeHere &&
              !active.isMissionCompleted &&
              active.completedWaypointIds.isNotEmpty);
      final allDone = runs.isNotEmpty
          ? runs.every((run) => run.isCompleted)
          : activeHere && active.isMissionCompleted;

      final position = location.demoFix ?? location.fix;
      final accurate = position != null && location.hasAccurateFix;
      double? distance;
      var atLocation = false;
      if (accurate) {
        final target = CheckInTarget.of(destination, overlay);
        distance = target.distanceFrom(position.latLng);
        atLocation = distance <= destination.checkInRadiusMeters;
      }

      DestinationStage stage;
      String? reason;
      if (inProgress) {
        stage = DestinationStage.missionActive;
      } else if (allDone) {
        stage = DestinationStage.missionDone;
      } else if (checkedIn) {
        stage = hasMission
            ? DestinationStage.canStartMission
            : DestinationStage.checkedIn;
      } else if (!accurate) {
        stage = DestinationStage.locating;
        final issue = location.checkInIssue(ref.read(currentTimeProvider)());
        reason =
            issue?.message ?? 'Sedang mencari sinyal GPS. Coba lagi sebentar.';
      } else if (!atLocation) {
        stage = DestinationStage.away;
        reason =
            'Tiba di lokasi untuk check-in '
            '(${HaversineDistanceCalculator.formatDistance(distance!)} lagi).';
      } else {
        stage = DestinationStage.canCheckIn;
      }

      return DestinationStageInfo(
        stage: stage,
        distanceMeters: distance,
        isAtLocation: atLocation,
        reason: reason,
      );
    });
