import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';

/// A registered destination that matches the typed text (data the app
/// already has), shown above the free-text places.
class LocalSearchHit {
  final String id;
  final String title;
  final String subtitle;
  final LatLng latLng;

  const LocalSearchHit({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.latLng,
  });
}

/// One row of the combined result list: a registered destination or a place.
sealed class LocationSearchEntry {
  const LocationSearchEntry();
}

class LocalDestinationEntry extends LocationSearchEntry {
  final LocalSearchHit hit;
  const LocalDestinationEntry(this.hit);
}

class PlaceEntry extends LocationSearchEntry {
  final GeoPlace place;
  const PlaceEntry(this.place);
}

/// Registered destinations first, then places; a place at the same spot and
/// with the same name as a destination is dropped as a duplicate.
List<LocationSearchEntry> mergeLocationResults(
  List<LocalSearchHit> local,
  List<GeoPlace> places,
) {
  bool sameAsLocal(GeoPlace place) => local.any(
    (hit) =>
        hit.title.toLowerCase() == place.name.toLowerCase() &&
        (hit.latLng.latitude - place.latLng.latitude).abs() < 0.001 &&
        (hit.latLng.longitude - place.latLng.longitude).abs() < 0.001,
  );
  return [
    for (final hit in local) LocalDestinationEntry(hit),
    for (final place in places)
      if (!sameAsLocal(place)) PlaceEntry(place),
  ];
}
