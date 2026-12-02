import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:latlong2/latlong.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';

class HomeRecommendationRepository {
  /// Position distances are measured from (neutral map center by default).
  final LatLng origin;

  /// Server data (review rating and count) laid over destinations.
  final DestinationOverlay overlay;

  const HomeRecommendationRepository({
    this.origin = const LatLng(
      DestinationCatalog.simulatedUserLatitude,
      DestinationCatalog.simulatedUserLongitude,
    ),
    this.overlay = const DestinationOverlay.empty(),
  });

  /// Returns [item] unchanged; server stats now come directly from source.
  DestinationItem withServerRating(DestinationItem item) => item;

  static const int hiddenGemMaxReviews = 500;
  static const double hiddenGemMinRating = 4.6;

  static const Map<String, List<String>> _regionKeywords = {};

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

  int reviewCountOf(String id) => 0;

  double distanceKmOf(String id) => double.infinity;

  bool? isOpenAt(String id, DateTime time) => null;

  bool isHiddenGem(DestinationItem item) => false;
}

final homeRecommendationRepositoryProvider =
    Provider<HomeRecommendationRepository>(
      (ref) => HomeRecommendationRepository(
        origin: ref.watch(coarseUserLocationProvider),
        overlay: ref.watch(destinationDirectoryProvider),
      ),
    );
