import 'package:viaja_app/features/exploration/domain/models/exploration_geo_point.dart';

class ExplorationMission {
  final String id;
  final String title;
  final int xpReward;
  final int waypointCount;
  final int durationMinutes;
  final String difficulty;
  final bool unlockedOnlyAtLocation;
  final List<ExplorationGeoPoint> waypoints;

  const ExplorationMission({
    required this.id,
    required this.title,
    required this.xpReward,
    required this.waypointCount,
    required this.durationMinutes,
    required this.difficulty,
    this.unlockedOnlyAtLocation = true,
    this.waypoints = const [],
  });

  ExplorationMission copyWith({
    String? id,
    String? title,
    int? xpReward,
    int? waypointCount,
    int? durationMinutes,
    String? difficulty,
    bool? unlockedOnlyAtLocation,
    List<ExplorationGeoPoint>? waypoints,
  }) {
    return ExplorationMission(
      id: id ?? this.id,
      title: title ?? this.title,
      xpReward: xpReward ?? this.xpReward,
      waypointCount: waypointCount ?? this.waypointCount,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      difficulty: difficulty ?? this.difficulty,
      unlockedOnlyAtLocation:
          unlockedOnlyAtLocation ?? this.unlockedOnlyAtLocation,
      waypoints: waypoints ?? this.waypoints,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExplorationMission &&
        other.id == id &&
        other.title == title &&
        other.xpReward == xpReward &&
        other.waypointCount == waypointCount &&
        other.durationMinutes == durationMinutes &&
        other.difficulty == difficulty &&
        other.unlockedOnlyAtLocation == unlockedOnlyAtLocation;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        xpReward,
        waypointCount,
        durationMinutes,
        difficulty,
        unlockedOnlyAtLocation,
      );
}
