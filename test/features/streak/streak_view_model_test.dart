import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/utils/streak_formatters.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

void main() {
  ProviderContainer containerAt(DateTime now) {
    final container = ProviderContainer(
      overrides: [streakClockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('derives streak summary from dummy data relative to today', () {
    final container = containerAt(DateTime(2026, 10, 10, 12, 40));
    final state = container.read(streakViewModelProvider);

    expect(state.currentStreak, 5);
    expect(state.recordStreak, 12);
    expect(state.activeSince, DateTime(2026, 10, 5));
    expect(state.activeDaysThisMonth, 8);
    expect(state.shieldsUsed, 0);
    expect(state.targetDays, 7);
    expect(state.daysToTarget, 2);
    expect(state.targetDate, DateTime(2026, 10, 11));
    expect(state.timeLeftToday, const Duration(hours: 11, minutes: 20));
    expect(state.weekDoneCount, 5);
    expect(state.weekDays[5].status, StreakWeekDayStatus.today);
    expect(state.weekDays[6].status, StreakWeekDayStatus.future);
    expect(state.isActive(DateTime(2026, 10, 4)), isFalse);
    expect(state.isActive(DateTime(2026, 10, 3)), isTrue);
    expect(state.shareText, 'Aku sudah menjaga streak 5 hari di Viaja! 🔥');
  });

  test('milestone statuses follow current streak', () {
    final state = containerAt(DateTime(2026, 10, 10))
        .read(streakViewModelProvider);
    final statuses = state.milestones.map(state.milestoneStatus).toList();

    expect(statuses, [
      StreakMilestoneStatus.current,
      StreakMilestoneStatus.locked,
      StreakMilestoneStatus.locked,
    ]);
    expect(state.milestoneTrackProgress, closeTo(5 / 7 / 6, 0.0001));
  });

  test('month navigation moves across years', () {
    final container = containerAt(DateTime(2026, 1, 15, 9));
    final notifier = container.read(streakViewModelProvider.notifier);

    notifier.showPreviousMonth();
    expect(
      container.read(streakViewModelProvider).visibleMonth,
      DateTime(2025, 12),
    );

    notifier.showNextMonth();
    notifier.showNextMonth();
    expect(
      container.read(streakViewModelProvider).visibleMonth,
      DateTime(2026, 2),
    );

    notifier.showCurrentMonth();
    expect(
      container.read(streakViewModelProvider).isViewingCurrentMonth,
      isTrue,
    );
  });

  test('real clock keeps the streak ending yesterday', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final state = container.read(streakViewModelProvider);
    final yesterday = DateTime(
      state.today.year,
      state.today.month,
      state.today.day - 1,
    );

    expect(state.isActive(yesterday), isTrue);
    expect(state.isActive(state.today), isFalse);
    expect(
      state.activeSince,
      DateTime(yesterday.year, yesterday.month, yesterday.day - 4),
    );
  });

  test('formatters use Indonesian labels', () {
    expect(StreakFormatters.monthYear(DateTime(2026, 10)), 'Oktober 2026');
    expect(StreakFormatters.shortDate(DateTime(2026, 10, 5)), '5 Okt 2026');
    expect(
      StreakFormatters.countdown(const Duration(hours: 11, minutes: 20)),
      '11j 20m',
    );
  });
}
