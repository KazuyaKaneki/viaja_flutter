import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/exploration/data/models/waypoint_api_models.dart';

export 'package:viaja_app/features/exploration/data/models/waypoint_api_models.dart';

class ExplorationApiService {
  final ApiClient _client;

  ExplorationApiService(this._client);

  ApiClient get client => _client;

  Future<WaypointCurrentResponse> getCurrentWaypoint(
    String missionId, {
    required int userId,
  }) async {
    final response = await _client.get(
      ApiConstants.missionCurrentStep(missionId),
      queryParameters: {'user_id': userId},
    );
    if (response is Map<String, dynamic>) {
      return WaypointCurrentResponse.fromJson(response);
    }
    return const WaypointCurrentResponse();
  }

  Future<WaypointVerifyResponse> verifyWaypoint(
    String missionId, {
    required int userId,
    required int stepId,
    required String qrHash,
    required double latitude,
    required double longitude,
  }) async {
    final response = await _client.post(
      ApiConstants.missionVerifyStep(missionId),
      body: {
        'user_id': userId,
        'step_id': stepId,
        'qr_payload_hash': qrHash,
        'user_latitude': latitude,
        'user_longitude': longitude,
      },
    );
    if (response is Map<String, dynamic>) {
      return WaypointVerifyResponse.fromJson(response);
    }
    return const WaypointVerifyResponse();
  }

  /// Ids of every server mission at a destination (published ones only: the
  /// server hides proposals that wait for review).
  Future<List<int>> findMissionIdsForDestination(
    int destinationServerId,
  ) async {
    final missions = await _client.getAllPages(
      ApiConstants.missions,
      queryParameters: {'destination_id': destinationServerId},
    );
    return [
      for (final item in missions)
        if (item['id'] is num)
          (item['id'] as num).toInt()
        else if (int.tryParse('${item['id'] ?? ''}') != null)
          int.parse('${item['id']}'),
    ];
  }

  /// Id of the first server mission at a destination, or null when it has none.
  Future<int?> findMissionIdForDestination(int destinationServerId) async {
    final ids = await findMissionIdsForDestination(destinationServerId);
    return ids.firstOrNull;
  }

  /// GET /api/missions/{id}/progress: every waypoint with the user's status.
  Future<Map<String, dynamic>> getMissionProgress(int missionId) async {
    final response = await _client.get(
      ApiConstants.missionProgress('$missionId'),
    );
    if (response is Map<String, dynamic> &&
        response['data'] is Map<String, dynamic>) {
      return response['data'] as Map<String, dynamic>;
    }
    return const <String, dynamic>{};
  }

  /// POST /api/missions/{id}/steps/verify confirming GPS arrival inside the
  /// waypoint geofence radius. Awards waypoint XP (and completion/badge XP
  /// on the final waypoint). Throws [ApiException] when refused.
  Future<Map<String, dynamic>> confirmWaypointArrival(
    int missionId, {
    required int stepId,
    required double latitude,
    required double longitude,
    bool isMocked = false,
  }) async {
    final response = await _client.post(
      ApiConstants.missionVerifyStep('$missionId'),
      body: {
        'step_id': stepId,
        'code': 'GPS_ARRIVAL',
        'user_latitude': latitude,
        'user_longitude': longitude,
        'is_mocked': isMocked,
      },
    );
    if (response is Map<String, dynamic> &&
        response['data'] is Map<String, dynamic>) {
      return response['data'] as Map<String, dynamic>;
    }
    return const <String, dynamic>{};
  }

