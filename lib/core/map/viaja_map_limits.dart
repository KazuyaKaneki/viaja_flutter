import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';

/// Limits for the interactive maps. Without them the map can be zoomed out
/// until the world repeats side by side; every marker is then drawn twice
/// with the same key and Flutter throws "multiple children with key".
class ViajaMapLimits {
  ViajaMapLimits._();

  /// Zoom 4 still shows most of Indonesia on a phone, and one world copy is
  /// far wider than the screen.
  static const double minZoom = 4;

  /// Indonesia with a small margin; the map center cannot leave it.
  static final LatLngBounds indonesia = LatLngBounds(
    const LatLng(-11.5, 94.5),
    const LatLng(6.5, 141.5),
  );

  static final CameraConstraint cameraConstraint =
      CameraConstraint.containCenter(bounds: indonesia);

  /// Default start when GPS is unavailable or outside Indonesia: central
  /// Indonesia coordinates.
  static const LatLng defaultCenter = LatLng(
    DestinationCatalog.simulatedUserLatitude,
    DestinationCatalog.simulatedUserLongitude,
  );

  /// Start point for a map limited to [indonesia]: [point] when it is
  /// inside, else [fallback] (or [defaultCenter]). A map that starts outside
  /// the constraint (GPS abroad or far off) fails flutter_map's camera
  /// assertion on its next rebuild.
  static LatLng startCenter(LatLng point, {LatLng? fallback}) {
    if (indonesia.contains(point)) return point;
    return clampToIndonesia(fallback ?? defaultCenter);
  }

  /// [point] moved to the nearest spot inside [indonesia].
  static LatLng clampToIndonesia(LatLng point) {
    return LatLng(
      point.latitude.clamp(indonesia.south, indonesia.north),
      point.longitude.clamp(indonesia.west, indonesia.east),
    );
  }
}
