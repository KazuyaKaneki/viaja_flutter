import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef TileLayerBuilder = Widget Function(BuildContext context);

enum ExplorationMapStyle {
  standard('Standar', 'Peta jalan dan tempat dari OpenStreetMap'),
  satellite('Satelit', 'Citra satelit untuk melihat kontur area');

  final String label;
  final String description;

  const ExplorationMapStyle(this.label, this.description);
}

const String explorationStandardTileUrl =
    'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const String explorationSatelliteTileUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

class ExplorationMapStyleNotifier extends Notifier<ExplorationMapStyle> {
  @override
  ExplorationMapStyle build() => ExplorationMapStyle.standard;

  void select(ExplorationMapStyle style) => state = style;
}

final explorationMapStyleProvider =
    NotifierProvider<ExplorationMapStyleNotifier, ExplorationMapStyle>(
      ExplorationMapStyleNotifier.new,
    );

final tileLayerBuilderProvider = Provider<TileLayerBuilder>((ref) {
  final style = ref.watch(explorationMapStyleProvider);
  final urlTemplate = style == ExplorationMapStyle.satellite
      ? explorationSatelliteTileUrl
      : explorationStandardTileUrl;
  return (context) => TileLayer(
    key: ValueKey('exploration-tile-layer-${style.name}'),
    urlTemplate: urlTemplate,
    maxZoom: 18,
    maxNativeZoom: style == ExplorationMapStyle.satellite ? 17 : 18,
    userAgentPackageName: 'com.vivid.viaja',
  );
});
