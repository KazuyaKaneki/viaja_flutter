import 'dart:math' as math;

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
/// (city "Magelang", province "Jawa Tengah"), merging nearby spelling typos
/// like "semarnag, jareng" into the canonical "Semarang, Jawa Tengah" group.
class ExplorationRegions {
  ExplorationRegions._();

  static const String allRegionId = 'all';
  static const String otherRegionId = 'lainnya';

  static final RegExp _cityPrefix = RegExp(
    r'^(kab\.?|kabupaten|kota|kec\.?|kecamatan)\s+',
    caseSensitive: false,
  );

  static const List<String> _knownProvinceKeywords = [
    'jawa',
    'sumatera',
    'sumatra',
    'kalimantan',
    'sulawesi',
    'bali',
    'nusa tenggara',
    'papua',
    'maluku',
    'yogyakarta',
    'jakarta',
    'banten',
    'aceh',
    'riau',
    'jambi',
    'bengkulu',
    'lampung',
    'bangka',
    'gorontalo',
  ];

  static bool _hasKnownProvince(String province) {
    final lower = province.toLowerCase();
    return _knownProvinceKeywords.any(lower.contains);
  }

  static (String, String) _cityAndProvince(String address) {
    final parts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return ('Lainnya', '');
    final city = parts.first.replaceFirst(_cityPrefix, '').trim();
    final province = parts.length > 1 ? parts.last : '';
    final resolvedCity = city.isEmpty ? parts.first : city;
    if (resolvedCity.toLowerCase() == otherRegionId ||
        resolvedCity.toLowerCase() == 'indonesia') {
      return ('Lainnya', '');
    }
    return (resolvedCity, province);
  }

  static String idFor(String city) {
    final normalized = city
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (normalized.isEmpty || normalized == otherRegionId) {
      return otherRegionId;
    }
    return normalized;
  }

  static (String, String) _labelOf(ExplorationDestination destination) =>
      _cityAndProvince(destination.regionLabel ?? destination.address);

  /// Raw region id of a single destination without cross-destination typo merge.
  static String regionIdOf(ExplorationDestination destination) =>
      idFor(_labelOf(destination).$1);

