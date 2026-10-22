import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/map/viaja_map_limits.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

void main() {
  testWidgets('the Exploration map cannot zoom out until the world repeats', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MainNavigationScaffold()),
      ),
    );
    await tester.pumpAndSettle();
    container.read(homeViewModelProvider.notifier).setNavIndex(1);
    await tester.pumpAndSettle();

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap).first);
    expect(map.options.minZoom, ViajaMapLimits.minZoom);

    // Asking for zoom 1 far outside Indonesia is clamped to the limits.
    final controller = map.mapController!;
    controller.move(const LatLng(40, -100), 1);
    await tester.pumpAndSettle();

    expect(
      controller.camera.zoom,
      greaterThanOrEqualTo(ViajaMapLimits.minZoom),
    );
    expect(ViajaMapLimits.indonesia.contains(controller.camera.center), isTrue);
    expect(tester.takeException(), isNull);
  });
}
