import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/league/domain/models/league_participant.dart';
import 'package:viaja_app/features/league/domain/models/league_standing.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';
import 'package:viaja_app/features/league/domain/utils/league_week_calculator.dart';

class LeagueState {
  final List<LeagueTier> tiers;
  final List<LeagueStanding> standings;
  final int promotionCutoff;
  final int demotionCount;
  final int previousRank;
  final int promotionTargetXp;
  final int leaderboardLimit;
  final Duration timeLeft;

  const LeagueState({
    required this.tiers,
    required this.standings,
    required this.promotionCutoff,
    required this.demotionCount,
    required this.previousRank,
    required this.promotionTargetXp,
    required this.leaderboardLimit,
    required this.timeLeft,
  });

  int get totalParticipants => standings.length;

  LeagueTier get currentTier => tiers.firstWhere(
    (tier) => tier.isCurrent,
    orElse: () => tiers.isNotEmpty
        ? tiers.first
        : const LeagueTier(
            kind: LeagueTierKind.bronze,
            name: 'Perunggu',
            status: LeagueTierStatus.current,
          ),
  );

  LeagueTier? get nextTier {
    final index = tiers.indexOf(currentTier);
    if (index < 0 || index + 1 >= tiers.length) return null;
    return tiers[index + 1];
  }

  LeagueTier? get previousTier {
    final index = tiers.indexOf(currentTier);
    if (index <= 0) return null;
    return tiers[index - 1];
  }

  LeagueStanding get currentUserStanding => standings.firstWhere(
    (standing) => standing.isCurrentUser,
    orElse: () => standings.isNotEmpty
        ? standings.first
        : const LeagueStanding(
            rank: 0,
            participant: LeagueParticipant(
              id: '',
              name: '',
              level: 1,
              weeklyXp: 0,
              title: '',
              isCurrentUser: true,
            ),
          ),
  );

  int get currentRank => currentUserStanding.rank;

  int get rankDelta => previousRank - currentRank;

  /// The server promotes nobody without XP this week, whatever their rank.
  bool get isInPromotionZone =>
      currentRank <= promotionCutoff && userWeeklyXp > 0;

  int get demotionStartRank => totalParticipants - demotionCount + 1;

  /// Same rule as the server's weekly close: the top league has no
  /// promotion; the lowest league, and a group no bigger than the
  /// promotion zone, have no demotion.
  bool get hasPromotionZone => nextTier != null;

  bool get hasDemotionZone =>
      previousTier != null && totalParticipants > promotionCutoff;

  int get userWeeklyXp => currentUserStanding.participant.weeklyXp;

  int get xpToNextLeague =>
      (promotionTargetXp - userWeeklyXp).clamp(0, promotionTargetXp);

  bool get isPromotionTargetReached => userWeeklyXp >= promotionTargetXp;

  LeagueStanding? standingAt(int rank) {
    for (final standing in standings) {
      if (standing.rank == rank) return standing;
    }
    return null;
  }

  int get promotionThresholdXp =>
      standingAt(promotionCutoff)?.participant.weeklyXp ?? 0;

  int get xpGapToPromotion {
    if (isInPromotionZone) return 0;
    final gap = promotionThresholdXp - userWeeklyXp + 1;
    return gap < 1 ? 1 : gap;
  }

  int? get promotionLeadXp {
    if (!isInPromotionZone) return null;
    final chaser = standingAt(promotionCutoff + 1);
    if (chaser == null) return null;
    return userWeeklyXp - chaser.participant.weeklyXp;
  }

  double get promotionZoneProgressRatio {
    if (isInPromotionZone) return 1;
    final target = promotionThresholdXp + 1;
    if (target <= 0) return 0;
    return (userWeeklyXp / target).clamp(0.0, 1.0);
  }

  String get promotionGapLabel {
    if (userWeeklyXp <= 0 && currentRank <= promotionCutoff) {
      return 'Kumpulkan XP minggu ini untuk naik liga';
    }
    if (!isInPromotionZone) {
      return '${AppNumberFormatter.formatThousands(xpGapToPromotion)} XP lagi ke peringkat $promotionCutoff';
    }
    final next = nextTier;
    final zone = next == null
        ? 'Zona naik liga'
        : 'Zona naik ke ${next.displayName}';
    final lead = promotionLeadXp;
    if (lead == null) return zone;
    return '$zone · unggul ${AppNumberFormatter.formatThousands(lead)} XP dari peringkat ${promotionCutoff + 1}';
  }

  String get promotionStatusLine =>
      '$promotionGapLabel · reset $formattedResetShort';

  List<LeagueStanding> get podium =>
      standings.where((standing) => standing.rank <= 3).toList();

  List<LeagueStanding> get leaderboardRows {
    final rows = standings
        .where(
          (standing) => standing.rank > 3 && standing.rank <= leaderboardLimit,
        )
        .toList();
    final user = currentUserStanding;
    if (user.rank > leaderboardLimit) rows.add(user);
    return rows;
  }

  String get formattedTimeLeft => LeagueWeekCalculator.formatTimeLeft(timeLeft);

  String get formattedResetShort =>
      LeagueWeekCalculator.formatResetShort(timeLeft);

  String get rankSummary => 'Peringkat #$currentRank dari $totalParticipants';

  LeagueState copyWith({
    List<LeagueTier>? tiers,
    List<LeagueStanding>? standings,
    int? promotionCutoff,
    int? demotionCount,
    int? previousRank,
    int? promotionTargetXp,
    int? leaderboardLimit,
    Duration? timeLeft,
  }) {
    return LeagueState(
      tiers: tiers ?? this.tiers,
      standings: standings ?? this.standings,
      promotionCutoff: promotionCutoff ?? this.promotionCutoff,
      demotionCount: demotionCount ?? this.demotionCount,
      previousRank: previousRank ?? this.previousRank,
      promotionTargetXp: promotionTargetXp ?? this.promotionTargetXp,
      leaderboardLimit: leaderboardLimit ?? this.leaderboardLimit,
      timeLeft: timeLeft ?? this.timeLeft,
    );
  }
}
