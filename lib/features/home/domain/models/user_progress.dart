import 'package:viaja_app/core/utils/level_formula.dart';

const int initialUserLevel = 14;
const int initialCurrentXp = 1200;
const int initialNextLevelXp = 4250;
const int initialTotalXp = 33700;
const int initialWeeklyXp = 880;
const int weeklyTierTargetXp = 1200;
const int xpPerKey = 400;

class UserProgress {
  final int currentXp;
  final int nextLevelXp;
  final int weeklyXp;
  final int level;
  final int totalXp;
  final bool isFromServer;

  const UserProgress({
    this.currentXp = initialCurrentXp,
    this.nextLevelXp = initialNextLevelXp,
    this.weeklyXp = initialWeeklyXp,
    this.level = initialUserLevel,
    this.totalXp = initialTotalXp,
    this.isFromServer = false,
  });

  factory UserProgress.fromTotalXp(int totalXp, {int weeklyXp = 0}) {
    final level = LevelFormula.levelForXp(totalXp);
    return UserProgress(
      currentXp: totalXp - LevelFormula.totalXpToReach(level),
      nextLevelXp: LevelFormula.xpForLevel(level),
      weeklyXp: weeklyXp,
      level: level,
      totalXp: totalXp,
    );
  }

  factory UserProgress.fromApi(Map<String, dynamic> json) {
    int read(String key, int fallback) {
      final value = json[key];
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? fallback;
      return fallback;
    }

    final totalXp = read('total_xp', read('current_xp', 0));
    final derived = UserProgress.fromTotalXp(totalXp);
    return UserProgress(
      currentXp: read('xp_in_level', derived.currentXp),
      nextLevelXp: read('xp_for_level', derived.nextLevelXp),
      weeklyXp: read('weekly_xp', 0),
      level: read('level', derived.level),
      totalXp: totalXp,
      isFromServer: true,
    );
  }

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
  String get formattedTotalXp => formatNumber(totalXp);
  String get compactTotalXp {
    if (totalXp < 1000) return '$totalXp XP';
    final value = (totalXp / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return '${value}k XP';
  }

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
    int? totalXp,
    bool? isFromServer,
  }) {
    return UserProgress(
      currentXp: currentXp ?? this.currentXp,
      nextLevelXp: nextLevelXp ?? this.nextLevelXp,
      weeklyXp: weeklyXp ?? this.weeklyXp,
      level: level ?? this.level,
      totalXp: totalXp ?? this.totalXp,
      isFromServer: isFromServer ?? this.isFromServer,
    );
  }
}
