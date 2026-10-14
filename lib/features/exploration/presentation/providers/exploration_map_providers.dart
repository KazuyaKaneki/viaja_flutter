import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef TileLayerBuilder = Widget Function(BuildContext context);

final tileLayerBuilderProvider = Provider<TileLayerBuilder>((ref) {
  return (context) => TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        maxZoom: 18,
        userAgentPackageName: 'com.example.viaja_app',
      );
});
