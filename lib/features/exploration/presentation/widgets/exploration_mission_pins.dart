import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_zoom.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';

final explorationMissionPinDestinationsProvider =
    Provider<List<ExplorationDestination>>((ref) {
      final repository = ref.watch(explorationRepositoryProvider);
      final details = ref.watch(searchRepositoryProvider);
      final user = ref.watch(explorationUserLocationProvider);
      return List.unmodifiable([
        for (final catalog in DestinationCatalog.all)
          if (catalog.mission != null &&
              repository.getDestinationById(catalog.id) == null)
            ExplorationMissionPins.toExploration(
              catalog,
              details.findDestination(catalog.id),
              userLocation: user,
            ),
      ]);
    });

class ExplorationMissionPins {
  const ExplorationMissionPins._();

  static ExplorationCategory _categoryOf(String catalogCategory) {
    switch (catalogCategory) {
      case DestinationCatalog.categoryAlam:
        return ExplorationCategory.gunungAlam;
      case DestinationCatalog.categoryBahari:
        return ExplorationCategory.bahari;
      default:
        return ExplorationCategory.wisataBudaya;
    }
  }

  static int _minutesOf(String trekDuration) {
    final hours = RegExp(r'(\d+)\s*j').firstMatch(trekDuration);
    final minutes = RegExp(r'(\d+)\s*m').firstMatch(trekDuration);
    final total =
        (int.tryParse(hours?.group(1) ?? '') ?? 0) * 60 +
        (int.tryParse(minutes?.group(1) ?? '') ?? 0);
    return total > 0 ? total : 90;
  }

  static ExplorationDestination toExploration(
    CatalogDestination catalog,
    Destination? detail, {
    LatLng userLocation = const LatLng(
      ExplorationRepositoryImpl.defaultUserLatitude,
      ExplorationRepositoryImpl.defaultUserLongitude,
    ),
  }) {
    final mission = catalog.mission!;
    return ExplorationDestination(
      id: catalog.id,
      name: catalog.name,
      category: _categoryOf(catalog.category),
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
      mission: ExplorationMission(
        id: mission.id,
        title: mission.title,
        xpReward: mission.xpReward,
        waypointCount: mission.waypointCount,
        durationMinutes: _minutesOf(detail?.trekDuration ?? ''),
        difficulty: 'Tingkat ${detail?.difficulty ?? 'Sedang'}',
      ),
    );
  }

  static List<Marker> markers({
    required List<ExplorationDestination> destinations,
    required String? selectedId,
    required ValueChanged<ExplorationDestination> onTap,
  }) {
    return [
      for (final destination in destinations)
        Marker(
          key: ValueKey('mission-pin-${destination.id}'),
          point: LatLng(destination.latitude, destination.longitude),
          width: 50,
          height: 50,
          alignment: Alignment.center,
          child: ExplorationZoomScaledPin(
            child: ExplorationCategoryMarker(
              destination: destination,
              isSelected: destination.id == selectedId,
              onTap: () => onTap(destination),
            ),
          ),
        ),
    ];
  }
}
