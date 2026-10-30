import 'package:viaja_app/features/streak/data/repositories/streak_remote_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/core/config/sample_data.dart';

abstract class StreakRepository {
  StreakData getStreak({required DateTime today});
}

class MockStreakRepository implements StreakRepository {
  static const int _currentStreak = 5;
  static const int _recordStreak = 12;
  static const int _shieldsUsed = 0;
  static const int _shieldsOwned = 2;
  static const int _shieldCapacity = 3;
  static const int _shieldEarnEveryDays = 7;
  static const int _dailyXpReward = 20;

  static const List<StreakMilestone> milestones = [
    StreakMilestone(
      day: 7,
      reward: '+100 XP',
      rewardType: StreakMilestoneRewardType.xp,
    ),
    StreakMilestone(
      day: 14,
      reward: 'Lencana Api Kecil',
      rewardType: StreakMilestoneRewardType.badge,
    ),
    StreakMilestone(
      day: 30,
      reward: 'Lencana Api Abadi',
      rewardType: StreakMilestoneRewardType.badge,
    ),
  ];

  @override
  StreakData getStreak({required DateTime today}) {
    final day = StreakData.dateOnly(today);
    final lastActive = _shift(day, -1);
    final activeSince = _shift(lastActive, -(_currentStreak - 1));

    final activeDays = <DateTime>{
      ..._run(end: lastActive, length: _currentStreak),
      ..._run(end: _shift(activeSince, -2), length: 3),
      ..._run(end: _shift(activeSince, -8), length: 2),
      ..._run(end: _shift(activeSince, -20), length: _recordStreak),
    };

    return StreakData(
      currentStreak: _currentStreak,
      recordStreak: _recordStreak,
      activeSince: activeSince,
      lastActiveDate: lastActive,
      activeDays: Set.unmodifiable(activeDays),
      milestones: milestones,
      shieldsUsed: _shieldsUsed,
      shieldsOwned: _shieldsOwned,
      shieldCapacity: _shieldCapacity,
      shieldEarnEveryDays: _shieldEarnEveryDays,
      dailyXpReward: _dailyXpReward,
    );
  }

  static DateTime _shift(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static Iterable<DateTime> _run({
    required DateTime end,
    required int length,
  }) sync* {
    for (var i = length - 1; i >= 0; i--) {
      yield _shift(end, -i);
    }
  }
}

/// No streak yet (release builds before the server answers): zero days,
/// the real milestone ladder and shield rules.
class EmptyStreakRepository implements StreakRepository {
  const EmptyStreakRepository();

  @override
  StreakData getStreak({required DateTime today}) {
    final day = StreakData.dateOnly(today);
    return StreakData(
      currentStreak: 0,
      recordStreak: 0,
      activeSince: day,
      lastActiveDate: day,
      activeDays: const {},
      milestones: MockStreakRepository.milestones,
      shieldsUsed: 0,
      shieldsOwned: 0,
      shieldCapacity: MockStreakRepository._shieldCapacity,
      shieldEarnEveryDays: MockStreakRepository._shieldEarnEveryDays,
      dailyXpReward: MockStreakRepository._dailyXpReward,
    );
  }
}

/// Serves the server streak once synced, otherwise the offline sample.
class ServerStreakRepository implements StreakRepository {
  final StreakData data;

  const ServerStreakRepository(this.data);

  @override
  StreakData getStreak({required DateTime today}) => data;
}

final streakRepositoryProvider = Provider<StreakRepository>((ref) {
  final server = ref.watch(serverStreakProvider);
  if (server != null) return ServerStreakRepository(server);
  return SampleData.enabled
      ? MockStreakRepository()
      : const EmptyStreakRepository();
});
