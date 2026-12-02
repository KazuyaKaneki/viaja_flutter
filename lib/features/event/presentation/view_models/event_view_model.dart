import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/event/data/mappers/event_server_mapper.dart';
import 'package:viaja_app/features/event/data/repositories/event_repository.dart';
import 'package:viaja_app/features/event/data/repositories/event_remote_repository.dart';
import 'package:viaja_app/features/event/data/services/event_api_service.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';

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

  /// Server event id when the event comes from the server; null for the
  /// offline demo event.
  final String? serverEventId;
  final DateTime? serverStartsAt;
  final DateTime? serverEndsAt;
  final EventParticipantRole? serverRole;
  final bool serverJoined;

  /// Number of posts while their list is still secret (announced event).
  final int serverPostsCount;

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
    this.serverEventId,
    this.serverStartsAt,
    this.serverEndsAt,
    this.serverRole,
    this.serverJoined = false,
    this.serverPostsCount = 0,
  });

  bool get isServerBacked => serverEventId != null;

  /// Whether there is an event to show: the server's running event, or the
  /// offline demo event while sample content is allowed (debug builds).
  bool get hasEvent => isServerBacked || SampleData.enabled;

  /// Button state of the event. The offline demo event has no join step.
  EventJoinStatus get joinStatus {
    if (activeBabak.status == EventStatus.completed) {
      return EventJoinStatus.ended;
    }
    if (!isServerBacked) return EventJoinStatus.joined;
    final now = DateTime.now();
    if (serverEndsAt != null && now.isAfter(serverEndsAt!)) {
      return EventJoinStatus.ended;
    }
    if (serverStartsAt != null && now.isBefore(serverStartsAt!)) {
      return EventJoinStatus.notStarted;
    }
    return serverJoined ? EventJoinStatus.joined : EventJoinStatus.canJoin;
  }

  static const EventLocation _emptyLocation = EventLocation(
    id: '',
    name: '',
    region: '',
    hint: '',
    photoAsset: '',
    status: EventKeyStatus.locked,
    orderIndex: 0,
    totalLocations: 0,
  );

  EventLocation get selectedLocation {
    if (locations.isEmpty) return _emptyLocation;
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
  int get totalDestinations => locations.isNotEmpty
      ? locations.length
      : (serverPostsCount > 0 ? serverPostsCount : 3);
  int get userProgressPercentage =>
      ((userKeysCount / totalDestinations) * 100).round().clamp(0, 100);
  String get userProgressText => '$userKeysCount/$totalDestinations kunci';
  bool get hasFoundAllCodes => userKeysCount >= totalDestinations;
  DateTime get eventEndsAt =>
      serverEndsAt ?? DateTime(2026, 10, 24, 23, 59, 59);
  DateTime get eventStartsAt => serverStartsAt ?? DateTime(2026, 10, 10);

  /// Countdown to the start of an announced event.
  String get untilStartFormatted =>
      _span(eventStartsAt.difference(DateTime.now())) ?? 'Segera';

  String get remainingTimeFormatted {
    if (activeBabak.status == EventStatus.completed) {
      return 'Berakhir';
    }
    return _span(eventEndsAt.difference(referenceDate)) ?? 'Berakhir';
  }

  static String? _span(Duration diff) {
    if (diff.isNegative || diff.inSeconds <= 0) {
      return null;
    }
    final days = diff.inDays;
    final hours = diff.inHours.remainder(24);
    final minutes = diff.inMinutes.remainder(60);
    // Whole words: "1h" reads as one hour, not one day.
    if (days > 0) {
      return '$days hari $hours jam';
    } else if (hours > 0) {
      return '$hours jam $minutes mnt';
    } else {
      return '$minutes mnt';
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
    String? Function()? serverEventId,
    DateTime? Function()? serverStartsAt,
    DateTime? Function()? serverEndsAt,
    EventParticipantRole? Function()? serverRole,
    bool? serverJoined,
    int? serverPostsCount,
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
      serverEventId: serverEventId != null
          ? serverEventId()
          : this.serverEventId,
      serverStartsAt: serverStartsAt != null
          ? serverStartsAt()
          : this.serverStartsAt,
      serverEndsAt: serverEndsAt != null ? serverEndsAt() : this.serverEndsAt,
      serverRole: serverRole != null ? serverRole() : this.serverRole,
      serverJoined: serverJoined ?? this.serverJoined,
      serverPostsCount: serverPostsCount ?? this.serverPostsCount,
    );
  }
}

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return ref.watch(eventRemoteRepositoryProvider);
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

