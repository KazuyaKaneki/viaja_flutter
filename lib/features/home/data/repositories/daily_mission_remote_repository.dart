import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';

/// Daily missions of the signed-in user; progress and XP come from the
/// server (one WIB day).
class DailyMissionRemoteRepository {
  final ApiClient _client;

  const DailyMissionRemoteRepository(this._client);

  static int _readInt(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

  static DailyMissionType _type(Object? value) => switch (value) {
    'stamp' => DailyMissionType.stamp,
    'share' => DailyMissionType.share,
    _ => DailyMissionType.login,
  };

  /// A claimed mission shows as done; a finished one waits for its claim.
  static DailyMission parse(Map<String, dynamic> json) {
    final isClaimed = json['is_claimed'] == true;
    final isFinished = json['is_completed'] == true;
    return DailyMission(
      id: '${json['id']}',
      title: json['title']?.toString() ?? 'Misi harian',
      subtitle: json['subtitle']?.toString() ?? '',
      xpReward: _readInt(json['xp_reward']),
      isCompleted: isClaimed,
      isClaimable: isFinished && !isClaimed,
      currentProgress: _readInt(json['current_progress']),
      targetProgress: _readInt(json['target_progress']),
      actionText: json['action_text']?.toString(),
      type: _type(json['type']),
    );
  }

  Future<List<DailyMission>> fetch() async {
    final response = await _client.get(ApiConstants.gamificationDailyMissions);
    final list = response is Map<String, dynamic> && response['data'] is List
        ? response['data'] as List
        : const [];
    return [
      for (final item in list.whereType<Map<String, dynamic>>()) parse(item),
    ];
  }

  /// XP the server gave for the mission, and the bonus given when this
  /// claim finished every mission today. Throws [ApiException] when the
  /// mission is not finished or already claimed today.
  Future<({int xp, int bonus})> claim(String id) async {
    final response = await _client.post(ApiConstants.dailyMissionClaim(id));
    final data = response is Map<String, dynamic> && response['data'] is Map
        ? response['data'] as Map
        : const {};
    return (
      xp: _readInt(data['xp_awarded']),
      bonus: _readInt(data['bonus_xp']),
    );
  }
}

final dailyMissionRemoteRepositoryProvider =
    Provider<DailyMissionRemoteRepository>((ref) {
      return DailyMissionRemoteRepository(ref.watch(apiClientProvider));
    });
