import 'package:viaja_app/features/league/data/repositories/league_remote_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/sample_data.dart';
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
    final server = ref.watch(serverLeagueProvider);

    final currentUser = repository.buildCurrentUser(
      name: profile.name,
      level: progress.level,
      weeklyXp: progress.weeklyXp,
      avatarPath: profile.avatarPath,
    );

    if (server != null && server.tiers.isNotEmpty) {
      final standings = serverStandings(server, currentUser);
      final myRank = standings.firstWhere((s) => s.isCurrentUser).rank;
      return LeagueState(
        tiers: server.tiers,
        standings: standings,
        promotionCutoff: server.promotionCutoff,
        demotionCount: server.demotionCount,
        // No result last week yet: show no rank change.
        previousRank: server.previousRank ?? myRank,
        promotionTargetXp: repository.promotionTargetXp,
        leaderboardLimit: repository.leaderboardLimit,
        timeLeft: LeagueWeekCalculator.timeUntilReset(now),
      );
    }

    // No server league (offline or not loaded yet). Sample rivals only in
    // debug; release shows just the user until the server answers.
    final standings = rankParticipants([
      if (SampleData.enabled) ...repository.getRivals(),
      currentUser,
    ]);
    return LeagueState(
      tiers: repository.getTiers(),
      standings: standings,
      promotionCutoff: repository.promotionCutoff,
      demotionCount: repository.demotionCount,
      previousRank: SampleData.enabled
          ? repository.previousRank
          : standings.firstWhere((s) => s.isCurrentUser).rank,
      promotionTargetXp: repository.promotionTargetXp,
      leaderboardLimit: repository.leaderboardLimit,
      timeLeft: LeagueWeekCalculator.timeUntilReset(now),
    );
  }

  /// Server ranks as-is. The user's own row keeps the local name and
  /// avatar; it is appended when the server did not list the user (for
  /// example an admin account, which does not play in leagues).
  static List<LeagueStanding> serverStandings(
    ServerLeague server,
    LeagueParticipant currentUser,
  ) {
    final standings = <LeagueStanding>[
      for (final row in server.standings)
        LeagueStanding(
          rank: row.rank,
          participant: row.isCurrentUser
              ? LeagueParticipant(
                  id: currentUser.id,
                  name: currentUser.name.isEmpty ? row.name : currentUser.name,
                  level: row.level,
                  weeklyXp: row.weeklyXp,
                  avatarPath: currentUser.avatarPath,
                  title: currentUser.title,
                  isCurrentUser: true,
                )
              : LeagueParticipant(
                  id: 'user-${row.userId}',
                  name: row.name,
                  level: row.level,
                  weeklyXp: row.weeklyXp,
                ),
        ),
    ];
    if (!standings.any((s) => s.isCurrentUser)) {
      standings.add(
        LeagueStanding(
          rank: server.participantsCount + 1,
          participant: LeagueParticipant(
            id: currentUser.id,
            name: currentUser.name,
            level: currentUser.level,
            weeklyXp: server.myWeeklyXp,
            avatarPath: currentUser.avatarPath,
            title: currentUser.title,
            isCurrentUser: true,
          ),
        ),
      );
    }
    return List.unmodifiable(standings);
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
