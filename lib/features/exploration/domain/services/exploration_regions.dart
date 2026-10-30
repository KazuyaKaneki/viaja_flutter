import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

/// An Exploration region: the destinations of one city, with their center.
class ExplorationRegion {
  final String id;
  final String city;
  final String province;
  final double latitude;
  final double longitude;
  final int destinationCount;

  const ExplorationRegion({
    required this.id,
    required this.city,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.destinationCount,
  });

  String get name => province.isEmpty ? city : '$city, $province';

  LatLng get center => LatLng(latitude, longitude);

  RegionItem toItem() => RegionItem(
    id: id,
    name: name,
    shortName: city,
    missionCount: destinationCount,
  );
}

/// Builds regions from a destination's region label (server city and
/// province) or else its address, such as "Kab. Magelang, Jawa Tengah"
/// (city "Magelang", province "Jawa Tengah").
class ExplorationRegions {
  ExplorationRegions._();

  static final RegExp _cityPrefix = RegExp(
    r'^(kab\.?|kabupaten|kota|kec\.?|kecamatan)\s+',
    caseSensitive: false,
  );

  static (String, String) _cityAndProvince(String address) {
    final parts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return ('Lainnya', '');
    final city = parts.first.replaceFirst(_cityPrefix, '').trim();
    final province = parts.length > 1 ? parts.last : '';
    return (city.isEmpty ? parts.first : city, province);
  }

  static String idFor(String city) => city
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  static (String, String) _labelOf(ExplorationDestination destination) =>
      _cityAndProvince(destination.regionLabel ?? destination.address);

  /// Region id of a destination.
  static String regionIdOf(ExplorationDestination destination) =>
      idFor(_labelOf(destination).$1);

  /// Regions with at least one destination, the biggest first.
  static List<ExplorationRegion> build(
    List<ExplorationDestination> destinations,
  ) {
    final groups = <String, List<ExplorationDestination>>{};
    final labels = <String, (String, String)>{};
    for (final destination in destinations) {
      final label = _labelOf(destination);
      final id = idFor(label.$1);
      groups.putIfAbsent(id, () => []).add(destination);
      final known = labels[id];
      // Prefer a label that names the province.
      if (known == null || (known.$2.isEmpty && label.$2.isNotEmpty)) {
        labels[id] = label;
      }
    }
    final regions = [
      for (final entry in groups.entries)
        ExplorationRegion(
          id: entry.key,
          city: labels[entry.key]!.$1,
          province: labels[entry.key]!.$2,
          latitude:
              entry.value.fold<double>(0, (sum, d) => sum + d.latitude) /
              entry.value.length,
          longitude:
              entry.value.fold<double>(0, (sum, d) => sum + d.longitude) /
              entry.value.length,
          destinationCount: entry.value.length,
        ),
    ];
    regions.sort((a, b) {
      final byCount = b.destinationCount.compareTo(a.destinationCount);
      return byCount != 0 ? byCount : a.name.compareTo(b.name);
    });
    return regions;
  }

  /// The region whose center is closest to [position].
  static ExplorationRegion? nearest(
    List<ExplorationRegion> regions,
    LatLng position,
  ) {
    ExplorationRegion? best;
    var bestMeters = double.infinity;
    for (final region in regions) {
      final meters = HaversineDistanceCalculator.calculateDistanceMeters(
        position.latitude,
        position.longitude,
        region.latitude,
        region.longitude,
      );
      if (meters < bestMeters) {
        bestMeters = meters;
        best = region;
      }
    }
    return best;
  }
}
