enum StreakMilestoneRewardType { xp, badge }

enum StreakMilestoneStatus { reached, current, locked }

enum StreakWeekDayStatus { done, today, missed, future }

class StreakMilestone {
  final int day;
  final String reward;
  final StreakMilestoneRewardType rewardType;

  const StreakMilestone({
    required this.day,
    required this.reward,
    required this.rewardType,
  });
}

class StreakWeekDay {
  final String label;
  final DateTime date;
  final StreakWeekDayStatus status;

  const StreakWeekDay({
    required this.label,
    required this.date,
    required this.status,
  });
}

class StreakData {
  final int currentStreak;
  final int recordStreak;
  final DateTime activeSince;
  final DateTime lastActiveDate;
  final Set<DateTime> activeDays;
  final List<StreakMilestone> milestones;
  final int shieldsUsed;
  final int shieldsOwned;
  final int shieldCapacity;
  final int shieldEarnEveryDays;
  final int dailyXpReward;

  const StreakData({
    required this.currentStreak,
    required this.recordStreak,
    required this.activeSince,
    required this.lastActiveDate,
    required this.activeDays,
    required this.milestones,
    required this.shieldsUsed,
    this.shieldsOwned = 0,
    this.shieldCapacity = 3,
    this.shieldEarnEveryDays = 7,
    required this.dailyXpReward,
  });

  bool isActive(DateTime date) => activeDays.contains(dateOnly(date));

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
