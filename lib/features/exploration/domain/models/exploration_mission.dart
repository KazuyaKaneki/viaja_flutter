import 'package:viaja_app/features/exploration/domain/models/exploration_geo_point.dart';

class MissionLinkedBadge {
  final String id;
  final String name;
  final String description;
  final int xpReward;
  final String? difficulty;
  final String iconKey;

  const MissionLinkedBadge({
    required this.id,
    required this.name,
    this.description = '',
    this.xpReward = 0,
    this.difficulty,
    this.iconKey = 'star',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'xp_reward': xpReward,
      'difficulty': difficulty,
      'icon_key': iconKey,
    };
  }

  factory MissionLinkedBadge.fromJson(Map<String, dynamic> json) {
    final xpRaw = json['xp_reward'] ?? json['xpReward'];
    return MissionLinkedBadge(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Lencana Misi').toString(),
      description: (json['description'] ?? '').toString(),
      xpReward: xpRaw is num ? xpRaw.toInt() : int.tryParse('${xpRaw ?? 0}') ?? 0,
      difficulty: json['difficulty']?.toString(),
      iconKey: (json['icon_key'] ?? json['iconKey'] ?? 'star').toString(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MissionLinkedBadge &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.xpReward == xpReward &&
        other.difficulty == difficulty &&
        other.iconKey == iconKey;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, xpReward, difficulty, iconKey);
}

class ExplorationMission {
  final String id;
  final String title;
  final int xpReward;
  final int waypointCount;
  final int durationMinutes;
  final String difficulty;
  final bool unlockedOnlyAtLocation;
  final List<ExplorationGeoPoint> waypoints;
  final MissionLinkedBadge? linkedBadge;

  const ExplorationMission({
    required this.id,
    required this.title,
    required this.xpReward,
    required this.waypointCount,
    required this.durationMinutes,
    required this.difficulty,
    this.unlockedOnlyAtLocation = true,
    this.waypoints = const [],
    this.linkedBadge,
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
    MissionLinkedBadge? Function()? linkedBadge,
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
      linkedBadge: linkedBadge != null ? linkedBadge() : this.linkedBadge,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'xpReward': xpReward,
      'waypointCount': waypointCount,
      'durationMinutes': durationMinutes,
      'difficulty': difficulty,
      'unlockedOnlyAtLocation': unlockedOnlyAtLocation,
      'waypoints': waypoints.map((wp) => wp.toJson()).toList(),
      if (linkedBadge != null) 'linkedBadge': linkedBadge!.toJson(),
    };
  }

  factory ExplorationMission.fromJson(Map<String, dynamic> json) {
    final badgeJson = json['linkedBadge'] ?? json['badge'];
    return ExplorationMission(
      id: json['id'] as String,
      title: json['title'] as String,
      xpReward: (json['xpReward'] as num).toInt(),
      waypointCount: (json['waypointCount'] as num).toInt(),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      difficulty: json['difficulty'] as String,
      unlockedOnlyAtLocation: json['unlockedOnlyAtLocation'] as bool? ?? true,
      waypoints:
          (json['waypoints'] as List<dynamic>?)
              ?.map(
                (e) => ExplorationGeoPoint.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      linkedBadge: badgeJson is Map<String, dynamic>
          ? MissionLinkedBadge.fromJson(badgeJson)
          : null,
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
        other.unlockedOnlyAtLocation == unlockedOnlyAtLocation &&
        other.linkedBadge == linkedBadge;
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
    linkedBadge,
  );
}
