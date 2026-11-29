import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';

class StreakRemoteRepository {
  final ApiClient _client;

  StreakRemoteRepository(this._client);

  Future<StreakData> fetch({DateTime? today}) async {
    final response = await _client.get(ApiConstants.gamificationStreak);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons streak tidak dikenali');
    }
    return parse(data, today: today ?? DateTime.now());
  }

  static DateTime? _readDate(dynamic value) {
    if (value is! String) return null;
    final parsed = DateTime.tryParse(value);
    return parsed == null ? null : StreakData.dateOnly(parsed);
  }

  static int _readInt(dynamic value, int fallback) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  /// Maps GET /api/gamification/streak. Milestone rewards stay in the app;
  /// "XP hari ini" shows the XP the server recorded today.
  static StreakData parse(
    Map<String, dynamic> json, {
    required DateTime today,
  }) {
    final day = StreakData.dateOnly(today);
    final activeDays = <DateTime>{
      for (final value in (json['active_days'] as List? ?? const []))
        ?_readDate(value),
    };
    final lastActive = _readDate(json['last_active_date']) ?? day;
    final rawMilestones = json['milestones'];
    final parsedMilestones = rawMilestones is List && rawMilestones.isNotEmpty
        ? [
            for (final item in rawMilestones)
              if (item is Map)
                StreakMilestone(
                  day: _readInt(item['day'], 7),
                  reward: (item['reward'] ?? '').toString(),
                  rewardType: item['reward_type']?.toString() == 'badge'
                      ? StreakMilestoneRewardType.badge
                      : StreakMilestoneRewardType.xp,
                ),
          ]
        : MockStreakRepository.milestones;
    return StreakData(
      currentStreak: _readInt(json['current_streak'], 0),
      recordStreak: _readInt(json['record_streak'], 0),
      activeSince: _readDate(json['active_since']) ?? lastActive,
      lastActiveDate: lastActive,
      activeDays: Set.unmodifiable(activeDays),
      milestones: parsedMilestones.isNotEmpty
          ? parsedMilestones
          : MockStreakRepository.milestones,
      shieldsUsed: _readInt(json['shields_used'], 0),
      shieldsOwned: _readInt(json['shields_owned'], 0),
      shieldCapacity: _readInt(json['shield_capacity'], 3),
      shieldEarnEveryDays: _readInt(json['shield_earn_every_days'], 7),
      dailyXpReward: _readInt(json['xp_today'], 0),
    );
  }
}

final streakRemoteRepositoryProvider = Provider<StreakRemoteRepository>((ref) {
  return StreakRemoteRepository(ref.watch(apiClientProvider));
});

/// Streak from the server for the signed-in user; null until the first
/// successful sync (the app then shows the offline sample).
class ServerStreakNotifier extends Notifier<StreakData?> {
  @override
  StreakData? build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) state = null;
    });
    return null;
  }

  Future<bool> refresh() async {
    try {
      final data = await ref.read(streakRemoteRepositoryProvider).fetch();
      if (!ref.mounted) return false;
      state = data;
      return true;
    } catch (_) {
      return false;
    }
  }
}

final serverStreakProvider =
    NotifierProvider<ServerStreakNotifier, StreakData?>(
      ServerStreakNotifier.new,
    );
