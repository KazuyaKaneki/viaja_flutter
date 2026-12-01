import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';

abstract class EventRepository {
  EventBabak getActiveEvent();
  List<EventLocation> getLocations();
  EventLocation? getLocationById(String id);
  List<EventLeaderboardEntry> getLeaderboard();
  EventLeaderboardEntry getCurrentUserEntry();
  EventValidationResult validateCode(String locationId, String code);
  EventValidationResult simulateQrScan(String locationId);
  EventParticipantRole getUserRole();
  EventBonusClaimResult claimEventXpBonus();
  EventDemoScenario get currentScenario;
  void applyScenario(EventDemoScenario scenario);
  void resetEvent();
  void setEventStatusForTesting(EventStatus status);
  void setLeaderboardForTesting(List<EventLeaderboardEntry> entries);
  DateTime get demoNow;
  void setDemoNow(DateTime date);
  int get destinationCount;
  void setDestinationCount(int count);
}

/// No event content until the server returns an event record.
class EmptyEventRepository implements EventRepository {
  const EmptyEventRepository();

  @override
  EventBabak getActiveEvent() => const EventBabak.empty();

  @override
  List<EventLocation> getLocations() => const [];

  @override
  EventLocation? getLocationById(String id) => null;

  @override
  List<EventLeaderboardEntry> getLeaderboard() => const [];

  @override
  EventLeaderboardEntry getCurrentUserEntry() => const EventLeaderboardEntry(
    rank: 0,
    name: '',
    initials: '',
    keysCount: 0,
    locationsCompleted: 0,
    totalLocations: 0,
  );

  @override
  EventValidationResult validateCode(String locationId, String code) =>
      const EventValidationResult(
        status: EventValidationStatus.eventEnded,
        message: 'Tidak ada event',
      );

  @override
  EventValidationResult simulateQrScan(String locationId) =>
      validateCode(locationId, '');

  @override
  EventParticipantRole getUserRole() => EventParticipantRole.nonParticipant;

  @override
  EventBonusClaimResult claimEventXpBonus() => const EventBonusClaimResult(
    isSuccess: false,
    message: 'Tidak ada event',
    role: EventParticipantRole.nonParticipant,
  );

  @override
  EventDemoScenario get currentScenario => EventDemoScenario.awal;

  @override
  void applyScenario(EventDemoScenario scenario) {}

  @override
  void resetEvent() {}

  @override
  void setEventStatusForTesting(EventStatus status) {}

  @override
  void setLeaderboardForTesting(List<EventLeaderboardEntry> entries) {}

  @override
  DateTime get demoNow => DateTime.now();

  @override
  void setDemoNow(DateTime date) {}

  @override
  int get destinationCount => 0;

  @override
  void setDestinationCount(int count) {}
}

class MockEventRepository implements EventRepository {
  EventBabak _activeEvent = const EventBabak(
    roundTitle: '',
    title: '',
    subtitle: '',
    periodText: '',
    totalParticipants: 0,
    grandPrize: EventPrizeInfo(
      title: '',
      subtitle: '',
      badgeText: '',
      countText: '',
    ),
    status: EventStatus.completed,
    coverAsset: '',
    rewardXp: 0,
    tagline: '',
    badgeRewardLabel: '',
  );
  List<EventLeaderboardEntry> _leaderboard = const [];
  EventDemoScenario _currentScenario = EventDemoScenario.awal;
  int _destinationCount = 0;
  DateTime _demoNow = DateTime.now();

  @override
  EventBabak getActiveEvent() => _activeEvent;

  @override
  List<EventLocation> getLocations() => const [];

  @override
  EventLocation? getLocationById(String id) => null;

  @override
  List<EventLeaderboardEntry> getLeaderboard() => List.unmodifiable(_leaderboard);

  @override
  EventLeaderboardEntry getCurrentUserEntry() {
    for (final entry in _leaderboard) {
      if (entry.isCurrentUser) return entry;
    }
    return const EventLeaderboardEntry(
      rank: 0,
      name: '',
      initials: '',
      keysCount: 0,
      locationsCompleted: 0,
      isCurrentUser: true,
      explorerOrder: 0,
    );
  }

  @override
  EventValidationResult validateCode(String locationId, String code) {
    return const EventValidationResult(
      status: EventValidationStatus.eventEnded,
      message: 'Tidak ada event aktif.',
    );
  }

  @override
  EventValidationResult simulateQrScan(String locationId) {
    return validateCode(locationId, '');
  }

  @override
  EventParticipantRole getUserRole() => EventParticipantRole.nonParticipant;

  @override
  EventBonusClaimResult claimEventXpBonus() {
    return const EventBonusClaimResult(
      isSuccess: false,
      message: 'Tidak ada event aktif.',
      role: EventParticipantRole.nonParticipant,
    );
  }

  @override
  EventDemoScenario get currentScenario => _currentScenario;

  @override
  void applyScenario(EventDemoScenario scenario) {
    _currentScenario = scenario;
  }

  @override
  void resetEvent() {}

  @override
  void setEventStatusForTesting(EventStatus status) {
    _activeEvent = _activeEvent.copyWith(status: status);
  }

  @override
  void setLeaderboardForTesting(List<EventLeaderboardEntry> entries) {
    _leaderboard = List.unmodifiable(entries);
  }

  @override
  DateTime get demoNow => _demoNow;

  @override
  void setDemoNow(DateTime date) {
    _demoNow = date;
  }

  @override
  int get destinationCount => _destinationCount;

  @override
  void setDestinationCount(int count) {
    _destinationCount = count;
  }
}
