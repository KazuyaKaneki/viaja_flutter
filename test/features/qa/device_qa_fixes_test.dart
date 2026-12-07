import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/features/home/data/repositories/home_arrival_repository.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('Rating tanpa ulasan', () {
    test('nilai bawaan database tidak dipakai', () {
      final destination = RemoteDestination.fromJson({
        'id': 1,
        'name': 'Uji',
        'rating': 4.8,
        'reviews_count': 0,
        'reviews_avg_rating': null,
      });
      expect(destination.rating, isNull);
      expect(destination.reviewCount, 0);
    });

    test('rata-rata ulasan tetap dipakai', () {
      final destination = RemoteDestination.fromJson({
        'id': 1,
        'name': 'Uji',
        'rating': 4.8,
        'reviews_count': 2,
        'reviews_avg_rating': '3.5',
      });
      expect(destination.rating, 3.5);
    });
  });

  group('Jam buka di Beranda', () {
    final schedule = WeeklySchedule.parseText('08.00–17.00');
    // 7 Des 2026; jadwal memakai WIB (UTC+7).
    DateTime wib(int hour, int minute) =>
        DateTime.utc(2026, 12, 7, hour - 7, minute);

    test('saat buka dan sesudah tutup', () {
      expect(
        MockHomeArrivalRepository.openLabel(schedule, wib(16, 0)),
        'Buka sampai 17.00',
      );
      expect(
        MockHomeArrivalRepository.openLabel(schedule, wib(17, 19)),
        'Tutup · Buka besok 08.00',
      );
    });

    test('jam tidak diketahui memakai teks cadangan', () {
      expect(
        MockHomeArrivalRepository.openLabel(null, wib(10, 0), fallback: 'x'),
        'x',
      );
    });
  });

  test('target kalender streak yang putus dihitung dari hari ini', () {
    final lastActive = DateTime(2026, 12, 2);
    final container = ProviderContainer(
      overrides: [
        streakClockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 17)),
        streakRepositoryProvider.overrideWithValue(
          ServerStreakRepository(
            StreakData(
              currentStreak: 0,
              recordStreak: 1,
              activeSince: lastActive,
              lastActiveDate: lastActive,
              activeDays: {lastActive},
              milestones: const [
                StreakMilestone(
                  day: 7,
                  reward: '+100 XP',
                  rewardType: StreakMilestoneRewardType.xp,
                ),
              ],
              shieldsUsed: 0,
              shieldsOwned: 0,
              shieldCapacity: 3,
              shieldEarnEveryDays: 7,
              dailyXpReward: 20,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(streakViewModelProvider).targetDate,
      DateTime(2026, 12, 13),
    );
  });
}
