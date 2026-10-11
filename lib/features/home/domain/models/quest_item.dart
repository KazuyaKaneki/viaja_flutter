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
  });

  bool isLocked(int userLevel) {
    if (requiredLevel == null) return false;
    return userLevel < requiredLevel!;
  }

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
        other.distanceKm == distanceKm;
  }

  @override
  int get hashCode => Object.hash(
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
      );
}
