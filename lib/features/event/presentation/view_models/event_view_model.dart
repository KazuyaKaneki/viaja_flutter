import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/event/data/repositories/event_repository.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';

class EventState {
  final bool isLoading;
  final String? errorMessage;
  final EventBabak activeBabak;
  final List<EventLocation> locations;
  final String selectedLocationId;
  final bool isListView;
  final List<EventLeaderboardEntry> leaderboard;
  final EventLeaderboardEntry currentUserEntry;
  final EventValidationResult? lastValidationResult;
  final bool isValidating;

  const EventState({
    this.isLoading = false,
    this.errorMessage,
    required this.activeBabak,
    required this.locations,
    required this.selectedLocationId,
    this.isListView = false,
    required this.leaderboard,
    required this.currentUserEntry,
    this.lastValidationResult,
    this.isValidating = false,
  });

  EventLocation get selectedLocation {
    return locations.firstWhere(
      (loc) => loc.id == selectedLocationId,
      orElse: () => locations.first,
    );
  }

  int get selectedLocationIndex {
    final idx = locations.indexWhere((loc) => loc.id == selectedLocationId);
    return idx >= 0 ? idx : 0;
  }

  EventState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    EventBabak? activeBabak,
    List<EventLocation>? locations,
    String? selectedLocationId,
    bool? isListView,
    List<EventLeaderboardEntry>? leaderboard,
    EventLeaderboardEntry? currentUserEntry,
    EventValidationResult? lastValidationResult,
    bool clearValidationResult = false,
    bool? isValidating,
  }) {
    return EventState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeBabak: activeBabak ?? this.activeBabak,
      locations: locations ?? this.locations,
      selectedLocationId: selectedLocationId ?? this.selectedLocationId,
      isListView: isListView ?? this.isListView,
      leaderboard: leaderboard ?? this.leaderboard,
      currentUserEntry: currentUserEntry ?? this.currentUserEntry,
      lastValidationResult: clearValidationResult
          ? null
          : (lastValidationResult ?? this.lastValidationResult),
      isValidating: isValidating ?? this.isValidating,
    );
  }
}

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return MockEventRepository();
});

class EventViewModel extends Notifier<EventState> {
  late EventRepository _repository;

  @override
  EventState build() {
    _repository = ref.read(eventRepositoryProvider);
    final active = _repository.getActiveEvent();
    final locations = _repository.getLocations();
    final leaderboard = _repository.getLeaderboard();
    final currentUser = _repository.getCurrentUserEntry();

    return EventState(
      activeBabak: active,
      locations: locations,
      selectedLocationId: locations.isNotEmpty ? locations.first.id : '',
      leaderboard: leaderboard,
      currentUserEntry: currentUser,
    );
  }

  void selectLocation(String locationId) {
    if (state.selectedLocationId == locationId) return;
    state = state.copyWith(selectedLocationId: locationId);
  }

  void toggleViewMode() {
    state = state.copyWith(isListView: !state.isListView);
  }

  void setViewMode({required bool isListView}) {
    state = state.copyWith(isListView: isListView);
  }

  void clearValidationResult() {
    state = state.copyWith(clearValidationResult: true);
  }

  EventValidationResult validateCode(String locationId, String code) {
    if (state.isValidating) {
      return const EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: 'Validasi sedang berjalan.',
      );
    }
    state = state.copyWith(isValidating: true);
    final result = _repository.validateCode(locationId, code);
    state = state.copyWith(
      locations: _repository.getLocations(),
      leaderboard: _repository.getLeaderboard(),
      currentUserEntry: _repository.getCurrentUserEntry(),
      lastValidationResult: result,
      isValidating: false,
    );
    return result;
  }

  EventValidationResult simulateQrScan(String locationId) {
    if (state.isValidating) {
      return const EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: 'Validasi sedang berjalan.',
      );
    }
    state = state.copyWith(isValidating: true);
    final result = _repository.simulateQrScan(locationId);
    state = state.copyWith(
      locations: _repository.getLocations(),
      leaderboard: _repository.getLeaderboard(),
      currentUserEntry: _repository.getCurrentUserEntry(),
      lastValidationResult: result,
      isValidating: false,
    );
    return result;
  }

  EventBonusClaimResult claimEventXpBonus() {
    final result = _repository.claimEventXpBonus();
    if (result.isSuccess) {
      state = state.copyWith(activeBabak: _repository.getActiveEvent());
    }
    return result;
  }

  EventParticipantRole getUserRole() => _repository.getUserRole();
}

final eventViewModelProvider =
    NotifierProvider<EventViewModel, EventState>(EventViewModel.new);
