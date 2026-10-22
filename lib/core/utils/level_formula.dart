class LevelFormula {
  LevelFormula._();

  static const int baseXp = 1000;
  static const int stepXp = 250;

  static int xpForLevel(int level) {
    final safeLevel = level < 1 ? 1 : level;
    return baseXp + (safeLevel - 1) * stepXp;
  }

  static int totalXpToReach(int level) {
    final steps = level - 1 < 0 ? 0 : level - 1;
    final pairs = steps - 1 < 0 ? 0 : steps - 1;
    return steps * baseXp + (stepXp * steps * pairs) ~/ 2;
  }

  static int levelForXp(int totalXp) {
    final safeXp = totalXp < 0 ? 0 : totalXp;
    var level = 1;
    while (safeXp >= totalXpToReach(level + 1)) {
      level++;
    }
    return level;
  }
}
