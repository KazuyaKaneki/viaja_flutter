import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

/// HTTP calls of the contributor workspace (`/api/contributor/*`).
/// Returns the `data` part of each response; errors surface as
/// [ApiException] with the server's message.
class ContributorApiService {
  final ApiClient _client;

  const ContributorApiService(this._client);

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

  static String? _message(dynamic body) =>
      body is Map<String, dynamic> ? body['message']?.toString() : null;

  Future<Map<String, dynamic>> fetchDestinations() async {
    final data = _data(await _client.get(ApiConstants.contributorDestinations));
    return data is Map<String, dynamic> ? data : const {};
  }

  /// Sends a destination proposal; returns the server's message.
  Future<String?> proposeDestination(Map<String, dynamic> body) async =>
      _message(
        await _client.post(ApiConstants.contributorDestinations, body: body),
      );

  Future<String?> proposeDestinationChange(
    int id,
    Map<String, dynamic> body,
  ) async => _message(
    await _client.put(ApiConstants.contributorDestination(id), body: body),
  );

  Future<String?> proposeDestinationRemoval(int id) async =>
      _message(await _client.delete(ApiConstants.contributorDestination(id)));

  Future<String?> updateSubmission(int id, Map<String, dynamic> body) async =>
      _message(
        await _client.put(ApiConstants.contributorSubmission(id), body: body),
      );

  Future<void> withdrawSubmission(int id) async {
    await _client.delete(ApiConstants.contributorSubmission(id));
  }

  /// Uploads a photo and returns its `/storage/...` URL.
  Future<String> uploadImage(String filePath) async {
    final file = await http.MultipartFile.fromPath('image', filePath);
    final data = _data(
      await _client.postMultipart(
        ApiConstants.contributorUploads,
        fields: const {},
        files: [file],
      ),
    );
    final url = data is Map<String, dynamic> ? data['url']?.toString() : null;
    if (url == null || url.isEmpty) {
      throw const ApiException(
        statusCode: 500,
        message: 'Foto gagal diunggah.',
      );
    }
    return url;
  }

  Future<List<Map<String, dynamic>>> fetchEvents() async =>
      _list(await _client.get(ApiConstants.contributorEvents));

  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> body) async {
    final data = _data(
      await _client.post(ApiConstants.contributorEvents, body: body),
    );
    return data is Map<String, dynamic> ? data : const {};
  }

  Future<Map<String, dynamic>> updateEvent(
    int id,
    Map<String, dynamic> body,
  ) async {
    final data = _data(
      await _client.put(ApiConstants.contributorEvent(id), body: body),
    );
    return data is Map<String, dynamic> ? data : const {};
  }

  Future<void> deleteEvent(int id) async {
    await _client.delete(ApiConstants.contributorEvent(id));
  }

  Future<Map<String, dynamic>> fetchParticipants(int eventId) async {
    final data = _data(
      await _client.get(ApiConstants.contributorEventParticipants(eventId)),
    );
    return data is Map<String, dynamic> ? data : const {};
  }

  Future<List<Map<String, dynamic>>> fetchMissions() async =>
      _list(await _client.get(ApiConstants.contributorMissions));

  Future<Map<String, dynamic>> createMission(Map<String, dynamic> body) async {
    final data = _data(
      await _client.post(ApiConstants.contributorMissions, body: body),
    );
    return data is Map<String, dynamic> ? data : const {};
  }

  Future<Map<String, dynamic>> updateMission(
    int id,
    Map<String, dynamic> body,
  ) async {
    final data = _data(
      await _client.put(ApiConstants.contributorMission(id), body: body),
    );
    return data is Map<String, dynamic> ? data : const {};
  }

  Future<void> deleteMission(int id) async {
    await _client.delete(ApiConstants.contributorMission(id));
  }

  /// Published destinations, for picking event posts and mission places.
  Future<List<Map<String, dynamic>>> fetchDestinationOptions() async => _list(
    await _client.get(
      ApiConstants.destinations,
      queryParameters: const {'per_page': 200},
    ),
  );

  Future<List<Map<String, dynamic>>> fetchCategories() async => _list(
    await _client.get(
      ApiConstants.categories,
      queryParameters: const {'per_page': 100},
    ),
  );
}

final contributorApiServiceProvider = Provider<ContributorApiService>(
  (ref) => ContributorApiService(ref.watch(apiClientProvider)),
);
