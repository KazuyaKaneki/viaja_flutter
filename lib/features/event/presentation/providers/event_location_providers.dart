import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';

class EventStopProximity {
  final EventLocation location;
  final double? distanceMeters;

  const EventStopProximity({required this.location, this.distanceMeters});

  bool get isInRange =>
      distanceMeters != null && distanceMeters! <= location.radiusMeters;

  bool get isClaimed => location.isClaimed;

  bool get canScan => isInRange && !isClaimed;

  String get distanceLabel {
    final meters = distanceMeters;
    if (meters == null) return 'Lokasi belum tersedia';
    return AppNumberFormatter.formatDistanceKm(meters / 1000);
  }

  String get rangeLabel {
    if (isClaimed) return 'Kode ditemukan';
    if (isInRange) return 'Di lokasi · siap pindai';
    return '$distanceLabel lagi';
  }
}

class EventSimulatedPositionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// Debug demo: stands next to an event checkpoint. The demo GPS position
  /// moves too, so a server key claim sees the player at the checkpoint.
  void standAt(String? locationId) {
    if (!kDebugMode) return;
    state = locationId;
    final location = ref.read(userLocationProvider.notifier);
    final match = ref
        .read(eventViewModelProvider)
        .locations
        .where((loc) => loc.id == locationId && loc.hasCoordinates);
    if (match.isEmpty) {
      location.clearSimulation();
      return;
    }
    location.simulateAt(
      match.first.latitude + standOffsetDegrees,
      match.first.longitude + standOffsetDegrees,
    );
  }

  /// About 20 m from the checkpoint, inside every checkpoint radius.
  static const double standOffsetDegrees = 0.00012;
}

final eventSimulatedPositionProvider =
    NotifierProvider<EventSimulatedPositionNotifier, String?>(
      EventSimulatedPositionNotifier.new,
    );

final eventUserLocationProvider = Provider<LatLng>((ref) {
  final simulatedId = ref.watch(eventSimulatedPositionProvider);
  if (simulatedId != null) {
    final locations = ref.watch(
      eventViewModelProvider.select((state) => state.locations),
    );
    final match = locations.where((loc) => loc.id == simulatedId);
    if (match.isNotEmpty && match.first.hasCoordinates) {
      final loc = match.first;
      return LatLng(
        loc.latitude + EventSimulatedPositionNotifier.standOffsetDegrees,
        loc.longitude + EventSimulatedPositionNotifier.standOffsetDegrees,
      );
    }
  }
  return ref.watch(explorationUserLocationProvider);
});

double? eventDistanceMeters(LatLng user, EventLocation location) {
  if (!location.hasCoordinates) return null;
  return HaversineDistanceCalculator.calculateDistanceMeters(
    user.latitude,
    user.longitude,
    location.latitude,
    location.longitude,
  );
}

final eventStopsProximityProvider = Provider<List<EventStopProximity>>((ref) {
  // A finished server event only offers its results, no pins to visit.
  final finished = ref.watch(
    eventViewModelProvider.select(
      (state) =>
          state.isServerBacked && state.joinStatus == EventJoinStatus.ended,
    ),
  );
  final locations = finished
      ? const <EventLocation>[]
      : ref.watch(eventViewModelProvider.select((state) => state.locations));
  final user = ref.watch(eventUserLocationProvider);
  final sorted = List<EventLocation>.of(locations)
    ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  return [
    for (final loc in sorted)
      EventStopProximity(
        location: loc,
        distanceMeters: eventDistanceMeters(user, loc),
      ),
  ];
});

final eventScannableStopProvider = Provider<EventStopProximity?>((ref) {
  final stops = ref.watch(eventStopsProximityProvider);
  final ready = stops.where((stop) => stop.canScan);
  return ready.isEmpty ? null : ready.first;
});

final eventNextPendingStopProvider = Provider<EventStopProximity?>((ref) {
  final pending =
      ref
          .watch(eventStopsProximityProvider)
          .where((stop) => !stop.isClaimed)
          .toList()
        ..sort(
          (a, b) => (a.distanceMeters ?? double.infinity).compareTo(
            b.distanceMeters ?? double.infinity,
          ),
        );
  return pending.isEmpty ? null : pending.first;
});

EventStopProximity? eventStopById(List<EventStopProximity> stops, String id) {
  final match = stops.where((stop) => stop.location.id == id);
  return match.isEmpty ? null : match.first;
}
