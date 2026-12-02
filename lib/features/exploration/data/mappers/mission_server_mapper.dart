import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';

/// A server mission with the user's progress, as the active mission needs it.
class ServerMissionRun {
  final int missionId;
  final String title;
  final int durationMinutes;
  final int completionBonusXp;
  final bool completionBonusAwarded;
  final bool isCompleted;

  /// The user began this mission (some waypoint done) and has not finished it.
  final bool isInProgress;
  final List<ExplorationWaypointTask> waypoints;
  final Set<String> completedWaypointIds;
  final int currentWaypointIndex;
  final int accumulatedXp;
  final MissionLinkedBadge? linkedBadge;

  const ServerMissionRun({
    required this.missionId,
    required this.title,
    this.durationMinutes = 0,
    required this.completionBonusXp,
    required this.completionBonusAwarded,
    required this.isCompleted,
    this.isInProgress = false,
    required this.waypoints,
    required this.completedWaypointIds,
    required this.currentWaypointIndex,
    required this.accumulatedXp,
    this.linkedBadge,
  });

  /// All the XP the mission can give: every waypoint plus the bonus.
  int get totalXp =>
      waypoints.fold<int>(completionBonusXp, (sum, wp) => sum + wp.xpReward);
}

/// Maps GET /api/missions/{id}/progress to the active mission's models.
class MissionServerMapper {
  static String waypointId(Object? stepId) => 'srv-step-$stepId';

  static int? stepIdOf(ExplorationWaypointTask waypoint) =>
      waypoint.id.startsWith('srv-step-')
      ? int.tryParse(waypoint.id.substring('srv-step-'.length))
      : null;

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

  static double _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}') ?? 0;

  static String _text(Object? value, String fallback) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  static ServerMissionRun run(Map<String, dynamic> json) {
    final mission = json['mission'] is Map<String, dynamic>
        ? json['mission'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final progress = json['progress'] is Map<String, dynamic>
        ? json['progress'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final steps = (json['steps'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final missionId = _int(mission['id']);

    final waypoints = <ExplorationWaypointTask>[];
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      final next = i + 1 < steps.length ? steps[i + 1] : null;
      final radius = _int(step['radius_meters']) > 0
          ? _int(step['radius_meters'])
          : 50;
      final title = _text(step['title'], 'Waypoint ${i + 1}');
      final place = _text(step['location_description'], title);
      final target = _text(step['target_title'], title);
      final hint = _text(
        step['target_hint'],
        'Masuk area radius $radius m lalu ketuk Konfirmasi Tiba di Waypoint.',
      );
      waypoints.add(
        ExplorationWaypointTask(
          id: waypointId(step['id']),
          missionId: 'srv-$missionId',
          number: _int(step['step_number']),
          title: title,
          subtitle: place,
          listDescription: _text(step['description'], hint),
          xpReward: _int(step['xp_reward']),
          instructionTitle: target,
          instructionSubtitle: hint,
          distanceText: '',
          durationText: '',
          autoOpenHint:
              'Masuk area radius $radius m lalu konfirmasi kedatanganmu.',
          nearDistanceMeters: radius,
          scanRadiusMeters: radius,
          verificationType: 'gps',
          latitude: _double(step['latitude']),
          longitude: _double(step['longitude']),
          targetTitle: target,
          targetSubtitle: hint,
          isLastWaypoint: next == null,
          aiAnalyzingText: 'Mengonfirmasi lokasi GPS...',
          aiMatchedSubtitle: 'Lokasi masuk area radius waypoint.',
          verifiedLocationSubtitle: place,
          isQrVerifiedBadge: false,
          nextPreviewText: next == null
              ? 'Semua titik selesai!'
              : _text(next['title'], 'Waypoint berikutnya'),
          nextDistanceDurationText: '',
          photoSubject: '',
          photoReferenceUrls: const [],
          hasPlaqueCode: false,
        ),
      );
    }

    final completed = <String>{
      for (final step in steps)
        if (step['status'] == 'completed') waypointId(step['id']),
    };
    final currentIndex = steps.indexWhere((s) => s['status'] == 'current');
    final badgeJson = mission['badge'];

    return ServerMissionRun(
      missionId: missionId,
      title: _text(mission['title'], 'Misi'),
      durationMinutes: _int(mission['estimated_duration_mins']),
      completionBonusXp: _int(mission['completion_bonus_xp']),
      completionBonusAwarded: progress['completion_bonus_awarded'] == true,
      isCompleted: progress['status'] == 'completed',
      isInProgress: progress['status'] == 'in_progress',
      waypoints: waypoints,
      completedWaypointIds: completed,
      currentWaypointIndex: currentIndex < 0
          ? (waypoints.isEmpty ? 0 : waypoints.length - 1)
          : currentIndex,
      accumulatedXp: _int(progress['accumulated_xp']),
      linkedBadge: badgeJson is Map<String, dynamic>
          ? MissionLinkedBadge.fromJson(badgeJson)
          : null,
    );
  }
}
