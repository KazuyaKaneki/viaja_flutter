import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/league/data/repositories/league_repository.dart';
import 'package:viaja_app/features/league/domain/models/league_participant.dart';
import 'package:viaja_app/features/league/domain/models/league_standing.dart';
import 'package:viaja_app/features/league/domain/models/league_state.dart';
import 'package:viaja_app/features/league/domain/utils/league_week_calculator.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

class LeagueViewModel extends Notifier<LeagueState> {
  @override
  LeagueState build() {
    final repository = ref.watch(leagueRepositoryProvider);
    final progress = ref.watch(userProgressProvider);
    final profile = ref.watch(
      profileViewModelProvider.select((state) => state.userProfile),
    );
    final now = ref.watch(leagueClockProvider)();

    final currentUser = repository.buildCurrentUser(
      name: profile.name,
      level: progress.level,
      weeklyXp: progress.weeklyXp,
      avatarPath: profile.avatarPath,
    );

    return LeagueState(
      tiers: repository.getTiers(),
      standings: rankParticipants([...repository.getRivals(), currentUser]),
      promotionCutoff: repository.promotionCutoff,
      demotionCount: repository.demotionCount,
      previousRank: repository.previousRank,
      promotionTargetXp: repository.promotionTargetXp,
      leaderboardLimit: repository.leaderboardLimit,
      timeLeft: LeagueWeekCalculator.timeUntilReset(now),
    );
  }

  static List<LeagueStanding> rankParticipants(
    List<LeagueParticipant> participants,
  ) {
    final indexed = participants.asMap().entries.toList();
    indexed.sort((a, b) {
      final byXp = b.value.weeklyXp.compareTo(a.value.weeklyXp);
      if (byXp != 0) return byXp;
      if (a.value.isCurrentUser != b.value.isCurrentUser) {
        return a.value.isCurrentUser ? 1 : -1;
      }
      return a.key.compareTo(b.key);
    });
    return [
      for (var i = 0; i < indexed.length; i++)
        LeagueStanding(rank: i + 1, participant: indexed[i].value),
    ];
  }

  void refreshTimeLeft() {
    final now = ref.read(leagueClockProvider)();
    state = state.copyWith(timeLeft: LeagueWeekCalculator.timeUntilReset(now));
  }
}

final leagueViewModelProvider = NotifierProvider<LeagueViewModel, LeagueState>(
  LeagueViewModel.new,
);
