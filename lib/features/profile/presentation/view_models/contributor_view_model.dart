import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/profile/data/repositories/contributor_repository.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

export 'package:viaja_app/features/profile/data/repositories/contributor_repository.dart'
    show contributorRepositoryProvider;

class ContributorState {
  final bool isLoading;
  final String? errorMessage;
  final ContributorDestinationList destinations;
  final List<ContributorEvent> events;
  final List<ContributorMission> missions;
  final List<DestinationOption> destinationOptions;
  final List<DestinationCategory> categories;
  final List<String> facilities;

  const ContributorState({
    this.isLoading = false,
    this.errorMessage,
    this.destinations = const ContributorDestinationList(),
    this.events = const [],
    this.missions = const [],
    this.destinationOptions = const [],
    this.categories = const [],
    this.facilities = const [],
  });

  int get publishedEventsCount =>
      events.where((e) => e.status == ContributionStatus.published).length;

  int get publishedMissionsCount =>
      missions.where((m) => m.status == ContributionStatus.published).length;

  ContributorState copyWith({
    bool? isLoading,
    String? Function()? errorMessage,
    ContributorDestinationList? destinations,
    List<ContributorEvent>? events,
    List<ContributorMission>? missions,
    List<DestinationOption>? destinationOptions,
    List<DestinationCategory>? categories,
    List<String>? facilities,
  }) {
    return ContributorState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      destinations: destinations ?? this.destinations,
      events: events ?? this.events,
      missions: missions ?? this.missions,
      destinationOptions: destinationOptions ?? this.destinationOptions,
      categories: categories ?? this.categories,
      facilities: facilities ?? this.facilities,
    );
  }
}

/// The contributor workspace screens' state. Every action talks to the
/// server and returns an error message to show, or null when it worked.
class ContributorViewModel extends Notifier<ContributorState> {
  static const String networkErrorMessage =
      'Tidak dapat terhubung ke server. Coba lagi.';

  ContributorRepository get _repository =>
      ref.read(contributorRepositoryProvider);

  bool _isAllowedSession(UserSession? session) {
    if (session == null || !session.isLoggedIn) return false;
    final role = session.userRole?.trim();
    if (role == null || role.isEmpty) return false;
    return isAdminOrContributorRole(role);
  }

  @override
  ContributorState build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final prev = previous?.value;
      final curr = next.value;
      final changed =
          prev?.isLoggedIn != curr?.isLoggedIn ||
          prev?.userId != curr?.userId ||
          prev?.userRole != curr?.userRole ||
          prev?.accessToken != curr?.accessToken;
      if (!changed) return;
      if (!_isAllowedSession(curr)) {
        state = const ContributorState(
          errorMessage: contributorForbiddenMessage,
        );
        return;
      }
      state = const ContributorState(isLoading: true);
      Future.microtask(load);
    });
    final session = ref.read(sessionProvider).value;
    if (!_isAllowedSession(session)) {
      return const ContributorState(
        errorMessage: contributorForbiddenMessage,
      );
    }
    Future.microtask(load);
    return const ContributorState(isLoading: true);
  }

  static String messageOf(Object error) {
    if (error is ApiException) return error.message;
    return networkErrorMessage;
  }

  /// Loads everything the screens need; keeps what loaded on a failure.
  Future<void> load() async {
    final session = ref.read(sessionProvider).value;
    if (!_isAllowedSession(session)) {
      state = const ContributorState(
        errorMessage: contributorForbiddenMessage,
      );
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: () => null);
    try {
      final results = await Future.wait([
        _repository.fetchDestinations(),
        _repository.fetchEvents(),
        _repository.fetchMissions(),
        _repository.fetchDestinationOptions(),
        _repository.fetchCategories(),
        _repository.fetchFacilities(),
      ]);
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        destinations: results[0] as ContributorDestinationList,
        events: results[1] as List<ContributorEvent>,
        missions: results[2] as List<ContributorMission>,
        destinationOptions: results[3] as List<DestinationOption>,
        categories: results[4] as List<DestinationCategory>,
        facilities: results[5] as List<String>,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: () => messageOf(error),
      );
    }
  }

  Future<void> _reloadDestinations() async {
    final destinations = await _repository.fetchDestinations();
    if (ref.mounted) state = state.copyWith(destinations: destinations);
  }

  Future<String?> proposeDestination(
    Map<String, dynamic> fields, {
    int? destinationId,
  }) async {
    try {
      await _repository.proposeDestination(
        fields,
        destinationId: destinationId,
      );
      await Future.wait([
        _reloadDestinations(),
        ref.read(destinationDirectoryProvider.notifier).refresh(),
      ]);
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  Future<String?> proposeDestinationRemoval(int destinationId) async {
    try {
      await _repository.proposeDestinationRemoval(destinationId);
      await Future.wait([
        _reloadDestinations(),
        ref.read(destinationDirectoryProvider.notifier).refresh(),
      ]);
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  Future<String?> updateSubmission(
    int submissionId,
    Map<String, dynamic> fields,
  ) async {
    try {
      await _repository.updateSubmission(submissionId, fields);
      await _reloadDestinations();
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  Future<String?> withdrawSubmission(int submissionId) async {
    try {
      await _repository.withdrawSubmission(submissionId);
      await _reloadDestinations();
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  /// Uploads a photo; returns (url, null) or (null, error message).
  Future<(String?, String?)> uploadImage(String filePath) async {
    try {
      return (await _repository.uploadImage(filePath), null);
    } catch (error) {
      return (null, messageOf(error));
    }
  }

  Future<String?> saveEvent(ContributorEventDraft draft, {int? eventId}) async {
    try {
      await _repository.saveEvent(draft, eventId: eventId);
      final events = await _repository.fetchEvents();
      if (ref.mounted) state = state.copyWith(events: events);
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  Future<String?> deleteEvent(int eventId) async {
    try {
      await _repository.deleteEvent(eventId);
      if (ref.mounted) {
        state = state.copyWith(
          events: state.events.where((e) => e.id != eventId).toList(),
        );
      }
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  Future<String?> saveMission(
    ContributorMissionDraft draft, {
    int? missionId,
  }) async {
    try {
      await _repository.saveMission(draft, missionId: missionId);
      final missions = await _repository.fetchMissions();
      if (ref.mounted) state = state.copyWith(missions: missions);
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }

  Future<String?> deleteMission(int missionId) async {
    try {
      await _repository.deleteMission(missionId);
      if (ref.mounted) {
        state = state.copyWith(
          missions: state.missions.where((m) => m.id != missionId).toList(),
        );
      }
      return null;
    } catch (error) {
      return messageOf(error);
    }
  }
}

final contributorViewModelProvider =
    NotifierProvider<ContributorViewModel, ContributorState>(
      ContributorViewModel.new,
    );

/// Participants of one event, read-only, straight from the server.
final contributorEventParticipantsProvider = FutureProvider.autoDispose
    .family<List<ContributorParticipant>, int>((ref, eventId) {
      return ref.read(contributorRepositoryProvider).fetchParticipants(eventId);
    });
