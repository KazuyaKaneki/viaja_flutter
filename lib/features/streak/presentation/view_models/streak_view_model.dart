import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';

const List<String> streakWeekdayLabels = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

final streakClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

class StreakState {
  final StreakData data;
  final DateTime now;
  final DateTime visibleMonth;

  const StreakState({
    required this.data,
    required this.now,
    required this.visibleMonth,
  });

  DateTime get today => StreakData.dateOnly(now);
  int get currentStreak => data.currentStreak;
  int get recordStreak => data.recordStreak;
  DateTime get activeSince => data.activeSince;
  int get shieldsUsed => data.shieldsUsed;
  int get shieldsOwned => data.shieldsOwned.clamp(0, data.shieldCapacity);
  int get shieldCapacity => data.shieldCapacity;
  bool get isShieldFull => shieldsOwned >= shieldCapacity;
  bool get isProtected => shieldsOwned > 0;

  int get shieldCycleDays {
    final every = data.shieldEarnEveryDays;
    if (every <= 0) return 0;
    final remainder = currentStreak % every;
    return remainder == 0 && currentStreak > 0 ? every : remainder;
  }

  int get daysToNextShield =>
      isShieldFull ? 0 : data.shieldEarnEveryDays - shieldCycleDays;

  double get shieldProgress => data.shieldEarnEveryDays <= 0
      ? 0
      : shieldCycleDays / data.shieldEarnEveryDays;
  int get dailyXpReward => data.dailyXpReward;
  List<StreakMilestone> get milestones => data.milestones;

  String get shareText =>
      'Aku sudah menjaga streak $currentStreak hari di Viaja! 🔥';

  StreakMilestone? get nextMilestone {
    if (milestones.isEmpty) return null;
    return milestones.firstWhere(
      (m) => m.day > currentStreak,
      orElse: () => milestones.last,
    );
  }

  int get targetDays => nextMilestone?.day ?? 0;

  int get daysToTarget =>
      (targetDays - currentStreak).clamp(0, targetDays).toInt();

  DateTime? get targetDate {
    if (daysToTarget <= 0) return null;
    // A running streak counts on from its last active day; a broken one has
    // to start again, today at the earliest.
    final from = currentStreak > 0
        ? data.lastActiveDate
        : DateTime(today.year, today.month, today.day - 1);
    return DateTime(from.year, from.month, from.day + daysToTarget);
  }

  int get activeDaysThisMonth => data.activeDays
      .where((d) => d.year == today.year && d.month == today.month)
      .length;

  Duration get timeLeftToday {
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final left = midnight.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  DateTime get weekStart =>
      DateTime(today.year, today.month, today.day - (today.weekday - 1));

  List<StreakWeekDay> get weekDays {
    final start = weekStart;
    return List.generate(7, (i) {
      final date = DateTime(start.year, start.month, start.day + i);
      return StreakWeekDay(
        label: streakWeekdayLabels[i],
        date: date,
        status: dayStatus(date),
      );
    });
  }

  int get weekDoneCount =>
      weekDays.where((d) => d.status == StreakWeekDayStatus.done).length;

  /// True once the user earned XP today, so today's streak is safe.
  bool get isActiveToday => data.isActive(today);

  StreakWeekDayStatus dayStatus(DateTime date) {
    final day = StreakData.dateOnly(date);
    if (day == today) {
      return isActiveToday
          ? StreakWeekDayStatus.done
          : StreakWeekDayStatus.today;
    }
    if (data.isActive(day)) return StreakWeekDayStatus.done;
    if (day.isAfter(today)) return StreakWeekDayStatus.future;
    return StreakWeekDayStatus.missed;
  }

  bool isActive(DateTime date) => data.isActive(date);

  bool isToday(DateTime date) => StreakData.dateOnly(date) == today;

  bool isTargetDay(DateTime date) {
    final target = targetDate;
    return target != null && StreakData.dateOnly(date) == target;
  }

  bool isFuture(DateTime date) => StreakData.dateOnly(date).isAfter(today);

  StreakMilestoneStatus milestoneStatus(StreakMilestone milestone) {
    if (currentStreak >= milestone.day) return StreakMilestoneStatus.reached;
    if (milestone.day == nextMilestone?.day) {
      return StreakMilestoneStatus.current;
    }
    return StreakMilestoneStatus.locked;
  }

  double get milestoneTrackProgress {
    final count = milestones.length;
    if (count == 0) return 0;
    var previousDay = 0;
    var previousPosition = 0.0;
    for (var i = 0; i < count; i++) {
      final position = (2 * i + 1) / (2 * count);
      final day = milestones[i].day;
      if (currentStreak <= day) {
        final span = day - previousDay;
        final ratio = span <= 0 ? 1.0 : (currentStreak - previousDay) / span;
        return previousPosition + (position - previousPosition) * ratio;
      }
      previousDay = day;
      previousPosition = position;
    }
    return 1;
  }

  bool get isViewingCurrentMonth =>
      visibleMonth.year == today.year && visibleMonth.month == today.month;

  StreakState copyWith({
    StreakData? data,
    DateTime? now,
    DateTime? visibleMonth,
  }) {
    return StreakState(
      data: data ?? this.data,
      now: now ?? this.now,
      visibleMonth: visibleMonth ?? this.visibleMonth,
    );
  }
}

class StreakViewModel extends Notifier<StreakState> {
  @override
  StreakState build() {
    final now = ref.watch(streakClockProvider)();
    final data = ref.watch(streakRepositoryProvider).getStreak(today: now);
    return StreakState(
      data: data,
      now: now,
      visibleMonth: DateTime(now.year, now.month),
    );
  }

  void showPreviousMonth() => _shiftMonth(-1);

  void showNextMonth() => _shiftMonth(1);

  void showCurrentMonth() {
    state = state.copyWith(
      visibleMonth: DateTime(state.today.year, state.today.month),
    );
  }

  void refreshClock() {
    final now = ref.read(streakClockProvider)();
    final sameDay = StreakData.dateOnly(now) == state.today;
    if (sameDay) {
      state = state.copyWith(now: now);
      return;
    }
    state = StreakState(
      data: ref.read(streakRepositoryProvider).getStreak(today: now),
      now: now,
      visibleMonth: DateTime(now.year, now.month),
    );
  }

  void _shiftMonth(int delta) {
    final month = state.visibleMonth;
    state = state.copyWith(
      visibleMonth: DateTime(month.year, month.month + delta),
    );
  }
}

final streakViewModelProvider = NotifierProvider<StreakViewModel, StreakState>(
  StreakViewModel.new,
);
