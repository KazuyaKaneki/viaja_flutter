const int initialUserLevel = 14;
const int initialCurrentXp = 4200;
const int initialNextLevelXp = 5000;
const int initialWeeklyXp = 880;
const int xpPerLevelIncrement = 1000;
const int weeklyTierTargetXp = 1200;
const int xpPerKey = 400;

class UserProgress {
  final int currentXp;
  final int nextLevelXp;
  final int weeklyXp;
  final int level;

  const UserProgress({
    this.currentXp = initialCurrentXp,
    this.nextLevelXp = initialNextLevelXp,
    this.weeklyXp = initialWeeklyXp,
    this.level = initialUserLevel,
  });

  int get xpToNextTier =>
      (weeklyTierTargetXp - weeklyXp).clamp(0, weeklyTierTargetXp);

  bool get isTierTargetReached => weeklyXp >= weeklyTierTargetXp;

  double get levelProgressRatio {
    if (nextLevelXp <= 0) return 0.0;
    return (currentXp / nextLevelXp).clamp(0.0, 1.0);
  }

  double get tierProgressRatio {
    if (weeklyTierTargetXp <= 0) return 0.0;
    return (weeklyXp / weeklyTierTargetXp).clamp(0.0, 1.0);
  }

  static String formatNumber(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    final len = str.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  String get formattedCurrentXp => formatNumber(currentXp);
  String get formattedNextLevelXp => formatNumber(nextLevelXp);
  String get formattedWeeklyXp => formatNumber(weeklyXp);
  String get formattedXpToNextTier => formatNumber(xpToNextTier);
  String get formattedXpSummary =>
      '$formattedCurrentXp/$formattedNextLevelXp XP';

  UserProgress copyWith({
    int? currentXp,
    int? nextLevelXp,
    int? weeklyXp,
    int? level,
  }) {
    return UserProgress(
      currentXp: currentXp ?? this.currentXp,
      nextLevelXp: nextLevelXp ?? this.nextLevelXp,
      weeklyXp: weeklyXp ?? this.weeklyXp,
      level: level ?? this.level,
    );
  }
}
