import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/league/domain/models/league_participant.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';

class LeagueRepository {
  const LeagueRepository();

  static const String currentUserId = 'current-user';

  int get promotionCutoff => 7;

  int get demotionCount => 5;

  int get previousRank => 0;

  int get leaderboardLimit => 10;

  int get promotionTargetXp => weeklyTierTargetXp;

  String get currentUserTitle => 'Wanderer';

  List<LeagueTier> getTiers() {
    return const [
      LeagueTier(
        kind: LeagueTierKind.bronze,
        name: 'Perunggu',
        status: LeagueTierStatus.passed,
      ),
      LeagueTier(
        kind: LeagueTierKind.silver,
        name: 'Perak',
        status: LeagueTierStatus.current,
      ),
      LeagueTier(
        kind: LeagueTierKind.gold,
        name: 'Emas',
        status: LeagueTierStatus.locked,
      ),
      LeagueTier(
        kind: LeagueTierKind.emerald,
        name: 'Zamrud',
        status: LeagueTierStatus.locked,
      ),
      LeagueTier(
        kind: LeagueTierKind.diamond,
        name: 'Berlian',
        status: LeagueTierStatus.locked,
      ),
    ];
  }

  List<LeagueParticipant> getRivals() => const [];

  LeagueParticipant buildCurrentUser({
    required String name,
    required int level,
    required int weeklyXp,
    required String avatarPath,
  }) {
    return LeagueParticipant(
      id: currentUserId,
      name: name,
      level: level,
      weeklyXp: weeklyXp,
      avatarPath: avatarPath,
      title: currentUserTitle,
      isCurrentUser: true,
    );
  }
}

final leagueRepositoryProvider = Provider<LeagueRepository>(
  (ref) => const LeagueRepository(),
);
