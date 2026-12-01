import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';

/// Builds Exploration destinations from the shared catalog (with optional
/// search details for description, weather and mission duration).
class ExplorationCatalogMapper {
  const ExplorationCatalogMapper._();

  static const int defaultMissionMinutes = 90;

  static ExplorationCategory categoryOf(String catalogCategory) {
    switch (catalogCategory) {
      case DestinationCatalog.categoryAlam:
        return ExplorationCategory.gunungAlam;
      case DestinationCatalog.categoryBahari:
        return ExplorationCategory.bahari;
      default:
        return ExplorationCategory.wisataBudaya;
    }
  }

  static int minutesOf(String trekDuration) {
    final hours = RegExp(r'(\d+)\s*j').firstMatch(trekDuration);
    final minutes = RegExp(r'(\d+)\s*m').firstMatch(trekDuration);
    final total =
        (int.tryParse(hours?.group(1) ?? '') ?? 0) * 60 +
        (int.tryParse(minutes?.group(1) ?? '') ?? 0);
    return total > 0 ? total : defaultMissionMinutes;
  }

  static ExplorationDestination fromCatalog(
    CatalogDestination catalog,
    Destination? detail, {
    LatLng userLocation = const LatLng(
      DestinationCatalog.simulatedUserLatitude,
      DestinationCatalog.simulatedUserLongitude,
    ),
  }) {
    final mission = catalog.mission;
    return ExplorationDestination(
      id: catalog.id,
      name: catalog.name,
      category: categoryOf(catalog.category),
      categoryName: catalog.id == 'candi-borobudur' ? 'Cagar Budaya' : null,
      latitude: catalog.latitude,
      longitude: catalog.longitude,
      rating: catalog.rating,
      reviewCount: catalog.reviewCount,
      xpReward: catalog.xpReward,
      isOpen: true,
      openingHours: catalog.openingHours,
      ticketPrice: catalog.ticketPrice,
      isVerified: true,
      address: catalog.location,
      description: detail?.about ?? detail?.description ?? '',
      weatherText: detail == null
          ? ''
          : '${detail.weatherTemperature}°C · ${detail.weatherCondition}',
      uvIndexText: detail == null ? '' : 'Indeks UV ${detail.uvIndex}',
      bestTimeText: detail?.bestVisitTime ?? '',
      hashtags: [for (final tag in detail?.tags ?? const <String>[]) '#$tag'],
      assetPath: catalog.imagePath,
      distanceMeters: HaversineDistanceCalculator.calculateDistanceMeters(
        userLocation.latitude,
        userLocation.longitude,
        catalog.latitude,
        catalog.longitude,
      ),
      mission: mission == null
          ? null
          : ExplorationMission(
              id: mission.id,
              title: mission.title,
              xpReward: mission.xpReward,
              waypointCount: mission.waypointCount,
              durationMinutes: minutesOf(detail?.trekDuration ?? ''),
              difficulty: 'Tingkat ${detail?.difficulty ?? 'Sedang'}',
            ),
    );
  }
}
