import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/utils/level_formula.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/profile/data/repositories/account_remote_repository.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

class _FakeAccountRepository extends AccountRemoteRepository {
  final bool fail;

  _FakeAccountRepository({this.fail = false})
    : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<RemoteProfile> fetchProfile() async {
    if (fail) throw const ApiException(statusCode: 500, message: 'down');
    return RemoteProfile.fromJson({
      'data': {
        'id': '3',
        'name': 'Viaja Explorer',
        'username': 'viajaexplorer',
        'email': 'user@viaja.com',
        'level': 3,
        'level_title': 'Level 3 Wanderer',
        'rank_badge': 'Penjelajah Pemula',
        'xp': 3550,
        'destinations_count': 2,
        'followers_count': 5,
        'following_count': 4,
        'is_contributor': false,
      },
    });
  }

  @override
  Future<UserProgress> fetchProgress() async {
    if (fail) throw const ApiException(statusCode: 500, message: 'down');
    return UserProgress.fromApi({
      'total_xp': 3550,
      'level': 3,
      'xp_in_level': 1300,
      'xp_for_level': 1500,
      'weekly_xp': 350,
    });
  }
}

void main() {
  group('LevelFormula matches the server LevelService', () {
    test('cumulative thresholds', () {
      expect(LevelFormula.totalXpToReach(1), 0);
      expect(LevelFormula.totalXpToReach(2), 1000);
      expect(LevelFormula.totalXpToReach(3), 2250);
      expect(LevelFormula.totalXpToReach(4), 3750);
      expect(LevelFormula.totalXpToReach(5), 5500);
      expect(LevelFormula.totalXpToReach(10), 18000);
    });

    test('level for total XP', () {
      expect(LevelFormula.levelForXp(0), 1);
      expect(LevelFormula.levelForXp(999), 1);
      expect(LevelFormula.levelForXp(1000), 2);
      expect(LevelFormula.levelForXp(3549), 3);
      expect(LevelFormula.levelForXp(3750), 4);
    });

    test('offline defaults are consistent with the formula', () {
      const progress = UserProgress();
      expect(LevelFormula.levelForXp(progress.totalXp), progress.level);
      expect(LevelFormula.xpForLevel(progress.level), progress.nextLevelXp);
      expect(
        progress.totalXp - LevelFormula.totalXpToReach(progress.level),
        progress.currentXp,
      );
    });
  });

  group('UserProgress.fromApi', () {
    test('reads level progress fields', () {
      final progress = UserProgress.fromApi({
        'total_xp': 3550,
        'level': 3,
        'xp_in_level': 1300,
        'xp_for_level': 1500,
        'weekly_xp': 350,
      });
      expect(progress.level, 3);
      expect(progress.currentXp, 1300);
      expect(progress.nextLevelXp, 1500);
      expect(progress.totalXp, 3550);
      expect(progress.weeklyXp, 350);
      expect(progress.isFromServer, isTrue);
      expect(progress.formattedXpSummary, '1.300/1.500 XP');
    });

    test('derives level fields from total XP when they are missing', () {
      final progress = UserProgress.fromApi({'current_xp': 3550});
      expect(progress.level, 3);
      expect(progress.currentXp, 1300);
      expect(progress.nextLevelXp, 1500);
    });
  });

  group('AccountSyncNotifier', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Future<ProviderContainer> signedInContainer(
      AccountRemoteRepository repository,
    ) async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          accountRemoteRepositoryProvider.overrideWithValue(repository),
        ],
      );
      await container.read(sessionProvider.future);
      container.read(profileViewModelProvider);
      container.read(accountSyncProvider);
      await container
          .read(sessionProvider.notifier)
          .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      return container;
    }

    test('fills profile and progress from the server after sign in', () async {
      final container = await signedInContainer(_FakeAccountRepository());
      addTearDown(container.dispose);

      expect(container.read(accountSyncProvider), AccountSyncStatus.synced);
      final progress = container.read(userProgressProvider);
      expect(progress.level, 3);
      expect(progress.currentXp, 1300);
      expect(progress.weeklyXp, 350);
      final profile = container.read(profileViewModelProvider).userProfile;
      expect(profile.name, 'Viaja Explorer');
      expect(profile.levelTitle, 'Level 3 Wanderer');
      expect(profile.followersCount, 5);
      expect(profile.destinationsCount, 2);
    });

    test('keeps offline data when the server is unreachable', () async {
      final container = await signedInContainer(
        _FakeAccountRepository(fail: true),
      );
      addTearDown(container.dispose);

      expect(container.read(accountSyncProvider), AccountSyncStatus.offline);
      expect(container.read(userProgressProvider).level, initialUserLevel);
    });
  });
}
