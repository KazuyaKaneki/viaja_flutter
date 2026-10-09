class QuestItem {
  final String id;
  final String title;
  final String subtitle;
  final int xpReward;
  final int currentProgress;
  final int maxProgress;
  final bool isCompleted;
  final String? badgeRarity;
  final String? badgeTitle;
  final String? imagePath;
  final String? duration;
  final String? difficulty;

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
    this.duration,
    this.difficulty,
  });
}