/// The event screens. Signed in, the running event, its checkpoints, the
/// leaderboard, key claims and the end bonus come from the server, which
/// also gives the XP. Signed out (or with no running event), the offline
/// demo event is shown and gives no XP.
class EventViewModel extends Notifier<EventState> {
  late EventRepository _repository;
  Timer? _startTimer;

  static const String mustJoinMessage =
      'Ikuti event dulu untuk mengklaim kode.';

  static const String networkErrorMessage =
      'Tidak dapat terhubung ke server. Coba lagi.';

  @override
  EventState build() {
    _repository = ref.read(eventRepositoryProvider);
    ref.onDispose(() => _startTimer?.cancel());
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasOnline = previous?.value?.hasAccessToken ?? false;
      final isOnline = next.value?.hasAccessToken ?? false;
      if (isOnline && !wasOnline) Future.microtask(refreshFromServer);
      if (!isOnline && wasOnline) state = _demoState();
    });
    if (_isOnline) Future.microtask(refreshFromServer);
    return _demoState();
  }

  EventState _demoState() {
    return EventState(
      activeBabak: _repository.getActiveEvent(),
      locations: const <EventLocation>[],
      selectedLocationId: '',
      leaderboard: const <EventLeaderboardEntry>[],
      currentUserEntry: _repository.getCurrentUserEntry(),
      activeScenario: _repository.currentScenario,
      referenceDate: _repository.demoNow,
    );
  }

  UserSession? get _session => ref.read(sessionProvider).value;

  bool get _isOnline {
    final session = _session;
    return session != null && session.isLoggedIn && session.hasAccessToken;
  }

  EventApiService get _api => ref.read(eventApiServiceProvider);

  String? _photoFor(int? destinationId) {
    if (destinationId == null) return null;
    final localId = ref
        .read(destinationDirectoryProvider)
        .localIdForServerId(destinationId);
    return localId == null ? null : DestinationCatalog.byId(localId)?.imagePath;
  }

  /// Loads the event to show from the server: the running event, else the
  /// next announced one, else the one that just ended and the user joined.
  /// Keeps the current event when offline.
  Future<void> refreshFromServer() async {
    if (!_isOnline) return;
    try {
      var json = await _api.getActiveEventJson();
      if (!ref.mounted) return;
      if (json == null) {
        final upcoming = await _api.getUpcomingEventJson();
        if (!ref.mounted) return;
        if (upcoming != null) {
          _applyUpcoming(upcoming);
          return;
        }
        final finished = await _api.getRecentFinishedEventJson();
        if (!ref.mounted) return;
        if (finished != null) {
          json = await _api.getEventDetail('${finished['id']}');
          if (!ref.mounted) return;
        }
      }
      if (json == null || json.isEmpty) {
        state = _demoState();
        return;
      }
      await _applyEventJson(json);
    } catch (_) {
      // Offline or server error: keep the current event.
    }
  }

  /// Announced event: no posts, clues or leaderboard until it starts.
  void _applyUpcoming(Map<String, dynamic> json) {
    final snapshot = EventServerMapper.snapshot(json, photoFor: _photoFor);
    state = state.copyWith(
      activeBabak: snapshot.babak,
      locations: const <EventLocation>[],
      selectedLocationId: '',
      leaderboard: const <EventLeaderboardEntry>[],
      currentUserEntry: EventServerMapper.currentUser(null, snapshot: snapshot),
      referenceDate: DateTime.now(),
      serverEventId: () => snapshot.eventId,
      serverStartsAt: () => snapshot.startsAt,
      serverEndsAt: () => snapshot.endsAt,
      serverRole: () => snapshot.role,
      serverJoined: snapshot.isJoined,
      serverPostsCount: snapshot.postsCount,
      clearError: true,
    );
    _scheduleStartRefresh(snapshot.startsAt);
  }

  /// When the start time passes while the app is open, reload so the button
  /// turns from "Segera dimulai" into "Ikuti Event".
  void _scheduleStartRefresh(DateTime startsAt) {
    _startTimer?.cancel();
    final wait = startsAt.difference(DateTime.now());
    if (wait.isNegative) return;
    _startTimer = Timer(wait + const Duration(seconds: 1), () {
      if (ref.mounted) refreshFromServer();
    });
  }

  Future<void> _applyEventJson(Map<String, dynamic> json) async {
    final snapshot = EventServerMapper.snapshot(json, photoFor: _photoFor);
    final board = await _api.getEventLeaderboardRaw(snapshot.eventId);
    if (!ref.mounted) return;
    final boardJson = board is Map<String, dynamic> && board['data'] is Map
        ? board['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final total = snapshot.locations.length;
    final myRank = boardJson['my_rank'] is Map<String, dynamic>
        ? boardJson['my_rank'] as Map<String, dynamic>
        : null;
    final current = EventServerMapper.currentUser(myRank, snapshot: snapshot);
    final leaderboard = [
      for (final entry in EventServerMapper.leaderboard(
        boardJson,
        myUserId: _session?.userId,
        totalLocations: total,
      ))
        entry.isCurrentUser ? current : entry,
    ];
    final keepSelection = snapshot.locations.any(
      (l) => l.id == state.selectedLocationId,
    );
    state = state.copyWith(
      activeBabak: snapshot.babak,
      locations: snapshot.locations,
      selectedLocationId: keepSelection
          ? state.selectedLocationId
          : (snapshot.locations.isNotEmpty ? snapshot.locations.first.id : ''),
      leaderboard: leaderboard,
      currentUserEntry: current,
      referenceDate: DateTime.now(),
      serverEventId: () => snapshot.eventId,
      serverStartsAt: () => snapshot.startsAt,
      serverEndsAt: () => snapshot.endsAt,
      serverRole: () => snapshot.role,
      serverJoined: snapshot.isJoined,
      serverPostsCount: 0,
      clearError: true,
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

  /// Debug demo: switches to the offline demo event in a given stage.
  void applyScenario(EventDemoScenario scenario) {
    _repository.applyScenario(scenario);
    ref.read(eventDemoScenarioProvider.notifier).setScenario(scenario);
    ref.read(userProgressProvider.notifier).applyScenario(scenario);
    state = _demoState().copyWith(isListView: state.isListView);
  }

  void resetEvent() {
    _repository.resetEvent();
    ref
        .read(eventDemoScenarioProvider.notifier)
        .setScenario(EventDemoScenario.awal);
    ref.read(userProgressProvider.notifier).reset();
    state = _demoState().copyWith(isListView: state.isListView);
  }

  int get destinationCount => state.isServerBacked
      ? state.locations.length
      : _repository.destinationCount;

  void setDestinationCount(int count) {
    _repository.setDestinationCount(count);
    final demo = _demoState();
    state = demo.copyWith(
      isListView: state.isListView,
      selectedLocationId:
          demo.locations.any((l) => l.id == state.selectedLocationId)
          ? state.selectedLocationId
          : null,
    );
  }

  EventDemoScenario get currentScenario => _repository.currentScenario;

  static const EventValidationResult _busy = EventValidationResult(
    status: EventValidationStatus.invalidCode,
    message: 'Validasi sedang berjalan.',
  );

  static const EventValidationResult _mustJoin = EventValidationResult(
    status: EventValidationStatus.invalidCode,
    message: mustJoinMessage,
  );

  /// Joins the running server event. Returns null on success, otherwise the
  /// message to show.
  Future<String?> joinEvent() async {
    final eventId = state.serverEventId;
    if (eventId == null) return 'Tidak ada event yang bisa diikuti.';
    try {
      await _api.joinEvent(eventId);
      if (!ref.mounted) return null;
      state = state.copyWith(serverJoined: true);
      await refreshFromServer();
      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return networkErrorMessage;
    }
  }

  /// Offline demo claim (no XP). Use [claimKey] for the real flow.
  EventValidationResult validateCode(String locationId, String code) {
    if (state.isValidating) return _busy;
    return _applyDemoResult(_repository.validateCode(locationId, code));
  }

  /// Debug demo: claims a demo checkpoint without scanning.
  EventValidationResult simulateQrScan(String locationId) {
    if (state.isValidating) return _busy;
    if (state.isServerBacked) {
      return const EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: 'Simulasi QR hanya tersedia untuk event demo.',
      );
    }
    return _applyDemoResult(_repository.simulateQrScan(locationId));
  }

  EventValidationResult _applyDemoResult(EventValidationResult result) {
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

  /// Claims a checkpoint key. For the server event the current position is
  /// sent with the code; the server checks both and gives the XP.
  Future<EventValidationResult> claimKey(String locationId, String code) async {
    if (!state.isServerBacked) return validateCode(locationId, code);
    if (state.isValidating) return _busy;
    if (state.joinStatus == EventJoinStatus.canJoin) return _mustJoin;
    if (state.joinStatus == EventJoinStatus.notStarted) {
      return EventValidationResult(
        status: EventValidationStatus.eventEnded,
        message: 'Event belum dimulai (${state.untilStartFormatted}).',
      );
    }
    if (state.joinStatus == EventJoinStatus.ended) {
      return const EventValidationResult(
        status: EventValidationStatus.eventEnded,
        message: 'Periode event telah berakhir.',
      );
    }
    state = state.copyWith(isValidating: true);

    EventValidationResult result;
    try {
      final location = ref.read(userLocationProvider.notifier);
      final fix = await location.refreshFix();
      if (!ref.mounted) return _busy;
      final issue = ref.read(userLocationProvider).checkInIssue(DateTime.now());
      if (issue != null || fix == null) {
        result = EventValidationResult(
          status: EventValidationStatus.outOfRange,
          message: (issue ?? CheckInLocationIssue.waitingForFix).message,
        );
      } else {
        final json = await _api.validateKey(
          locationId: locationId,
          code: code,
          latitude: fix.latitude,
          longitude: fix.longitude,
          accuracyMeters:
              fix.accuracyMeters ?? UserLocationState.demoAccuracyMeters,
          isMocked: fix.isMocked,
        );
        result = EventServerMapper.validation(json);
      }
    } on ApiException catch (error) {
      final lower = error.message.toLowerCase();
      final status = lower.contains('sudah') || lower.contains('klaim') || lower.contains('already')
          ? EventValidationStatus.alreadyClaimed
          : lower.contains('berakhir') || lower.contains('belum dimulai') || lower.contains('selesai')
          ? EventValidationStatus.eventEnded
          : lower.contains('radius') || lower.contains('jarak') || lower.contains('lokasi')
          ? EventValidationStatus.outOfRange
          : EventValidationStatus.invalidCode;
      result = EventValidationResult(
        status: status,
        message: error.message,
      );
    } catch (_) {
      result = const EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: networkErrorMessage,
      );
    }
    if (!ref.mounted) return result;
    state = state.copyWith(isValidating: false, lastValidationResult: result);
    if (result.isSuccess) {
      await refreshFromServer();
      if (ref.mounted) {
        await ref.read(accountSyncProvider.notifier).refreshXpStats();
      }
    }
    return result;
  }

  /// End-of-event bonus. The server decides the role and the XP.
  Future<EventBonusClaimResult> claimBonus() async {
    final eventId = state.serverEventId;
    if (eventId == null) return claimEventXpBonus();
    try {
      final result = EventServerMapper.bonus(await _api.claimBonus(eventId));
      if (!ref.mounted) return result;
      await refreshFromServer();
      if (result.isSuccess && ref.mounted) {
        await ref.read(accountSyncProvider.notifier).refreshXpStats();
      }
      return result;
    } on ApiException catch (error) {
      return EventBonusClaimResult(
        isSuccess: false,
        message: error.message,
        role: getUserRole(),
      );
    } catch (_) {
      return EventBonusClaimResult(
        isSuccess: false,
        message: networkErrorMessage,
        role: getUserRole(),
      );
    }
  }

  /// Offline demo bonus (no XP is added).
  EventBonusClaimResult claimEventXpBonus() {
    final result = _repository.claimEventXpBonus();
    if (result.isSuccess) {
      state = state.copyWith(activeBabak: _repository.getActiveEvent());
    }
    return result;
  }

  EventParticipantRole getUserRole() =>
      state.serverRole ?? _repository.getUserRole();
}

final eventViewModelProvider = NotifierProvider<EventViewModel, EventState>(
  EventViewModel.new,
);