  /// Computes optimal string alignment / Damerau-Levenshtein distance.
  static int _damerauLevenshtein(String a, String b) {
    final m = a.length;
    final n = b.length;
    if (m == 0) return n;
    if (n == 0) return m;
    final d = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
    for (var i = 0; i <= m; i++) {
      d[i][0] = i;
    }
    for (var j = 0; j <= n; j++) {
      d[0][j] = j;
    }
    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        var val = math.min(
          math.min(d[i - 1][j] + 1, d[i][j - 1] + 1),
          d[i - 1][j - 1] + cost,
        );
        if (i > 1 &&
            j > 1 &&
            a[i - 1] == b[j - 2] &&
            a[i - 2] == b[j - 1]) {
          val = math.min(val, d[i - 2][j - 2] + 1);
        }
        d[i][j] = val;
      }
    }
    return d[m][n];
  }

  static ({
    Map<String, List<ExplorationDestination>> groups,
    Map<String, (String, String)> labels,
    Map<String, String> idMap,
  }) _reconcileGroups(List<ExplorationDestination> destinations) {
    final groups = <String, List<ExplorationDestination>>{};
    final labels = <String, (String, String)>{};
    final rawIdByDestId = <String, String>{};

    for (final destination in destinations) {
      final label = _labelOf(destination);
      final id = idFor(label.$1);
      rawIdByDestId[destination.id] = id;
      groups.putIfAbsent(id, () => []).add(destination);
      final known = labels[id];
      if (known == null ||
          (known.$2.isEmpty && label.$2.isNotEmpty) ||
          (!_hasKnownProvince(known.$2) && _hasKnownProvince(label.$2))) {
        labels[id] = label;
      }
    }

    // Rank canonical groups first so nearby typos merge into them.
    final rankedIds = [
      for (final id in groups.keys)
        if (id != otherRegionId) id,
    ];
    rankedIds.sort((a, b) {
      final byCount = groups[b]!.length.compareTo(groups[a]!.length);
      if (byCount != 0) return byCount;
      final provA = _hasKnownProvince(labels[a]!.$2) ? 1 : 0;
      final provB = _hasKnownProvince(labels[b]!.$2) ? 1 : 0;
      if (provB != provA) return provB.compareTo(provA);
      final nonEmptyA = labels[a]!.$2.isNotEmpty ? 1 : 0;
      final nonEmptyB = labels[b]!.$2.isNotEmpty ? 1 : 0;
      if (nonEmptyB != nonEmptyA) return nonEmptyB.compareTo(nonEmptyA);
      return a.compareTo(b);
    });

    (double, double) meanCenter(String id) {
      final list = groups[id]!;
      return (
        list.fold<double>(0, (s, d) => s + d.latitude) / list.length,
        list.fold<double>(0, (s, d) => s + d.longitude) / list.length,
      );
    }

    final mergedInto = <String, String>{};
    for (var i = rankedIds.length - 1; i >= 1; i--) {
      final typoId = rankedIds[i];
      if (!groups.containsKey(typoId)) continue;
      final typoCity = labels[typoId]!.$1.toLowerCase();
      if (typoCity.length < 5) continue;
      final (latA, lngA) = meanCenter(typoId);

      for (var j = 0; j < i; j++) {
        final targetId = rankedIds[j];
        if (!groups.containsKey(targetId)) continue;
        final targetCity = labels[targetId]!.$1.toLowerCase();
        if (targetCity.length < 5) continue;
        if ((typoCity.length - targetCity.length).abs() > 1) continue;
        if (_damerauLevenshtein(typoCity, targetCity) > 1) continue;
        final (latB, lngB) = meanCenter(targetId);
        final meters = HaversineDistanceCalculator.calculateDistanceMeters(
          latA,
          lngA,
          latB,
          lngB,
        );
        if (meters <= 50000) {
          groups[targetId]!.addAll(groups.remove(typoId)!);
          mergedInto[typoId] = targetId;
          break;
        }
      }
    }

    String resolveAlias(String rawId) {
      var current = rawId;
      while (mergedInto.containsKey(current)) {
        current = mergedInto[current]!;
      }
      return current;
    }

    final idMap = <String, String>{
      for (final entry in rawIdByDestId.entries)
        entry.key: resolveAlias(entry.value),
    };

    return (groups: groups, labels: labels, idMap: idMap);
  }

  /// Map of destination id -> reconciled region id (matching [build]).
  static Map<String, String> regionIdMap(
    List<ExplorationDestination> destinations,
  ) => _reconcileGroups(destinations).idMap;

  /// Regions with at least one destination, the biggest first, 'Lainnya' last.
  static List<ExplorationRegion> build(
    List<ExplorationDestination> destinations,
  ) {
    final reconciled = _reconcileGroups(destinations);
    final groups = reconciled.groups;
    final labels = reconciled.labels;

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
      if (a.id == otherRegionId && b.id != otherRegionId) return 1;
      if (b.id == otherRegionId && a.id != otherRegionId) return -1;
      final byCount = b.destinationCount.compareTo(a.destinationCount);
      return byCount != 0 ? byCount : a.name.compareTo(b.name);
    });
    return regions;
  }

  /// The region whose center is closest to [position], ignoring 'Lainnya'
  /// when real cities exist.
  static ExplorationRegion? nearest(
    List<ExplorationRegion> regions,
    LatLng position,
  ) {
    ExplorationRegion? best;
    var bestMeters = double.infinity;
    final candidates = regions.any((r) => r.id != otherRegionId)
        ? regions.where((r) => r.id != otherRegionId)
        : regions;
    for (final region in candidates) {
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
