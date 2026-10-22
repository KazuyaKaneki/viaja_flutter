import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';

class ServerLeagueRow {
  final int rank;
  final int userId;
  final String name;
  final int level;
  final int weeklyXp;
  final bool isCurrentUser;

  const ServerLeagueRow({
    required this.rank,
    required this.userId,
    required this.name,
    required this.level,
    required this.weeklyXp,
    required this.isCurrentUser,
  });
}

/// GET /api/gamification/league: standings of the user's tier this week.
class ServerLeague {
  final LeagueTierKind tier;
  final List<LeagueTier> tiers;
  final List<ServerLeagueRow> standings;
  final int promotionCutoff;
  final int demotionCount;
  final int participantsCount;
  final int? myRank;
  final int myWeeklyXp;
  final int? previousRank;

  const ServerLeague({
    required this.tier,
    required this.tiers,
    required this.standings,
    required this.promotionCutoff,
    required this.demotionCount,
    required this.participantsCount,
    required this.myRank,
    required this.myWeeklyXp,
    required this.previousRank,
  });

  static int? _readInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static LeagueTierKind _kindOf(dynamic key) {
    return LeagueTierKind.values.firstWhere(
      (kind) => kind.name == key,
      orElse: () => LeagueTierKind.bronze,
    );
  }

  factory ServerLeague.fromJson(Map<String, dynamic> json) {
    final current = _kindOf(json['tier']);
    LeagueTierStatus statusOf(LeagueTierKind kind) {
      if (kind.index < current.index) return LeagueTierStatus.passed;
      if (kind == current) return LeagueTierStatus.current;
      return LeagueTierStatus.locked;
    }

    final tiers = <LeagueTier>[
      for (final item in (json['tiers'] as List? ?? const []))
        if (item is Map<String, dynamic>)
          LeagueTier(
            kind: _kindOf(item['key']),
            name: item['name']?.toString() ?? '',
            status: statusOf(_kindOf(item['key'])),
          ),
    ];
    final standings = <ServerLeagueRow>[
      for (final item in (json['standings'] as List? ?? const []))
        if (item is Map<String, dynamic>)
          ServerLeagueRow(
            rank: _readInt(item['rank']) ?? 0,
            userId: _readInt(item['user_id']) ?? 0,
            name: item['name']?.toString() ?? '',
            level: _readInt(item['level']) ?? 1,
            weeklyXp: _readInt(item['weekly_xp']) ?? 0,
            isCurrentUser: item['is_current_user'] == true,
          ),
    ];
    return ServerLeague(
      tier: current,
      tiers: List.unmodifiable(tiers),
      standings: List.unmodifiable(standings),
      promotionCutoff: _readInt(json['promotion_cutoff']) ?? 7,
      demotionCount: _readInt(json['demotion_count']) ?? 5,
      participantsCount:
          _readInt(json['participants_count']) ?? standings.length,
      myRank: _readInt(json['my_rank']),
      myWeeklyXp: _readInt(json['my_weekly_xp']) ?? 0,
      previousRank: _readInt(json['previous_rank']),
    );
  }
}

class LeagueRemoteRepository {
  final ApiClient _client;

  LeagueRemoteRepository(this._client);

  Future<ServerLeague> fetch() async {
    final response = await _client.get(ApiConstants.gamificationLeague);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons liga tidak dikenali');
    }
    return ServerLeague.fromJson(data);
  }
}

final leagueRemoteRepositoryProvider = Provider<LeagueRemoteRepository>((ref) {
  return LeagueRemoteRepository(ref.watch(apiClientProvider));
});

/// League from the server for the signed-in user; null until the first
/// successful sync (the app then shows the offline sample).
class ServerLeagueNotifier extends Notifier<ServerLeague?> {
  @override
  ServerLeague? build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) state = null;
    });
    return null;
  }

  Future<bool> refresh() async {
    try {
      final data = await ref.read(leagueRemoteRepositoryProvider).fetch();
      if (!ref.mounted) return false;
      state = data;
      return true;
    } catch (_) {
      return false;
    }
  }
}

final serverLeagueProvider =
    NotifierProvider<ServerLeagueNotifier, ServerLeague?>(
      ServerLeagueNotifier.new,
    );
