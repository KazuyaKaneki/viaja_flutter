enum MissionDifficulty { easy, medium, hard }

enum MissionRarity { common, rare, epic, legendary }

enum MissionSortOption { nearest, highestXp, shortestDuration }

class QuestItem {
  final String id;
  final String title;
  final String subtitle;
  final int xpReward;
  final int currentProgress;
  final int maxProgress;
  final bool isCompleted;
  final MissionRarity? badgeRarity;
  final String? badgeTitle;
  final String? imagePath;
  final int durationMinutes;
  final int waypointCount;
  final MissionDifficulty difficulty;
  final int? requiredLevel;
  final String regionId;
  final double distanceKm;

  /// Server quests only: cover photo URL of the destination.
  final String? imageUrl;

  /// Server quests only: server id of the quest destination.
  final int? destinationId;

  /// Server quests only: destination position, for the distance.
  final double? latitude;
  final double? longitude;

  /// Server quests only: "City, Province" and the city of the region.
  final String? regionName;
  final String? city;

  const QuestItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.xpReward,
    required this.currentProgress,
    required this.maxProgress,
    this.isCompleted = false,
    this.badgeRarity,
    this.badgeTitle,
    this.imagePath,
    required this.durationMinutes,
    required this.waypointCount,
    required this.difficulty,
    this.requiredLevel,
    this.regionId = 'magelang',
    this.distanceKm = 0.0,
    this.imageUrl,
    this.destinationId,
    this.latitude,
    this.longitude,
    this.regionName,
    this.city,
  });

  bool isLocked(int userLevel) {
    if (requiredLevel == null) return false;
    return userLevel < requiredLevel!;
  }

  /// Started but not finished: some waypoints done, not all.
  bool get isInProgress =>
      !isCompleted && currentProgress > 0 && currentProgress < maxProgress;

  double get progressRatio =>
      maxProgress > 0 ? (currentProgress / maxProgress).clamp(0.0, 1.0) : 0.0;

  bool get hasCoordinates => latitude != null && longitude != null;

  QuestItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    int? xpReward,
    int? currentProgress,
    int? maxProgress,
    bool? isCompleted,
    MissionRarity? badgeRarity,
    String? badgeTitle,
    String? imagePath,
    int? durationMinutes,
    int? waypointCount,
    MissionDifficulty? difficulty,
    int? requiredLevel,
    String? regionId,
    double? distanceKm,
    String? imageUrl,
    int? destinationId,
    double? latitude,
    double? longitude,
    String? regionName,
    String? city,
  }) {
    return QuestItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      xpReward: xpReward ?? this.xpReward,
      currentProgress: currentProgress ?? this.currentProgress,
      maxProgress: maxProgress ?? this.maxProgress,
      isCompleted: isCompleted ?? this.isCompleted,
      badgeRarity: badgeRarity ?? this.badgeRarity,
      badgeTitle: badgeTitle ?? this.badgeTitle,
      imagePath: imagePath ?? this.imagePath,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      waypointCount: waypointCount ?? this.waypointCount,
      difficulty: difficulty ?? this.difficulty,
      requiredLevel: requiredLevel ?? this.requiredLevel,
      regionId: regionId ?? this.regionId,
      distanceKm: distanceKm ?? this.distanceKm,
      imageUrl: imageUrl ?? this.imageUrl,
      destinationId: destinationId ?? this.destinationId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      regionName: regionName ?? this.regionName,
      city: city ?? this.city,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuestItem &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.xpReward == xpReward &&
        other.currentProgress == currentProgress &&
        other.maxProgress == maxProgress &&
        other.isCompleted == isCompleted &&
        other.badgeRarity == badgeRarity &&
        other.badgeTitle == badgeTitle &&
        other.imagePath == imagePath &&
        other.durationMinutes == durationMinutes &&
        other.waypointCount == waypointCount &&
        other.difficulty == difficulty &&
        other.requiredLevel == requiredLevel &&
        other.regionId == regionId &&
        other.distanceKm == distanceKm &&
        other.imageUrl == imageUrl &&
        other.destinationId == destinationId &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.regionName == regionName &&
        other.city == city;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    subtitle,
    xpReward,
    currentProgress,
    maxProgress,
    isCompleted,
    badgeRarity,
    badgeTitle,
    imagePath,
    durationMinutes,
    waypointCount,
    difficulty,
    requiredLevel,
    regionId,
    distanceKm,
    imageUrl,
    destinationId,
    latitude,
    longitude,
    regionName,
    city,
  ]);
}
