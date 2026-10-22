import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/event/data/repositories/event_repository.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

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
  final EventDemoScenario activeScenario;
  final DateTime referenceDate;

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
    this.activeScenario = EventDemoScenario.awal,
    required this.referenceDate,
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

  int get userKeysCount => currentUserEntry.keysCount;
  int get totalDestinations => locations.isEmpty ? 3 : locations.length;
  int get userProgressPercentage =>
      ((userKeysCount / totalDestinations) * 100).round().clamp(0, 100);
  String get userProgressText => '$userKeysCount/$totalDestinations kunci';
  bool get hasFoundAllCodes => userKeysCount >= totalDestinations;
  DateTime get eventEndsAt => DateTime(2026, 10, 24, 23, 59, 59);
  DateTime get eventStartsAt => DateTime(2026, 10, 10);

  String get remainingTimeFormatted {
    if (activeBabak.status == EventStatus.completed) {
      return 'Berakhir';
    }
    final diff = eventEndsAt.difference(referenceDate);
    if (diff.isNegative || diff.inSeconds <= 0) {
      return 'Berakhir';
    }
    final days = diff.inDays;
    final hours = diff.inHours.remainder(24);
    final minutes = diff.inMinutes.remainder(60);
    if (days > 0) {
      return '${days}h ${hours}j';
    } else if (hours > 0) {
      return '${hours}j ${minutes}m';
    } else {
      return '${minutes}m';
    }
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
    EventDemoScenario? activeScenario,
    DateTime? referenceDate,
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
      activeScenario: activeScenario ?? this.activeScenario,
      referenceDate: referenceDate ?? this.referenceDate,
    );
  }
}

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return MockEventRepository();
});

class EventDemoScenarioNotifier extends Notifier<EventDemoScenario> {
  @override
  EventDemoScenario build() => EventDemoScenario.awal;

  void setScenario(EventDemoScenario scenario) {
    state = scenario;
  }
}

final eventDemoScenarioProvider =
    NotifierProvider<EventDemoScenarioNotifier, EventDemoScenario>(
      EventDemoScenarioNotifier.new,
    );

class EventViewModel extends Notifier<EventState> {
  late EventRepository _repository;

  @override
  EventState build() {
    _repository = ref.read(eventRepositoryProvider);
    final active = _repository.getActiveEvent();
    final locations = _repository.getLocations();
    final leaderboard = _repository.getLeaderboard();
    final currentUser = _repository.getCurrentUserEntry();
    final scenario = _repository.currentScenario;

    return EventState(
      activeBabak: active,
      locations: locations,
      selectedLocationId: locations.isNotEmpty ? locations.first.id : '',
      leaderboard: leaderboard,
      currentUserEntry: currentUser,
      activeScenario: scenario,
      referenceDate: _repository.demoNow,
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

  void applyScenario(EventDemoScenario scenario) {
    _repository.applyScenario(scenario);
    ref.read(eventDemoScenarioProvider.notifier).setScenario(scenario);
    ref.read(userProgressProvider.notifier).applyScenario(scenario);
    state = state.copyWith(
      activeBabak: _repository.getActiveEvent(),
      locations: _repository.getLocations(),
      leaderboard: _repository.getLeaderboard(),
      currentUserEntry: _repository.getCurrentUserEntry(),
      activeScenario: scenario,
      referenceDate: _repository.demoNow,
      clearValidationResult: true,
      isValidating: false,
    );
  }

  void resetEvent() {
    _repository.resetEvent();
    ref
        .read(eventDemoScenarioProvider.notifier)
        .setScenario(EventDemoScenario.awal);
    ref.read(userProgressProvider.notifier).reset();
    state = state.copyWith(
      activeBabak: _repository.getActiveEvent(),
      locations: _repository.getLocations(),
      leaderboard: _repository.getLeaderboard(),
      currentUserEntry: _repository.getCurrentUserEntry(),
      activeScenario: EventDemoScenario.awal,
      referenceDate: _repository.demoNow,
      clearValidationResult: true,
      isValidating: false,
    );
  }

  int get destinationCount => _repository.destinationCount;

  void setDestinationCount(int count) {
    _repository.setDestinationCount(count);
    final locations = _repository.getLocations();
    state = state.copyWith(
      activeBabak: _repository.getActiveEvent(),
      locations: locations,
      selectedLocationId: locations.any((l) => l.id == state.selectedLocationId)
          ? state.selectedLocationId
          : (locations.isNotEmpty ? locations.first.id : ''),
      leaderboard: _repository.getLeaderboard(),
      currentUserEntry: _repository.getCurrentUserEntry(),
      clearValidationResult: true,
    );
  }

  EventDemoScenario get currentScenario => _repository.currentScenario;

  EventValidationResult validateCode(String locationId, String code) {
    if (state.isValidating) {
      return const EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: 'Validasi sedang berjalan.',
      );
    }
    state = state.copyWith(isValidating: true);
    final result = _repository.validateCode(locationId, code);
    if (result.status == EventValidationStatus.success) {
      ref.read(userProgressProvider.notifier).addXp(xpPerKey);
    }
    state = state.copyWith(
      activeBabak: _repository.getActiveEvent(),
      locations: _repository.getLocations(),
      leaderboard: _repository.getLeaderboard(),
      currentUserEntry: _repository.getCurrentUserEntry(),
      lastValidationResult: result,
      referenceDate: _repository.demoNow,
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
    if (result.status == EventValidationStatus.success) {
      ref.read(userProgressProvider.notifier).addXp(xpPerKey);
    }
    state = state.copyWith(
      activeBabak: _repository.getActiveEvent(),
      locations: _repository.getLocations(),
      leaderboard: _repository.getLeaderboard(),
      currentUserEntry: _repository.getCurrentUserEntry(),
      lastValidationResult: result,
      referenceDate: _repository.demoNow,
      isValidating: false,
    );
    return result;
  }

  EventBonusClaimResult claimEventXpBonus() {
    final result = _repository.claimEventXpBonus();
    if (result.isSuccess) {
      if (result.xpAwarded > 0) {
        ref.read(userProgressProvider.notifier).addXp(result.xpAwarded);
      }
      state = state.copyWith(activeBabak: _repository.getActiveEvent());
    }
    return result;
  }

  EventParticipantRole getUserRole() => _repository.getUserRole();
}

final eventViewModelProvider = NotifierProvider<EventViewModel, EventState>(
  EventViewModel.new,
);
