import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<dynamic> getDestinations({
    int page = 1,
    int perPage = 15,
    Map<String, dynamic>? additionalFilters,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (additionalFilters != null && additionalFilters.isNotEmpty) {
      queryParams.addAll(additionalFilters);
    }
    return _client.get(
      ApiConstants.destinations,
      queryParameters: queryParams,
    );
  }
}

final explorationApiServiceProvider = Provider<ExplorationApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ExplorationApiService(apiClient);
});
