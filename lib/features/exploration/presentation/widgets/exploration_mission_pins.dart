import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_map_pins.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_zoom.dart';

class ExplorationMissionPins {
  const ExplorationMissionPins._();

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
