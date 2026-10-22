import 'package:viaja_app/core/data/mission_badge_catalog.dart';

enum MissionHistoryCategory { budaya, alam, bahari }

class CompletedWaypoint {
  final String name;
  final DateTime reachedAt;

  const CompletedWaypoint({required this.name, required this.reachedAt});
}

class CompletedMission {
  final String id;
  final String missionId;
  final String title;
  final String destinationId;
  final String destinationName;
  final String regionLabel;
  final MissionHistoryCategory category;
  final String imagePath;
  final DateTime completedAt;
  final Duration duration;
  final double distanceKm;
  final int xpEarned;
  final List<CompletedWaypoint> waypoints;
  final MissionBadgeReward badge;

  const CompletedMission({
    required this.id,
    required this.missionId,
    required this.title,
    required this.destinationId,
    required this.destinationName,
    required this.regionLabel,
    required this.category,
    required this.imagePath,
    required this.completedAt,
    required this.duration,
    required this.distanceKm,
    required this.xpEarned,
    required this.waypoints,
    required this.badge,
  });

  int get waypointCount => waypoints.length;
}
