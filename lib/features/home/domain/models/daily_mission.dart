enum DailyMissionType { login, stamp, share }

class DailyMission {
  final String id;
  final String title;
  final String subtitle;
  final int xpReward;
  final bool isCompleted;

  /// Finished on the server but its XP not claimed yet.
  final bool isClaimable;
  final int? currentProgress;
  final int? targetProgress;
  final String? actionText;
  final DailyMissionType type;

  const DailyMission({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.xpReward,
    this.isCompleted = false,
    this.isClaimable = false,
    this.currentProgress,
    this.targetProgress,
    this.actionText,
    required this.type,
  });

  DailyMission copyWith({
    String? id,
    String? title,
    String? subtitle,
    int? xpReward,
    bool? isCompleted,
    bool? isClaimable,
    int? currentProgress,
    int? targetProgress,
    String? actionText,
    DailyMissionType? type,
  }) {
    return DailyMission(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      xpReward: xpReward ?? this.xpReward,
      isCompleted: isCompleted ?? this.isCompleted,
      isClaimable: isClaimable ?? this.isClaimable,
      currentProgress: currentProgress ?? this.currentProgress,
      targetProgress: targetProgress ?? this.targetProgress,
      actionText: actionText ?? this.actionText,
      type: type ?? this.type,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DailyMission &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.xpReward == xpReward &&
        other.isCompleted == isCompleted &&
        other.isClaimable == isClaimable &&
        other.currentProgress == currentProgress &&
        other.targetProgress == targetProgress &&
        other.actionText == actionText &&
        other.type == type;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    subtitle,
    xpReward,
    isCompleted,
    isClaimable,
    currentProgress,
    targetProgress,
    actionText,
    type,
  );
}
