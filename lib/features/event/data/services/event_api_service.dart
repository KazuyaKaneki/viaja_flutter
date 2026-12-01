import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';

class EventCollectData {
  final int claimId;
  final int eventId;
  final String eventTitle;
  final String destinationName;
  final String destinationCity;
  final int pointsEarned;
  final int totalUserPoints;
  final int collectedCount;
  final int totalCheckpoints;
  final DateTime? claimedAt;

  const EventCollectData({
    required this.claimId,
    required this.eventId,
    required this.eventTitle,
    required this.destinationName,
    required this.destinationCity,
    required this.pointsEarned,
    required this.totalUserPoints,
    required this.collectedCount,
    required this.totalCheckpoints,
    this.claimedAt,
  });

  factory EventCollectData.fromJson(Map<String, dynamic> json) {
    final dest = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return EventCollectData(
      claimId: (json['claim_id'] as num?)?.toInt() ?? 0,
      eventId: (json['event_id'] as num?)?.toInt() ?? 0,
      eventTitle: json['event_title']?.toString() ?? '',
      destinationName: dest['name']?.toString() ?? '',
      destinationCity: dest['city']?.toString() ?? '',
      pointsEarned: (json['points_earned'] as num?)?.toInt() ?? 0,
      totalUserPoints: (json['total_user_points'] as num?)?.toInt() ?? 0,
      collectedCount: (json['collected_count'] as num?)?.toInt() ?? 0,
      totalCheckpoints: (json['total_checkpoints'] as num?)?.toInt() ?? 0,
      claimedAt: json['claimed_at'] != null
          ? DateTime.tryParse(json['claimed_at'].toString())
          : null,
    );
  }
}

class EventLeaderboardResponse {
  final int totalParticipants;
  final List<EventLeaderboardEntry> leaderboard;
  final EventLeaderboardEntry? myRank;
  final String? eventTitle;
  final String? grandPrizeName;

  const EventLeaderboardResponse({
    required this.totalParticipants,
    required this.leaderboard,
    this.myRank,
    this.eventTitle,
    this.grandPrizeName,
  });
}

class EventApiService {
  final ApiClient _client;

  EventApiService(this._client);

