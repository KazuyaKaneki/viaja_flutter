import 'package:viaja_app/features/exploration/data/mappers/exploration_catalog_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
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

  static ExplorationDestination toExploration(
    CatalogDestination catalog,
    Destination? detail, {
    LatLng userLocation = const LatLng(
      ExplorationRepositoryImpl.defaultUserLatitude,
      ExplorationRepositoryImpl.defaultUserLongitude,
    ),
  }) {
    return ExplorationCatalogMapper.fromCatalog(
      catalog,
      detail,
      userLocation: userLocation,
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