  /// POST /api/missions/{id}/steps/verify with the plaque text; the server
  /// hashes it, checks the position and gives the waypoint (and completion)
  /// XP. Throws [ApiException] with the server message when refused.
  Future<Map<String, dynamic>> verifyWaypointCode(
    int missionId, {
    required int stepId,
    required String code,
    required double latitude,
    required double longitude,
    bool isMocked = false,
  }) async {
    final response = await _client.post(
      ApiConstants.missionVerifyStep('$missionId'),
      body: {
        'step_id': stepId,
        'code': code,
        'user_latitude': latitude,
        'user_longitude': longitude,
        'is_mocked': isMocked,
      },
    );
    if (response is Map<String, dynamic> &&
        response['data'] is Map<String, dynamic>) {
      return response['data'] as Map<String, dynamic>;
    }
    return const <String, dynamic>{};
  }

  /// POST /api/missions/{mission}/steps/{step}/check-code
  /// Verifies a plaque code in practice replay mode without awarding XP or
  /// changing user mission progress on the server.
  Future<({bool valid, String message})> checkPracticeStepCode(
    int missionId, {
    required int stepId,
    required String code,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
  }) async {
    final response = await _client.post(
      '/api/missions/$missionId/steps/$stepId/check-code',
      body: {
        'code': code,
        'latitude': ?latitude,
        'longitude': ?longitude,
        'accuracy_m': ?accuracyMeters,
      },
    );
    if (response is Map<String, dynamic>) {
      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
      final valid = data['valid'] == true;
      final message = (data['message'] ?? response['message'] ?? '')
          .toString()
          .trim();
      return (
        valid: valid,
        message: message.isEmpty
            ? (valid ? 'Kode valid.' : 'Kode tidak valid.')
            : message,
      );
    }
    return (valid: false, message: 'Respons server tidak valid.');
  }

  /// POST /api/missions/{id}/steps/verify-photo (multipart `photo`). Returns
  /// the server's `data`: a verified waypoint, or `verified: false` with the
  /// AI's reason, `attempts_left` and `can_use_code`.
  Future<Map<String, dynamic>> verifyWaypointPhoto(
    int missionId, {
    required int stepId,
    required List<int> photoBytes,
    required String fileName,
    required double latitude,
    required double longitude,
    bool isMocked = false,
  }) async {
    final response = await _client.postMultipart(
      ApiConstants.missionVerifyPhoto('$missionId'),
      fields: {
        'step_id': '$stepId',
        'user_latitude': '$latitude',
        'user_longitude': '$longitude',
        'is_mocked': isMocked ? '1' : '0',
      },
      files: [
        http.MultipartFile.fromBytes('photo', photoBytes, filename: fileName),
      ],
    );
    if (response is Map<String, dynamic> &&
        response['data'] is Map<String, dynamic>) {
      return response['data'] as Map<String, dynamic>;
    }
    return const <String, dynamic>{};
  }

  Future<dynamic> getDestinations({
    int page = 1,
    int perPage = 10,
    Map<String, dynamic>? additionalFilters,
  }) async {
    final queryParams = <String, dynamic>{'page': page, 'per_page': perPage};
    if (additionalFilters != null && additionalFilters.isNotEmpty) {
      queryParams.addAll(additionalFilters);
    }
    return _client.get(ApiConstants.destinations, queryParameters: queryParams);
  }

  Future<List<Map<String, dynamic>>> searchDestinations({
    required String query,
    String? category,
    double? latitude,
    double? longitude,
  }) async {
    final queryParams = <String, dynamic>{
      'q': query,
      if (category != null && category.isNotEmpty) 'category': category,
      'latitude': ?latitude,
      'longitude': ?longitude,
    };
    final response = await _client.get(
      ApiConstants.searchDestinations,
      queryParameters: queryParams,
    );
    if (response is Map<String, dynamic> && response['data'] is List) {
      return (response['data'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return const [];
  }

  Future<List<String>> getSearchKeywords() async {
    final response = await _client.get(ApiConstants.searchKeywords);
    if (response is Map<String, dynamic> && response['data'] is List) {
      return (response['data'] as List)
          .map((item) => item.toString())
          .where((k) => k.isNotEmpty)
          .toList();
    }
    return const [];
  }
}

final explorationApiServiceProvider = Provider<ExplorationApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ExplorationApiService(apiClient);
});
