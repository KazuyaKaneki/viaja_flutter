import 'dart:math' as math;

class HaversineDistanceCalculator {
  static const double earthRadiusMeters = 6371000.0;

  static double calculateDistanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final lat1Rad = _toRadians(lat1);
    final lat2Rad = _toRadians(lat2);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.asin(math.sqrt(a));

    return earthRadiusMeters * c;
  }

  static double calculateDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return calculateDistanceMeters(lat1, lon1, lat2, lon2) / 1000.0;
  }

  static String formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      final rounded = ((distanceInMeters / 10).round() * 10);
      return '$rounded m';
    } else {
      final km = distanceInMeters / 1000.0;
      return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
    }
  }

  static double _toRadians(double degrees) {
    return degrees * math.pi / 180.0;
  }
}
