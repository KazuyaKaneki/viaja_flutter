import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/utils/journey_formatters.dart';

class JourneyState {
  final double totalDistanceKm;
  final int destinationsVisited;
  final int provincesExplored;
  final int checkIns;
  final int completedMissions;
  final double monthlyDistanceKm;
  final List<JourneyDayDistance> weekDays;
  final List<JourneyVisit> visits;
  final List<JourneyMilestone> milestones;
  final List<JourneyComparison> comparisons;

  const JourneyState({
    required this.totalDistanceKm,
    required this.destinationsVisited,
    required this.provincesExplored,
    required this.checkIns,
    required this.completedMissions,
    required this.monthlyDistanceKm,
    required this.weekDays,
    required this.visits,
    required this.milestones,
    required this.comparisons,
  });

  double get weeklyDistanceKm => weekDays.fold(0.0, (sum, day) => sum + day.km);

  double get maxDayKm =>
      weekDays.fold(0.0, (max, day) => day.km > max ? day.km : max);

  double barRatio(JourneyDayDistance day) {
    final max = maxDayKm;
    if (max <= 0) return 0;
    return (day.km / max).clamp(0.0, 1.0);
  }

  String get visitCountLabel => '${visits.length} tempat';

  double get averageDailyKm =>
      weekDays.isEmpty ? 0 : weeklyDistanceKm / weekDays.length;

  int get activeDaysThisWeek => weekDays.where((day) => day.km > 0).length;

  String get totalKmValue => totalDistanceKm < 100
      ? JourneyFormatters.decimal(totalDistanceKm)
      : JourneyFormatters.wholeKm(totalDistanceKm);

  String get totalKmLabel => '$totalKmValue km';

  String get weeklyGainLabel =>
      '+${JourneyFormatters.decimal(weeklyDistanceKm)} km minggu ini';

  String get weeklyTotalLabel =>
      '${JourneyFormatters.decimal(weeklyDistanceKm)} km';

  String get monthlyTotalLabel =>
      '${JourneyFormatters.decimal(monthlyDistanceKm)} km';

  String get averageDailyLabel =>
      '${JourneyFormatters.decimal(averageDailyKm)} km';

  JourneyComparison? get comparison {
    JourneyComparison? best;
    for (final item in comparisons) {
      if (item.km <= 0 || totalDistanceKm < item.km) continue;
      if (best == null || item.km > best.km) best = item;
    }
    return best;
  }

  double get comparisonMultiplier {
    final item = comparison;
    if (item == null) return 0;
    return totalDistanceKm / item.km;
  }

  String get comparisonLabel {
    final item = comparison;
    if (item == null) return 'Perjalanan pertamamu baru dimulai!';
    return '≈ ${JourneyFormatters.decimal(comparisonMultiplier)}× ${item.route}';
  }

  JourneyMilestone? get nextMilestone {
    for (final milestone in milestones) {
      if (milestone.km > totalDistanceKm) return milestone;
    }
    return null;
  }

  int get targetKm =>
      nextMilestone?.km ?? (milestones.isNotEmpty ? milestones.last.km : 0);

  double get kmToTarget {
    final next = nextMilestone;
    if (next == null) return 0;
    return next.km - totalDistanceKm;
  }

  String get milestoneProgressLabel {
    if (milestones.isEmpty) {
      return '${JourneyFormatters.wholeKm(totalDistanceKm)} km';
    }
    return '${JourneyFormatters.wholeKm(totalDistanceKm)} / ${JourneyFormatters.wholeKm(targetKm.toDouble())} km';
  }

  String get milestoneBannerLabel {
    if (milestones.isEmpty) return 'Belum ada target jarak aktif';
    final next = nextMilestone;
    if (next == null) return 'Semua target jarak sudah tercapai!';
    return '${JourneyFormatters.wholeKm(kmToTarget.ceilToDouble())} km lagi untuk ${next.reward}';
  }

  JourneyMilestoneStatus milestoneStatus(JourneyMilestone milestone) {
    if (totalDistanceKm >= milestone.km) return JourneyMilestoneStatus.reached;
    if (milestone.km == nextMilestone?.km) {
      return JourneyMilestoneStatus.current;
    }
    return JourneyMilestoneStatus.locked;
  }

  double get milestoneTrackProgress {
    final count = milestones.length;
    if (count == 0) return 0;
    var previousKm = 0.0;
    var previousPosition = 0.0;
    for (var i = 0; i < count; i++) {
      final position = (2 * i + 1) / (2 * count);
      final km = milestones[i].km.toDouble();
      if (totalDistanceKm <= km) {
        final span = km - previousKm;
        final ratio = span <= 0 ? 1.0 : (totalDistanceKm - previousKm) / span;
        return previousPosition + (position - previousPosition) * ratio;
      }
      previousKm = km;
      previousPosition = position;
    }
    return 1;
  }

  String get shareText =>
      'Aku sudah menempuh $totalKmLabel dan menjelajahi $destinationsVisited destinasi bersama Viaja! 🧭';
}
