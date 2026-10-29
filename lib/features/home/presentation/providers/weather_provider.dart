import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/home/data/repositories/weather_repository.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';

/// What the weather card has to show.
sealed class WeatherViewState {
  const WeatherViewState();
}

/// No GPS fix and no last known position: no weather to look up.
class WeatherNeedsLocation extends WeatherViewState {
  const WeatherNeedsLocation();
}

class WeatherReady extends WeatherViewState {
  final WeatherSnapshot snapshot;

  /// True when the server could not be reached and an older snapshot is shown.
  final bool isStale;

  const WeatherReady(this.snapshot, {this.isStale = false});
}

/// The lookup failed and nothing older is cached.
class WeatherUnavailable extends WeatherViewState {
  const WeatherUnavailable();
}

/// Snapshots reused for [maxAge] within [maxDistanceMeters] of where they
/// were fetched, so moving around or rebuilding Home does not hit the API.
class WeatherCache {
  static const Duration maxAge = Duration(minutes: 30);
  static const double maxDistanceMeters = 5000;

  LatLng? _position;
  WeatherSnapshot? _snapshot;

  WeatherSnapshot? get latest => _snapshot;

  WeatherSnapshot? freshFor(LatLng position, DateTime now) {
    final snapshot = _snapshot;
    final cachedAt = _position;
    if (snapshot == null || cachedAt == null) return null;
    if (now.difference(snapshot.fetchedAt) > maxAge) return null;
    final meters = HaversineDistanceCalculator.calculateDistanceMeters(
      position.latitude,
      position.longitude,
      cachedAt.latitude,
      cachedAt.longitude,
    );
    return meters <= maxDistanceMeters ? snapshot : null;
  }

  void put(LatLng position, WeatherSnapshot snapshot) {
    _position = position;
    _snapshot = snapshot;
  }
}

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepository(now: ref.watch(homeClockProvider)),
);

final weatherCacheProvider = Provider<WeatherCache>((ref) => WeatherCache());

/// Where to look the weather up: the GPS fix or last known position (or the
/// debug demo position). Null while there is none, instead of a made-up spot.
final weatherPositionProvider = Provider<LatLng?>((ref) {
  return ref.watch(
    userLocationProvider.select((state) {
      final fix = state.demoFix ?? state.fix;
      return fix == null ? null : roundToCoarseGrid(fix.latLng);
    }),
  );
});

final weatherProvider = FutureProvider.autoDispose<WeatherViewState>((
  ref,
) async {
  final position = ref.watch(weatherPositionProvider);
  if (position == null) return const WeatherNeedsLocation();
  final cache = ref.watch(weatherCacheProvider);
  final now = ref.read(homeClockProvider)();
  final fresh = cache.freshFor(position, now);
  if (fresh != null) return WeatherReady(fresh);
  try {
    final snapshot = await ref.read(weatherRepositoryProvider).fetch(position);
    cache.put(position, snapshot);
    return WeatherReady(snapshot);
  } catch (_) {
    final older = cache.latest;
    return older == null
        ? const WeatherUnavailable()
        : WeatherReady(older, isStale: true);
  }
});

/// Regions further than this from the user are not named on the card.
const double weatherPlaceMaxMeters = 150000;

/// City of the nearest Viaja region, or "Sekitarmu" when none is close.
final weatherPlaceLabelProvider = Provider<String>((ref) {
  final position = ref.watch(weatherPositionProvider);
  if (position == null) return 'Sekitarmu';
  final regions = ref.watch(explorationRegionListProvider);
  final region = ExplorationRegions.nearest(regions, position);
  if (region == null) return 'Sekitarmu';
  final meters = HaversineDistanceCalculator.calculateDistanceMeters(
    position.latitude,
    position.longitude,
    region.latitude,
    region.longitude,
  );
  return meters <= weatherPlaceMaxMeters ? region.city : 'Sekitarmu';
});
