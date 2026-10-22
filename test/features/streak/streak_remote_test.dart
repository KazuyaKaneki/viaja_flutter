import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_remote_repository.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

Map<String, dynamic> _streakJson() => {
  'current_streak': 8,
  'record_streak': 12,
  'active_since': '2026-10-14',
  'last_active_date': '2026-10-22',
  'is_active_today': true,
  'active_days': ['2026-10-14', '2026-10-20', '2026-10-22'],
  'shields_owned': 1,
  'shields_used': 1,
  'shield_capacity': 3,
  'shield_earn_every_days': 7,
  'xp_today': 350,
};

ProviderContainer _container(MockClient client) {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: client, baseUrl: 'http://fake.local'),
      ),
      streakClockProvider.overrideWithValue(() => DateTime(2026, 10, 22, 10)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('parse maps the server streak', () {
    final data = StreakRemoteRepository.parse(
      _streakJson(),
      today: DateTime(2026, 10, 22, 10),
    );
    expect(data.currentStreak, 8);
    expect(data.recordStreak, 12);
    expect(data.activeSince, DateTime(2026, 10, 14));
    expect(data.isActive(DateTime(2026, 10, 20, 18)), isTrue);
    expect(data.isActive(DateTime(2026, 10, 21)), isFalse);
    expect(data.shieldsOwned, 1);
    expect(data.dailyXpReward, 350);
    expect(data.milestones, MockStreakRepository.milestones);
  });

  test('parse handles an empty streak', () {
    final data = StreakRemoteRepository.parse({
      'current_streak': 0,
      'active_since': null,
      'last_active_date': null,
      'active_days': <String>[],
    }, today: DateTime(2026, 10, 22, 10));
    expect(data.currentStreak, 0);
    expect(data.activeSince, DateTime(2026, 10, 22));
    expect(data.activeDays, isEmpty);
  });

  test(
    'the streak screen uses server data after refresh, sample before',
    () async {
      final container = _container(
        MockClient(
          (request) async => http.Response(
            jsonEncode({'data': _streakJson(), 'message': 'ok'}),
            200,
          ),
        ),
      );

      expect(
        container.read(streakViewModelProvider).currentStreak,
        MockStreakRepository()
            .getStreak(today: DateTime(2026, 10, 22))
            .currentStreak,
      );

      final ok = await container.read(serverStreakProvider.notifier).refresh();

      expect(ok, isTrue);
      expect(container.read(streakViewModelProvider).currentStreak, 8);
      expect(container.read(streakViewModelProvider).dailyXpReward, 350);
    },
  );

  test('a failed refresh keeps the previous data', () async {
    final container = _container(
      MockClient((request) async => http.Response('down', 503)),
    );
    final ok = await container.read(serverStreakProvider.notifier).refresh();
    expect(ok, isFalse);
    expect(container.read(serverStreakProvider), isNull);
  });

  test('logout clears the server streak', () async {
    final container = _container(
      MockClient(
        (request) async => http.Response(
          jsonEncode({'data': _streakJson(), 'message': 'ok'}),
          200,
        ),
      ),
    );
    await container.read(sessionProvider.future);
    await container
        .read(sessionProvider.notifier)
        .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
    await container.read(serverStreakProvider.notifier).refresh();
    expect(container.read(serverStreakProvider), isNotNull);

    await container.read(sessionProvider.notifier).signOut();

    expect(container.read(serverStreakProvider), isNull);
  });
}
