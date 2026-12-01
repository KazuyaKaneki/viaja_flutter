import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';

/// HTTP calls for Admin curation of destination submissions, events, and missions.
class AdminCurationApiService {
  final ApiClient _client;

  const AdminCurationApiService(this._client);

  static dynamic _data(dynamic body) =>
      body is Map<String, dynamic> && body.containsKey('data')
      ? body['data']
      : body;

  static List<Map<String, dynamic>> _list(dynamic body) {
    final data = _data(body);
    final rows = data is Map<String, dynamic> ? data['data'] : data;
    return (rows as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<List<AdminDestinationSubmission>>
  fetchPendingDestinationSubmissions() async {
    final rows = _list(
      await _client.get(
        ApiConstants.destinationSubmissions,
        queryParameters: const {'status': 'pending', 'per_page': 50},
      ),
    );
    return rows.map(AdminDestinationSubmission.fromJson).toList();
  }

  Future<AdminDestinationSubmission?> fetchDestinationSubmission(int id) async {
    final data = _data(
      await _client.get(ApiConstants.destinationSubmission(id)),
    );
    if (data is Map<String, dynamic>) {
      return AdminDestinationSubmission.fromJson(data);
    }
    return null;
  }

  Future<void> approveDestinationSubmission(int id, {String? notes}) async {
    await _client.post(
      ApiConstants.approveDestinationSubmission(id),
      body: {
        if (notes != null && notes.trim().isNotEmpty)
          'review_notes': notes.trim(),
      },
    );
  }

  Future<void> rejectDestinationSubmission(
    int id, {
    required String notes,
  }) async {
    await _client.post(
      ApiConstants.rejectDestinationSubmission(id),
      body: {'review_notes': notes.trim()},
    );
  }

  Future<({List<AdminPendingEvent> events, List<AdminPendingMission> missions})>
  fetchPendingContributions() async {
    final data = _data(await _client.get(ApiConstants.contributionsPending));
    if (data is! Map<String, dynamic>) {
      return (
        events: const <AdminPendingEvent>[],
        missions: const <AdminPendingMission>[],
      );
    }
    final events = (data['events'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AdminPendingEvent.fromJson)
        .toList();
    final missions = (data['missions'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AdminPendingMission.fromJson)
        .toList();
    return (events: events, missions: missions);
  }

  Future<void> approveEvent(int id, {String? notes}) async {
    await _client.post(
      ApiConstants.approveContributionEvent(id),
      body: {
        if (notes != null && notes.trim().isNotEmpty)
          'review_notes': notes.trim(),
      },
    );
  }

  Future<void> rejectEvent(int id, {required String notes}) async {
    await _client.post(
      ApiConstants.rejectContributionEvent(id),
      body: {'review_notes': notes.trim()},
    );
  }

  Future<void> approveMission(int id, {String? notes, int? badgeId}) async {
    await _client.post(
      ApiConstants.approveContributionMission(id),
      body: {
        if (notes != null && notes.trim().isNotEmpty)
          'review_notes': notes.trim(),
        'badge_id': ?badgeId,
      },
    );
  }

  Future<void> rejectMission(int id, {required String notes}) async {
    await _client.post(
      ApiConstants.rejectContributionMission(id),
      body: {'review_notes': notes.trim()},
    );
  }
}

final adminCurationApiServiceProvider = Provider<AdminCurationApiService>(
  (ref) => AdminCurationApiService(ref.watch(apiClientProvider)),
);
