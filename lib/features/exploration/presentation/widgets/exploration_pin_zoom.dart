import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

class ExplorationPinZoom {
  const ExplorationPinZoom._();

  static const double fullSizeZoom = 13;
  static const double minimumZoom = 7;
  static const double minimumScale = 0.45;
  static const double labelZoom = 11;

  static double scaleFor(double zoom) {
    if (zoom >= fullSizeZoom) return 1;
    if (zoom <= minimumZoom) return minimumScale;
    final t = (zoom - minimumZoom) / (fullSizeZoom - minimumZoom);
    return minimumScale + (1 - minimumScale) * t;
  }

  static double zoomOf(BuildContext context) {
    return MapCamera.maybeOf(context)?.zoom ?? fullSizeZoom;
  }

  static bool showsLabel(BuildContext context) {
    return zoomOf(context) >= labelZoom;
  }
}

class ExplorationZoomScaledPin extends StatelessWidget {
  final Widget child;
  final Alignment anchor;

  const ExplorationZoomScaledPin({
    super.key,
    required this.child,
    this.anchor = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final scale = ExplorationPinZoom.scaleFor(
      ExplorationPinZoom.zoomOf(context),
    );
    if (scale == 1) return child;
    return Transform.scale(scale: scale, alignment: anchor, child: child);
  }
}
