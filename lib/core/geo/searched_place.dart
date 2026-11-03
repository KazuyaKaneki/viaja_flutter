import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';

/// Radius around a searched place, shared by Eksplorasi, Beranda and Hub Misi.
const double searchedPlaceRadiusKm = 50;

/// Id of the stand-in region while a place is searched.
const String searchedPlaceRegionId = 'search-place';

/// A place found by free-text search ("Tembalang"). While set it stands in
/// for the page's region. Each page owns its own provider of this notifier, so
/// a place picked on one page never changes another.
class SearchedPlaceNotifier extends Notifier<GeoPlace?> {
  @override
  GeoPlace? build() => null;

  void select(GeoPlace place) => state = place;

  void clear() => state = null;
}

/// Kilometres from [place] to the point ([latitude], [longitude]).
double kmFromPlace(GeoPlace place, double latitude, double longitude) =>
    HaversineDistanceCalculator.calculateDistanceMeters(
      place.latLng.latitude,
      place.latLng.longitude,
      latitude,
      longitude,
    ) /
    1000;

/// True when the point is within [searchedPlaceRadiusKm] of [place].
bool isNearPlace(GeoPlace place, double latitude, double longitude) =>
    kmFromPlace(place, latitude, longitude) <= searchedPlaceRadiusKm;
