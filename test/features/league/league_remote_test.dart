import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/league/data/repositories/league_remote_repository.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';
import 'package:viaja_app/features/league/presentation/view_models/league_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

Map<String, dynamic> _leagueJson({
  bool includeMe = true,
  int? previousRank = 4,
}) => {
  'tier': 'silver',
  'tier_name': 'Perak',
  'tiers': [
    {'key': 'bronze', 'name': 'Perunggu'},
    {'key': 'silver', 'name': 'Perak'},
    {'key': 'gold', 'name': 'Emas'},
    {'key': 'emerald', 'name': 'Zamrud'},
    {'key': 'diamond', 'name': 'Berlian'},
  ],
  'promotion_cutoff': 7,
  'demotion_count': 5,
  'participants_count': includeMe ? 3 : 2,
  'my_rank': includeMe ? 2 : null,
  'my_weekly_xp': includeMe ? 300 : 0,
  'previous_rank': previousRank,
  'standings': [
    {
      'rank': 1,
      'user_id': 12,
      'name': 'Ana',
      'level': 4,
      'weekly_xp': 500,
      'is_current_user': false,
    },
    if (includeMe)
      {
        'rank': 2,
        'user_id': 3,
        'name': 'Viaja Explorer',
        'level': 3,
        'weekly_xp': 300,
        'is_current_user': true,
      },
    {
      'rank': includeMe ? 3 : 2,
      'user_id': 15,
      'name': 'Budi',
      'level': 2,
      'weekly_xp': 100,
      'is_current_user': false,
    },
  ],
};

ProviderContainer _container(Map<String, dynamic> body) {
  final client = MockClient(
    (request) async =>
        http.Response(jsonEncode({'data': body, 'message': 'ok'}), 200),
  );
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: client, baseUrl: 'http://fake.local'),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('ServerLeague marks passed, current and locked tiers', () {
    final league = ServerLeague.fromJson(_leagueJson());
    expect(league.tier, LeagueTierKind.silver);
    expect(league.tiers.map((t) => t.status), [
      LeagueTierStatus.passed,
      LeagueTierStatus.current,
      LeagueTierStatus.locked,
      LeagueTierStatus.locked,
      LeagueTierStatus.locked,
    ]);
    expect(league.standings, hasLength(3));
    expect(league.myRank, 2);
  });

  test('the league screen uses server standings after refresh', () async {
    final container = _container(_leagueJson());
    await container.read(serverLeagueProvider.notifier).refresh();

    final state = container.read(leagueViewModelProvider);

    expect(state.currentTier.kind, LeagueTierKind.silver);
    expect(state.totalParticipants, 3);
    expect(state.currentRank, 2);
    expect(state.userWeeklyXp, 300);
    expect(state.previousRank, 4);
    expect(state.rankDelta, 2);
    expect(state.standings.first.participant.name, 'Ana');
  });

  test('without last week result the rank change is zero', () async {
    final container = _container(_leagueJson(previousRank: null));
    await container.read(serverLeagueProvider.notifier).refresh();

    expect(container.read(leagueViewModelProvider).rankDelta, 0);
  });

  test('a user missing from the standings is appended', () async {
    final container = _container(_leagueJson(includeMe: false));
    await container.read(serverLeagueProvider.notifier).refresh();

    final state = container.read(leagueViewModelProvider);

    expect(state.currentRank, 3);
    expect(state.userWeeklyXp, 0);
  });

  test('logout clears the server league', () async {
    final container = _container(_leagueJson());
    await container.read(sessionProvider.future);
    await container
        .read(sessionProvider.notifier)
        .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
    await container.read(serverLeagueProvider.notifier).refresh();
    expect(container.read(serverLeagueProvider), isNotNull);

    await container.read(sessionProvider.notifier).signOut();

    expect(container.read(serverLeagueProvider), isNull);
  });
}
