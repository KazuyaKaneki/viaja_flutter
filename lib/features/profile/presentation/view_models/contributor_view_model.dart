import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/profile/data/repositories/contributor_repository.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

final contributorRepositoryProvider = Provider<ContributorRepository>((ref) {
  return ContributorRepository();
});

class ContributorState {
  final List<ContributorDestination> destinations;
  final List<ContributorEvent> events;
  final List<ContributorMissionVerification> missions;
  final List<ContributorParticipant> participants;
  final List<ContributorPoi> pois;
  final String selectedDestinationFilter;
  final String destinationSearchQuery;
  final String selectedMissionFilter;
  final String missionSearchQuery;
  final String participantSearchQuery;

  const ContributorState({
    this.destinations = const [],
    this.events = const [],
    this.missions = const [],
    this.participants = const [],
    this.pois = const [],
    this.selectedDestinationFilter = 'Aktif (15)',
    this.destinationSearchQuery = '',
    this.selectedMissionFilter = 'Perlu Verifikasi (4)',
    this.missionSearchQuery = '',
    this.participantSearchQuery = '',
  });

  ContributorState copyWith({
    List<ContributorDestination>? destinations,
    List<ContributorEvent>? events,
    List<ContributorMissionVerification>? missions,
    List<ContributorParticipant>? participants,
    List<ContributorPoi>? pois,
    String? selectedDestinationFilter,
    String? destinationSearchQuery,
    String? selectedMissionFilter,
    String? missionSearchQuery,
    String? participantSearchQuery,
  }) {
    return ContributorState(
      destinations: destinations ?? this.destinations,
      events: events ?? this.events,
      missions: missions ?? this.missions,
      participants: participants ?? this.participants,
      pois: pois ?? this.pois,
      selectedDestinationFilter:
          selectedDestinationFilter ?? this.selectedDestinationFilter,
      destinationSearchQuery:
          destinationSearchQuery ?? this.destinationSearchQuery,
      selectedMissionFilter:
          selectedMissionFilter ?? this.selectedMissionFilter,
      missionSearchQuery: missionSearchQuery ?? this.missionSearchQuery,
      participantSearchQuery:
          participantSearchQuery ?? this.participantSearchQuery,
    );
  }
}

class ContributorViewModel extends Notifier<ContributorState> {
  late ContributorRepository _repository;

  @override
  ContributorState build() {
    _repository = ref.watch(contributorRepositoryProvider);
    return ContributorState(
      destinations: _repository.getDestinations(),
      events: _repository.getEvents(),
      missions: _repository.getMissions(),
      participants: _repository.getParticipants(),
      pois: _repository.getPois(),
    );
  }

  void setDestinationFilter(String filter) {
    state = state.copyWith(selectedDestinationFilter: filter);
  }

  void setDestinationSearchQuery(String query) {
    state = state.copyWith(destinationSearchQuery: query);
  }

  void setMissionFilter(String filter) {
    state = state.copyWith(selectedMissionFilter: filter);
  }

  void setMissionSearchQuery(String query) {
    state = state.copyWith(missionSearchQuery: query);
  }

  void setParticipantSearchQuery(String query) {
    state = state.copyWith(participantSearchQuery: query);
  }

  void approveMission(String missionId) {
    _repository.approveMission(missionId);
    state = state.copyWith(missions: _repository.getMissions());
  }

  void rejectMission(String missionId) {
    _repository.rejectMission(missionId);
    state = state.copyWith(missions: _repository.getMissions());
  }

  void addMission(ContributorMissionVerification mission) {
    _repository.addMission(mission);
    state = state.copyWith(missions: _repository.getMissions());
  }

  void deleteDestination(String destinationId) {
    _repository.deleteDestination(destinationId);
    state = state.copyWith(destinations: _repository.getDestinations());
  }

  void addDestination(ContributorDestination destination) {
    _repository.addDestination(destination);
    state = state.copyWith(destinations: _repository.getDestinations());
  }

  void addEvent(ContributorEvent event) {
    _repository.addEvent(event);
    state = state.copyWith(events: _repository.getEvents());
  }

  void deleteEvent(String eventId) {
    _repository.deleteEvent(eventId);
    state = state.copyWith(events: _repository.getEvents());
  }

  void kickParticipant(String participantId) {
    _repository.kickParticipant(participantId);
    state = state.copyWith(participants: _repository.getParticipants());
  }

  void toggleParticipantCheckIn(String participantId) {
    _repository.toggleParticipantCheckIn(participantId);
    state = state.copyWith(participants: _repository.getParticipants());
  }

  void publishEvent(String eventId) {
    _repository.publishEvent(eventId);
    state = state.copyWith(events: _repository.getEvents());
  }

  void updateEvent(ContributorEvent event) {
    _repository.updateEvent(event);
    state = state.copyWith(events: _repository.getEvents());
  }

  void updateEventSchedule(
    String eventId,
    String startDate,
    String endDate, {
    String? briefingTime,
    String? meetingPoint,
    String? region,
  }) {
    _repository.updateEventSchedule(
      eventId,
      startDate,
      endDate,
      briefingTime: briefingTime,
      meetingPoint: meetingPoint,
      region: region,
    );
    state = state.copyWith(events: _repository.getEvents());
  }

  void movePoiUp(int index) {
    _repository.movePoiUp(index);
    state = state.copyWith(pois: _repository.getPois());
  }

  void movePoiDown(int index) {
    _repository.movePoiDown(index);
    state = state.copyWith(pois: _repository.getPois());
  }

  void addPoi(ContributorPoi poi) {
    _repository.addPoi(poi);
    state = state.copyWith(pois: _repository.getPois());
  }

  void deletePoi(int index) {
    _repository.deletePoi(index);
    state = state.copyWith(pois: _repository.getPois());
  }
}

final contributorViewModelProvider =
    NotifierProvider<ContributorViewModel, ContributorState>(
      ContributorViewModel.new,
    );
