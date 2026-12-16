import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/profile/data/services/contributor_api_service.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

/// The contributor's destinations, events and missions as kept by the
/// server. Every write goes to the server; nothing is stored on the phone.
class ContributorRepository {
  final ContributorApiService _api;

  const ContributorRepository(this._api);

  Future<ContributorDestinationList> fetchDestinations() async =>
      ContributorDestinationList.fromJson(await _api.fetchDestinations());

  Future<List<ContributorEvent>> fetchEvents() async =>
      (await _api.fetchEvents()).map(ContributorEvent.fromJson).toList();

  Future<List<ContributorMission>> fetchMissions() async =>
      (await _api.fetchMissions()).map(ContributorMission.fromJson).toList();

  Future<List<DestinationOption>> fetchDestinationOptions() async =>
      (await _api.fetchDestinationOptions())
          .map(DestinationOption.fromJson)
          .where((option) => option.id > 0)
          .toList();

  Future<({List<DestinationOption> items, bool hasMore})>
  fetchDestinationOptionsPage({
    String search = '',
    int page = 1,
    int perPage = 10,
  }) async {
    final result = await _api.fetchDestinationOptionsPage(
      search: search,
      page: page,
      perPage: perPage,
    );
    return (
      items: result.items
          .map(DestinationOption.fromJson)
          .where((option) => option.id > 0)
          .toList(),
      hasMore: result.hasMore,
    );
  }

  Future<List<DestinationCategory>> fetchCategories() async =>
      (await _api.fetchCategories()).map(DestinationCategory.fromJson).toList();

  Future<List<String>> fetchFacilities() async {
    try {
      final rows = await _api.fetchFacilities();
      return rows
          .map((row) => row['name']?.toString().trim() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// New destination proposal, or changes to [destinationId].
  Future<String?> proposeDestination(
    Map<String, dynamic> fields, {
    int? destinationId,
  }) {
    return destinationId == null
        ? _api.proposeDestination(fields)
        : _api.proposeDestinationChange(destinationId, fields);
  }

  Future<String?> proposeDestinationRemoval(int destinationId) =>
      _api.proposeDestinationRemoval(destinationId);

  Future<String?> updateSubmission(
    int submissionId,
    Map<String, dynamic> fields,
  ) => _api.updateSubmission(submissionId, fields);

  Future<void> withdrawSubmission(int submissionId) =>
      _api.withdrawSubmission(submissionId);

  Future<String> uploadImage(String filePath) => _api.uploadImage(filePath);

  Future<ContributorEvent> saveEvent(
    ContributorEventDraft draft, {
    int? eventId,
  }) async {
    final json = eventId == null
        ? await _api.createEvent(draft.toJson())
        : await _api.updateEvent(eventId, draft.toJson());
    return ContributorEvent.fromJson(json);
  }

  Future<void> deleteEvent(int eventId) => _api.deleteEvent(eventId);

  Future<List<ContributorParticipant>> fetchParticipants(int eventId) async {
    final data = await _api.fetchParticipants(eventId);
    return (data['participants'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ContributorParticipant.fromJson)
        .toList();
  }

  Future<ContributorMission> saveMission(
    ContributorMissionDraft draft, {
    int? missionId,
  }) async {
    final json = missionId == null
        ? await _api.createMission(draft.toJson())
        : await _api.updateMission(missionId, draft.toJson());
    return ContributorMission.fromJson(json);
  }

  Future<void> deleteMission(int missionId) => _api.deleteMission(missionId);
}

final contributorRepositoryProvider = Provider<ContributorRepository>(
  (ref) => ContributorRepository(ref.watch(contributorApiServiceProvider)),
);
