import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:latlong2/latlong.dart';

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/utils/opening_hours_parser.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

class HomeRecommendationRepository {
  /// Position distances are measured from (simulated spot by default).
  final LatLng origin;

  /// Server data (review rating and count) laid over the catalog.
  final DestinationOverlay overlay;

  const HomeRecommendationRepository({
    this.origin = const LatLng(
      DestinationCatalog.simulatedUserLatitude,
      DestinationCatalog.simulatedUserLongitude,
    ),
    this.overlay = const DestinationOverlay.empty(),
  });

  CatalogDestination? _catalog(String id) {
    final destination = DestinationCatalog.byId(id);
    return destination == null ? null : overlay.apply(destination);
  }

  /// [item] with the server's review rating when the server sent one.
  DestinationItem withServerRating(DestinationItem item) {
    final destination = _catalog(item.id);
    if (destination == null) return item;
    return item.copyWith(
      title: destination.name,
      location: destination.location,
      rating: destination.rating,
      imagePath: destination.imagePath,
      xpReward: destination.xpReward,
    );
  }

  static const int hiddenGemMaxReviews = 500;
  static const double hiddenGemMinRating = 4.6;

  static const Map<String, List<String>> _regionKeywords = {
    'magelang': ['Magelang'],
    'semarang': ['Semarang', 'Ungaran', 'Bandungan'],
    'yogyakarta': ['Yogyakarta', 'Sleman', 'Bantul'],
    'dieng': ['Dieng', 'Wonosobo', 'Banjarnegara'],
  };

  static DestinationItem itemFromCatalog(CatalogDestination destination) {
    return DestinationItem(
      id: destination.id,
      title: destination.name,
      location: destination.location,
      rating: destination.rating,
      xpReward: destination.xpReward,
      imagePath: destination.imagePath,
      category: _homeCategory(destination.category),
    );
  }

  static String _homeCategory(String catalogCategory) {
    if (catalogCategory == DestinationCatalog.categoryBudaya) return 'Budaya';
    if (catalogCategory == DestinationCatalog.categoryBahari) return 'Bahari';
    return 'Alam';
  }

  bool isInRegion(String location, String regionId) {
    final keywords = _regionKeywords[regionId];
    if (keywords == null) return false;
    final lower = location.toLowerCase();
    return keywords.any((k) => lower.contains(k.toLowerCase()));
  }

  List<DestinationItem> destinationsInRegion(RegionItem region) {
    return [
      for (final destination in DestinationCatalog.all.map(overlay.apply))
        if (isInRegion(destination.location, region.id))
          itemFromCatalog(destination),
    ];
  }

  int reviewCountOf(String id) => _catalog(id)?.reviewCount ?? 0;

  double distanceKmOf(String id) {
    final destination = DestinationCatalog.byId(id);
    if (destination == null) return double.infinity;
    return _haversineKm(
      origin.latitude,
      origin.longitude,
      destination.latitude,
      destination.longitude,
    );
  }

  bool? isOpenAt(String id, DateTime time) {
    final destination = DestinationCatalog.byId(id);
    if (destination == null) return null;
    return OpeningHoursParser.isOpenAt(destination.openingHours, time);
  }

  bool isHiddenGem(DestinationItem item) {
    final reviews = reviewCountOf(item.id);
    return reviews > 0 &&
        reviews < hiddenGemMaxReviews &&
        item.rating >= hiddenGemMinRating;
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _toRad(double deg) => deg * math.pi / 180;
}

final homeRecommendationRepositoryProvider =
    Provider<HomeRecommendationRepository>(
      (ref) => HomeRecommendationRepository(
        origin: ref.watch(coarseUserLocationProvider),
        overlay: ref.watch(destinationDirectoryProvider),
      ),
    );
