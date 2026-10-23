import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/home/data/repositories/daily_mission_remote_repository.dart';
import 'package:viaja_app/features/home/data/repositories/mission_repository.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';
import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';

class DailyMissionState {
  final List<DailyMission> missions;
  final bool isLoading;

  const DailyMissionState({required this.missions, this.isLoading = false});

  int get completedCount => missions.where((m) => m.isCompleted).length;
  int get totalCount => missions.length;
  bool get isAllCompleted => totalCount > 0 && completedCount == totalCount;
  double get progressRatio =>
      totalCount > 0 ? completedCount / totalCount : 0.0;

  DailyMissionState copyWith({List<DailyMission>? missions, bool? isLoading}) {
    return DailyMissionState(
      missions: missions ?? this.missions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Outcome of claiming a daily mission.
class DailyMissionClaimResult {
  final bool isSuccess;
  final int xpAwarded;
  final int bonusXp;
  final String message;

  const DailyMissionClaimResult({
    required this.isSuccess,
    required this.message,
    this.xpAwarded = 0,
    this.bonusXp = 0,
  });
}

/// Daily missions. Signed in, the list, progress and XP come from the
/// server, and likes or posts reload the progress. Signed out, the sample
/// missions are shown and give no XP.
class DailyMissionViewModel extends Notifier<DailyMissionState> {
  late MissionRepository _repository;

  @override
  DailyMissionState build() {
    _repository = ref.watch(missionRepositoryProvider);
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasOnline = previous?.value?.hasAccessToken ?? false;
      final isOnline = next.value?.hasAccessToken ?? false;
      if (wasOnline != isOnline) Future.microtask(_loadMissions);
    });
    // Likes and new posts move the "suka" and "bagikan" missions.
    ref.listen<(int, int)>(
      feedsViewModelProvider.select(
        (s) => (s.likedPostIds.length, s.posts.length),
      ),
      (previous, next) {
        if (_isOnline) Future.microtask(_loadMissions);
      },
    );
    Future.microtask(_loadMissions);
    return const DailyMissionState(missions: []);
  }

  bool get _isOnline {
    final session = ref.read(sessionProvider).value;
    return session != null && session.isLoggedIn && session.hasAccessToken;
  }

  DailyMissionRemoteRepository get _remote =>
      ref.read(dailyMissionRemoteRepositoryProvider);

  Future<void> _loadMissions() async {
    if (_isOnline) {
      try {
        final list = await _remote.fetch();
        if (!ref.mounted) return;
        state = state.copyWith(missions: list);
        return;
      } catch (_) {
        // Offline or server error: fall back to the sample missions.
      }
    }
    final list = await _repository.getDailyMissions();
    if (!ref.mounted) return;
    state = state.copyWith(missions: list);
  }

  /// Re-reads today's missions (e.g. when Home is shown again).
  Future<void> refresh() => _loadMissions();

  /// Claims the XP of a finished server mission (plus the daily bonus when
  /// it is the last one); the total XP is then read back from the server.
  Future<DailyMissionClaimResult> claim(String id) async {
    try {
      final (:xp, :bonus) = await _remote.claim(id);
      if (!ref.mounted) {
        return const DailyMissionClaimResult(isSuccess: true, message: '');
      }
      await ref.read(accountSyncProvider.notifier).refreshXpStats();
      await _loadMissions();
      return DailyMissionClaimResult(
        isSuccess: true,
        xpAwarded: xp,
        bonusXp: bonus,
        message: bonus > 0
            ? 'Misi selesai! +$xp XP · Bonus +$bonus XP'
            : 'Misi selesai! +$xp XP',
      );
    } on ApiException catch (error) {
      await _loadMissions();
      return DailyMissionClaimResult(isSuccess: false, message: error.message);
    } catch (_) {
      return const DailyMissionClaimResult(
        isSuccess: false,
        message: 'Tidak dapat terhubung ke server. Coba lagi.',
      );
    }
  }

  /// Offline sample: ticks a mission on the device (no XP).
  Future<void> toggleMission(String id) async {
    await _repository.toggleDailyMission(id);
    final updated = await _repository.getDailyMissions();
    state = state.copyWith(missions: updated);
  }

  Future<bool> completeShareMissionIfPosted({
    required String missionId,
    required Set<String> postIdsBefore,
    required Iterable<String> postIdsAfter,
  }) async {
    final hasNewPost = postIdsAfter.any((id) => !postIdsBefore.contains(id));
    if (!hasNewPost) return false;
    if (_isOnline) {
      // The server counts today's posts itself.
      await _loadMissions();
      return true;
    }
    await _repository.completeDailyMission(missionId);
    final updated = await _repository.getDailyMissions();
    state = state.copyWith(missions: updated);
    return true;
  }
}

final dailyMissionProvider =
    NotifierProvider<DailyMissionViewModel, DailyMissionState>(() {
      return DailyMissionViewModel();
    });
