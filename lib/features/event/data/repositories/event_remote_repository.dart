import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/event/data/repositories/event_repository.dart';
import 'package:viaja_app/features/event/data/services/event_api_service.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';

class EventRemoteRepository implements EventRepository {
  final EventApiService _apiService;
  final EventRepository _fallback;

  late EventBabak _cachedActiveEvent;
  late List<EventLocation> _cachedLocations;
  late List<EventLeaderboardEntry> _cachedLeaderboard;
  late EventLeaderboardEntry _cachedCurrentUserEntry;

  EventRemoteRepository(this._apiService, {EventRepository? fallback})
    : _fallback = fallback ?? const EmptyEventRepository() {
    _cachedActiveEvent = _fallback.getActiveEvent();
    _cachedLocations = List.of(_fallback.getLocations());
    _cachedLeaderboard = List.of(_fallback.getLeaderboard());
    _cachedCurrentUserEntry = _fallback.getCurrentUserEntry();
  }

  @override
  EventBabak getActiveEvent() => _cachedActiveEvent;

  @override
  List<EventLocation> getLocations() => List.unmodifiable(_cachedLocations);

  @override
  EventLocation? getLocationById(String id) {
    try {
      return _cachedLocations.firstWhere((loc) => loc.id == id);
    } catch (_) {
      return _fallback.getLocationById(id);
    }
  }

  @override
  List<EventLeaderboardEntry> getLeaderboard() =>
      List.unmodifiable(_cachedLeaderboard);

  @override
  EventLeaderboardEntry getCurrentUserEntry() => _cachedCurrentUserEntry;

  @override
  EventValidationResult validateCode(String locationId, String code) {
    final result = _fallback.validateCode(locationId, code);
    if (result.status == EventValidationStatus.success) {
      _applyClaimToLocalCache(locationId: locationId);
    }
    return result;
  }

  @override
  EventValidationResult simulateQrScan(String locationId) {
    final result = _fallback.simulateQrScan(locationId);
    if (result.status == EventValidationStatus.success) {
      _applyClaimToLocalCache(locationId: locationId);
    }
    return result;
  }

  @override
  EventParticipantRole getUserRole() => _fallback.getUserRole();

  @override
  EventBonusClaimResult claimEventXpBonus() => _fallback.claimEventXpBonus();

  @override
  EventDemoScenario get currentScenario => _fallback.currentScenario;

  @override
  void applyScenario(EventDemoScenario scenario) {
    _fallback.applyScenario(scenario);
    _cachedActiveEvent = _fallback.getActiveEvent();
    _cachedLocations = List.of(_fallback.getLocations());
    _cachedLeaderboard = List.of(_fallback.getLeaderboard());
    _cachedCurrentUserEntry = _fallback.getCurrentUserEntry();
  }

  @override
  void resetEvent() {
    _fallback.resetEvent();
    _cachedActiveEvent = _fallback.getActiveEvent();
    _cachedLocations = List.of(_fallback.getLocations());
    _cachedLeaderboard = List.of(_fallback.getLeaderboard());
    _cachedCurrentUserEntry = _fallback.getCurrentUserEntry();
  }

  @override
  void setEventStatusForTesting(EventStatus status) {
    _fallback.setEventStatusForTesting(status);
    _cachedActiveEvent = _cachedActiveEvent.copyWith(status: status);
  }

  @override
  void setLeaderboardForTesting(List<EventLeaderboardEntry> entries) {
    _fallback.setLeaderboardForTesting(entries);
    _cachedLeaderboard = List.of(entries);
  }

  @override
  DateTime get demoNow => _fallback.demoNow;

  @override
  void setDemoNow(DateTime date) {
    _fallback.setDemoNow(date);
  }

  @override
  int get destinationCount => _fallback.destinationCount;

  @override
  void setDestinationCount(int count) {
    _fallback.setDestinationCount(count);
  }

  Future<EventBabak> fetchActiveEvent() async {
    try {
      final event = await _apiService.getActiveEvent();
      _cachedActiveEvent = event;
      return event;
    } catch (_) {
      return getActiveEvent();
    }
  }

