import 'package:latlong2/latlong.dart';

enum LocationSource { gps, lastKnown, demo, fallback }

enum LocationAccess {
  unknown,
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  unsupported,
}

class LocationFix {
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final bool isMocked;
  final DateTime timestamp;
  final LocationSource source;

  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.source,
    this.accuracyMeters,
    this.isMocked = false,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  bool get isLive => source == LocationSource.gps;

  LocationFix copyWith({LocationSource? source}) {
    return LocationFix(
      latitude: latitude,
      longitude: longitude,
      timestamp: timestamp,
      source: source ?? this.source,
      accuracyMeters: accuracyMeters,
      isMocked: isMocked,
    );
  }
}
