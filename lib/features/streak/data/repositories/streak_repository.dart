import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_remote_repository.dart';

abstract class StreakRepository {
  StreakData getStreak({required DateTime today});
}

class MockStreakRepository implements StreakRepository {
  @override
  StreakData getStreak({required DateTime today}) {
    return const EmptyStreakRepository().getStreak(today: today);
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
      milestones: const [],
      shieldsUsed: 0,
      shieldsOwned: 0,
      shieldCapacity: 0,
      shieldEarnEveryDays: 0,
      dailyXpReward: 0,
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
  return const EmptyStreakRepository();
});