  Future<List<EventLeaderboardEntry>> fetchLeaderboard({
    String? eventId,
    int limit = 50,
  }) async {
    try {
      final res = eventId != null
          ? await _apiService.getEventLeaderboard(eventId, limit: limit)
          : await _apiService.getActiveEventLeaderboard(limit: limit);
      if (res.leaderboard.isNotEmpty) {
        _cachedLeaderboard = res.leaderboard;
      }
      if (res.myRank != null) {
        _cachedCurrentUserEntry = res.myRank!;
      }
      return getLeaderboard();
    } catch (_) {
      return getLeaderboard();
    }
  }

  Future<Map<String, dynamic>> fetchEventDetail(String eventId) async {
    try {
      return await _apiService.getEventDetail(eventId);
    } catch (_) {
      return <String, dynamic>{
        'id': eventId,
        'title': _cachedActiveEvent.title,
        'is_active': _cachedActiveEvent.status == EventStatus.active,
      };
    }
  }

  Future<EventValidationResult> submitCode({
    required String code,
    String? eventId,
    String? locationId,
  }) async {
    try {
      final targetEventId = eventId ?? '1';
      final res = await _apiService.collectCheckpointCode(targetEventId, code);
      _applyClaimToLocalCache(
        locationId: locationId,
        destinationName: res.destinationName,
      );
      return EventValidationResult(
        status: EventValidationStatus.success,
        message: 'Berhasil mengklaim checkpoint event!',
        keysAwarded: 1,
        locationName: res.destinationName.isNotEmpty
            ? res.destinationName
            : null,
      );
    } on ApiException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('sudah pernah') || msg.contains('already')) {
        return EventValidationResult(
          status: EventValidationStatus.alreadyClaimed,
          message: e.message,
        );
      }
      if (msg.contains('berakhir') ||
          msg.contains('ended') ||
          msg.contains('tidak aktif')) {
        return EventValidationResult(
          status: EventValidationStatus.eventEnded,
          message: e.message,
        );
      }
      if (msg.contains('lokasi') ||
          msg.contains('jarak') ||
          msg.contains('range')) {
        return EventValidationResult(
          status: EventValidationStatus.outOfRange,
          message: e.message,
        );
      }
      return EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: e.message,
      );
    } catch (_) {
      return _fallback.validateCode(locationId ?? '', code);
    }
  }

  void _applyClaimToLocalCache({String? locationId, String? destinationName}) {
    int targetIndex = -1;
    if (locationId != null && locationId.isNotEmpty) {
      targetIndex = _cachedLocations.indexWhere((l) => l.id == locationId);
    }
    if (targetIndex == -1 &&
        destinationName != null &&
        destinationName.isNotEmpty) {
      targetIndex = _cachedLocations.indexWhere(
        (l) => l.name.toLowerCase().contains(destinationName.toLowerCase()),
      );
    }
    if (targetIndex == -1) {
      targetIndex = _cachedLocations.indexWhere(
        (l) => l.status == EventKeyStatus.available,
      );
    }

    if (targetIndex != -1) {
      final loc = _cachedLocations[targetIndex];
      _cachedLocations[targetIndex] = loc.copyWith(
        status: EventKeyStatus.claimed,
      );
    }

    final currentTimes = List<DateTime>.from(
      _cachedCurrentUserEntry.claimedKeyTimes,
    )..add(DateTime.now());
    final newKeys = currentTimes.length;
    _cachedCurrentUserEntry = _cachedCurrentUserEntry.copyWith(
      keysCount: newKeys,
      locationsCompleted: newKeys,
      claimedKeyTimes: currentTimes,
    );

    final userIdx = _cachedLeaderboard.indexWhere((e) => e.isCurrentUser);
    if (userIdx != -1) {
      _cachedLeaderboard[userIdx] = _cachedCurrentUserEntry;
    }
  }
}

final eventRemoteRepositoryProvider = Provider<EventRemoteRepository>((ref) {
  final apiService = ref.watch(eventApiServiceProvider);
  return EventRemoteRepository(apiService);
});