  Future<dynamic> getEventsRaw({String? status = 'active'}) async {
    final params = <String, dynamic>{};
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }
    return _client.get(ApiConstants.events, queryParameters: params);
  }

  Future<List<EventBabak>> getEvents({String? status = 'active'}) async {
    final response = await getEventsRaw(status: status);
    final list = _extractList(response);
    return list
        .whereType<Map<String, dynamic>>()
        .map((item) => _parseEventBabak(item))
        .toList();
  }

  Future<dynamic> getActiveEventRaw() async {
    return _client.get(ApiConstants.activeEvent);
  }

  Future<EventBabak> getActiveEvent() async {
    final response = await getActiveEventRaw();
    final data = _extractMap(response);
    if (data == null) {
      throw const ApiException(
        statusCode: 404,
        message: 'Tidak ada event aktif.',
      );
    }
    return _parseEventBabak(data);
  }

  Future<dynamic> getEventDetailRaw(String id) async {
    return _client.get(ApiConstants.eventDetail(id));
  }

  Future<Map<String, dynamic>> getEventDetail(String id) async {
    final response = await getEventDetailRaw(id);
    final data = _extractMap(response);
    return data ?? const <String, dynamic>{};
  }

  Future<dynamic> collectCheckpointCodeRaw(String eventId, String code) async {
    return _client.post(
      ApiConstants.eventCollect(eventId),
      body: {'code': code},
    );
  }

  Future<EventCollectData> collectCheckpointCode(
    String eventId,
    String code,
  ) async {
    final response = await collectCheckpointCodeRaw(eventId, code);
    final data = _extractMap(response);
    if (data == null) {
      throw const ApiException(
        statusCode: 422,
        message: 'Respons klaim tidak valid.',
      );
    }
    return EventCollectData.fromJson(data);
  }

  Future<dynamic> getEventLeaderboardRaw(
    String eventId, {
    int limit = 50,
  }) async {
    return _client.get(
      ApiConstants.eventLeaderboard(eventId),
      queryParameters: {'limit': limit},
    );
  }

  Future<EventLeaderboardResponse> getEventLeaderboard(
    String eventId, {
    int limit = 50,
  }) async {
    final response = await getEventLeaderboardRaw(eventId, limit: limit);
    return _parseLeaderboardResponse(response);
  }

  Future<dynamic> getActiveEventLeaderboardRaw({int limit = 50}) async {
    return _client.get(
      ApiConstants.activeEventLeaderboard,
      queryParameters: {'limit': limit},
    );
  }

  Future<EventLeaderboardResponse> getActiveEventLeaderboard({
    int limit = 50,
  }) async {
    final response = await getActiveEventLeaderboardRaw(limit: limit);
    return _parseLeaderboardResponse(response);
  }

  Future<EventValidationResult> submitCode(String eventId, String code) async {
    try {
      final result = await collectCheckpointCode(eventId, code);
      return EventValidationResult(
        status: EventValidationStatus.success,
        message: 'Berhasil mengklaim checkpoint event!',
        keysAwarded: 1,
        locationName: result.destinationName.isNotEmpty
            ? result.destinationName
            : null,
      );
    } on ApiException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('sudah pernah') || msg.contains('already')) {
        return EventValidationResult(
          status: EventValidationStatus.alreadyClaimed,
          message: e.message,
        );
      }
      if (msg.contains('berakhir') ||
          msg.contains('ended') ||
          msg.contains('tidak aktif')) {
        return EventValidationResult(
          status: EventValidationStatus.eventEnded,
          message: e.message,
        );
      }
      if (msg.contains('lokasi') ||
          msg.contains('jarak') ||
          msg.contains('range')) {
        return EventValidationResult(
          status: EventValidationStatus.outOfRange,
          message: e.message,
        );
      }
      return EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: e.message,
      );
    }
  }

  /// GET /api/events/active: the running event with its checkpoints and,
  /// with a token, `my_progress`. Null when no event is running.
  Future<Map<String, dynamic>?> getActiveEventJson() async {
    final response = await getActiveEventRaw();
    if (response is Map<String, dynamic> &&
        response['data'] is Map<String, dynamic>) {
      return response['data'] as Map<String, dynamic>;
    }
    return null;
  }

  /// POST /api/events/validate-code: claims the key of one checkpoint. The
  /// server checks the code and that [latitude]/[longitude] lie inside the
  /// checkpoint radius, then awards the checkpoint points as XP.
  Future<Map<String, dynamic>> validateKey({
    required String locationId,
    required String code,
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    bool isMocked = false,
  }) async {
    final response = await _client.post(
      ApiConstants.eventValidateCode,
      body: {
        'location_id': int.tryParse(locationId) ?? locationId,
        'code': code,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy_m': accuracyMeters,
        'is_mocked': isMocked,
      },
    );
    return _extractMap(response) ?? const <String, dynamic>{};
  }

  /// GET /api/events/upcoming: the next event within two weeks, announced
  /// without posts or clues. Null when there is none.
  Future<Map<String, dynamic>?> getUpcomingEventJson() async {
    final response = await _client.get(ApiConstants.upcomingEvent);
    return response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : null;
  }

  /// GET /api/events/recent-finished: the event the user joined that ended in
  /// the last three days. Null when there is none.
  Future<Map<String, dynamic>?> getRecentFinishedEventJson() async {
    final response = await _client.get(ApiConstants.recentFinishedEvent);
    return response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : null;
  }

  /// POST /api/events/{id}/join: joins the running event. Idempotent.
  Future<Map<String, dynamic>> joinEvent(String eventId) async {
    final response = await _client.post(ApiConstants.eventJoin(eventId));
    return _extractMap(response) ?? const <String, dynamic>{};
  }

  /// POST /api/events/{id}/claim-bonus: end-of-event bonus by role.
  Future<Map<String, dynamic>> claimBonus(String eventId) async {
    final response = await _client.post(ApiConstants.eventClaimBonus(eventId));
    return _extractMap(response) ?? const <String, dynamic>{};
  }

  List<dynamic> _extractList(dynamic response) {
    if (response is List) {
      return response;
    }
    if (response is Map<String, dynamic>) {
      if (response['data'] is List) {
        return response['data'] as List;
      }
    }
    return const [];
  }

  Map<String, dynamic>? _extractMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      if (response['data'] is Map<String, dynamic>) {
        return response['data'] as Map<String, dynamic>;
      }
      return response;
    }
    return null;
  }

  EventLeaderboardResponse _parseLeaderboardResponse(dynamic response) {
    final data = _extractMap(response) ?? const <String, dynamic>{};
    final totalParticipants =
        (data['total_participants'] as num?)?.toInt() ?? 0;
    final eventMap = data['event'] is Map<String, dynamic>
        ? data['event'] as Map<String, dynamic>
        : null;
    final eventTitle = eventMap?['title']?.toString();
    final grandPrizeName = eventMap?['grand_prize_name']?.toString();

    final rawLeaderboard = data['leaderboard'] is List
        ? data['leaderboard'] as List
        : const [];
    final leaderboard = rawLeaderboard
        .whereType<Map<String, dynamic>>()
        .map((entry) => _parseLeaderboardEntry(entry))
        .toList();

    EventLeaderboardEntry? myRank;
    if (data['my_rank'] is Map<String, dynamic>) {
      myRank = _parseLeaderboardEntry(
        data['my_rank'] as Map<String, dynamic>,
        isCurrentUser: true,
      );
    }

    return EventLeaderboardResponse(
      totalParticipants: totalParticipants,
      leaderboard: leaderboard,
      myRank: myRank,
      eventTitle: eventTitle,
      grandPrizeName: grandPrizeName,
    );
  }

  EventLeaderboardEntry _parseLeaderboardEntry(
    Map<String, dynamic> json, {
    bool isCurrentUser = false,
    int totalLocations = 3,
  }) {
    final name = json['name']?.toString() ?? 'Penjelajah';
    final rank = (json['rank'] as num?)?.toInt() ?? 0;
    final keysCount =
        (json['collected_count'] as num?)?.toInt() ??
        (json['keys_count'] as num?)?.toInt() ??
        0;
    final lastCollectedStr = json['last_collected_at']?.toString();
    final lastCollected = lastCollectedStr != null
        ? DateTime.tryParse(lastCollectedStr)
        : null;
    final claimedTimes = lastCollected != null
        ? [lastCollected]
        : const <DateTime>[];

    return EventLeaderboardEntry(
      rank: rank,
      name: name,
      initials: _extractInitials(name),
      keysCount: keysCount,
      locationsCompleted: keysCount,
      totalLocations: totalLocations,
      isCurrentUser: isCurrentUser,
      claimedKeyTimes: claimedTimes,
    );
  }

  String _extractInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  EventBabak _parseEventBabak(Map<String, dynamic> json) {
    final code = json['code']?.toString() ?? '';
    final title = json['title']?.toString() ?? '';
    final description = json['description']?.toString() ?? '';
    final startTime = json['start_time']?.toString() ?? '';
    final endTime = json['end_time']?.toString() ?? '';
    final periodText = _formatPeriod(startTime, endTime);
    final prizeName = json['grand_prize_name']?.toString() ?? '';
    final participantsCount =
        (json['participants_count'] as num?)?.toInt() ??
        (json['total_participants'] as num?)?.toInt() ??
        0;
    final isActive =
        json['is_active'] == true ||
        (json['is_active'] == null && json['status'] != 'completed');

    return EventBabak(
      roundTitle: code,
      title: title,
      subtitle: description,
      periodText: periodText,
      totalParticipants: participantsCount,
      grandPrize: EventPrizeInfo(
        title: prizeName,
        subtitle: 'Pemenang Pertama',
        badgeText: 'GRAND PRIZE',
      ),
      status: isActive ? EventStatus.active : EventStatus.completed,
    );
  }

  String _formatPeriod(String start, String end) {
    final startDate = DateTime.tryParse(start);
    final endDate = DateTime.tryParse(end);
    if (startDate != null && endDate != null) {
      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Ags',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      final sMonth = months[startDate.month];
      final eMonth = months[endDate.month];
      return '${startDate.day} $sMonth - ${endDate.day} $eMonth ${endDate.year}';
    }
    return '14 Okt - 20 Okt 2026';
  }
}

final eventApiServiceProvider = Provider<EventApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return EventApiService(apiClient);
});
