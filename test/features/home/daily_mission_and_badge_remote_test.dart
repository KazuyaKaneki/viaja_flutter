import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/data/repositories/daily_mission_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';
import 'package:viaja_app/features/home/presentation/view_models/daily_mission_view_model.dart';
import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

Map<String, dynamic> _mission(
  String id, {
  required String type,
  int xp = 10,
  bool completed = false,
  bool claimed = false,
  int current = 0,
  int target = 1,
}) => {
  'id': id,
  'title': 'Misi $id',
  'subtitle': 'Sub $id',
  'xp_reward': xp,
  'is_completed': completed,
  'is_claimed': claimed,
  'current_progress': current,
  'target_progress': target,
  'action_text': claimed ? 'Selesai' : 'Buka',
  'type': type,
};

Map<String, dynamic> _badge({bool unlocked = false}) => {
  'id': '3',
  'name': 'Penjaga Warisan UNESCO',
  'subtitle': 'Budaya & Candi',
  'location': 'Destinasi Budaya & Candi',
  'description': '',
  'category': 'unesco',
  'xp_reward': 200,
  'difficulty': 'hard',
  'is_unlocked': unlocked,
  'unlocked_at': unlocked ? '2026-10-22T03:00:00.000000Z' : null,
  'progress_current': unlocked ? 3 : 1,
  'progress_target': 3,
  'requirement': 'Check-in di 3 destinasi Budaya & Candi yang berbeda',
  'verification_method': 'Check-in GPS',
};

http.Response _json(Object data, [int status = 200]) =>
    http.Response(jsonEncode(data), status);

ProviderContainer _container(MockClient client) {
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

Future<void> _signIn(ProviderContainer container) async {
  await container.read(sessionProvider.future);
  await container
      .read(sessionProvider.notifier)
      .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('daily missions', () {
    test('parse: a finished mission waits for its claim', () {
      final ready = DailyMissionRemoteRepository.parse(
        _mission('daily-login', type: 'login', completed: true, current: 1),
      );
      expect(ready.isClaimable, isTrue);
      expect(ready.isCompleted, isFalse);

      final claimed = DailyMissionRemoteRepository.parse(
        _mission(
          'daily-share',
          type: 'share',
          xp: 25,
          completed: true,
          claimed: true,
          current: 1,
        ),
      );
      expect(claimed.isCompleted, isTrue);
      expect(claimed.isClaimable, isFalse);
      expect(claimed.type, DailyMissionType.share);
      expect(claimed.xpReward, 25);

      final pending = DailyMissionRemoteRepository.parse(
        _mission('daily-stamp', type: 'stamp', current: 2, target: 3),
      );
      expect(pending.isClaimable, isFalse);
      expect(pending.currentProgress, 2);
      expect(pending.targetProgress, 3);
    });

    test(
      'signed in, missions come from the server and claim gives XP',
      () async {
        var claimed = false;
        final container = _container(
          MockClient((request) async {
            final path = request.url.path;
            if (path == '/api/gamification/daily-missions/daily-login/claim') {
              claimed = true;
              return _json({
                'data': {
                  'mission_id': 'daily-login',
                  'xp_awarded': 10,
                  'bonus_xp': 100,
                  'total_xp': 210,
                },
                'message': 'ok',
              });
            }
            if (path == '/api/gamification/daily-missions') {
              return _json({
                'data': [
                  _mission(
                    'daily-login',
                    type: 'login',
                    completed: true,
                    claimed: claimed,
                    current: 1,
                  ),
                ],
                'message': 'ok',
              });
            }
            return _json({'data': [], 'message': 'ok'});
          }),
        );
        await _signIn(container);
        container.read(dailyMissionProvider);
        await container.read(dailyMissionProvider.notifier).refresh();

        final before = container.read(dailyMissionProvider).missions.single;
        expect(before.id, 'daily-login');
        expect(before.isClaimable, isTrue);

        final result = await container
            .read(dailyMissionProvider.notifier)
            .claim('daily-login');

        expect(result.isSuccess, isTrue);
        expect(result.xpAwarded, 10);
        expect(result.bonusXp, 100);
        expect(result.message, 'Misi selesai! +10 XP · Bonus +100 XP');
        final after = container.read(dailyMissionProvider).missions.single;
        expect(after.isCompleted, isTrue);
        expect(after.isClaimable, isFalse);
        expect(container.read(dailyMissionProvider).isAllCompleted, isTrue);
      },
    );

    test('a refused claim shows the server message', () async {
      final container = _container(
        MockClient((request) async {
          if (request.url.path.endsWith('/claim')) {
            return _json({
              'status': 422,
              'error': 'Misi harian ini belum selesai.',
            }, 422);
          }
          return _json({'data': [], 'message': 'ok'});
        }),
      );
      await _signIn(container);
      container.read(dailyMissionProvider);
      await _settle();

      final result = await container
          .read(dailyMissionProvider.notifier)
          .claim('daily-stamp');

      expect(result.isSuccess, isFalse);
      expect(result.message, 'Misi harian ini belum selesai.');
    });
  });

  group('badges', () {
    test('parse maps a server badge', () {
      final locked = BadgeRemoteRepository.parse(_badge());
      expect(locked.id, 'server-badge-3');
      expect(locked.category, BadgeCategory.unesco);
      expect(locked.iconKey, 'museum');
      expect(locked.difficulty, BadgeDifficulty.hard);
      expect(locked.isUnlocked, isFalse);
      expect(locked.progressCurrent, 1);
      expect(locked.progressTarget, 3);
      expect(locked.completionDate, '-');
      expect(
        locked.description,
        'Check-in di 3 destinasi Budaya & Candi yang berbeda',
      );
      expect(locked.requirements.single.isCompleted, isFalse);

      final open = BadgeRemoteRepository.parse(_badge(unlocked: true));
      expect(open.isUnlocked, isTrue);
      expect(open.completionDate, '22 Okt 2026');
      expect(open.requirements.single.isCompleted, isTrue);
    });

    test('the profile shows server badges after refresh', () async {
      final container = _container(
        MockClient(
          (request) async => request.url.path == '/api/me/badges'
              ? _json({
                  'data': [_badge(unlocked: true)],
                  'message': 'ok',
                })
              : _json({'data': [], 'message': 'ok'}),
        ),
      );
      final sampleIds = container
          .read(profileViewModelProvider)
          .badges
          .map((b) => b.id)
          .toSet();
      expect(sampleIds, isNot(contains('server-badge-3')));

      final ok = await container.read(serverBadgesProvider.notifier).refresh();

      expect(ok, isTrue);
      final badges = container.read(profileViewModelProvider).badges;
      final server = badges.firstWhere((b) => b.id == 'server-badge-3');
      expect(server.isUnlocked, isTrue);
    });

    test('logout clears the server badges', () async {
      final container = _container(
        MockClient(
          (request) async => _json({
            'data': [_badge()],
            'message': 'ok',
          }),
        ),
      );
      await _signIn(container);
      await container.read(serverBadgesProvider.notifier).refresh();
      expect(container.read(serverBadgesProvider), isNotNull);

      await container.read(sessionProvider.notifier).signOut();

      expect(container.read(serverBadgesProvider), isNull);
    });
  });
}
