import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

import '../../helpers/fake_location_service.dart';

void main() {
  testWidgets('Exploration stays usable while live GPS fixes keep arriving', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final service = FakeLocationService();
    final container = ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(service),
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

    var regionChanges = 0;
    final sub = container.listen(
      explorationSelectedRegionProvider,
      (_, _) => regionChanges++,
    );
    addTearDown(sub.close);

    // Jittery fixes around Semarang, a few metres apart, every frame.
    for (var i = 0; i < 30; i++) {
      service.fixes.add(
        FakeLocationService.gpsFix(
          latitude: -6.9840 + (i % 3) * 0.00002,
          longitude: 110.4097 + (i % 2) * 0.00002,
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(container.read(explorationSelectedRegionProvider).id, 'semarang');
    // The region changed once (Magelang -> Semarang), not on every fix.
    expect(regionChanges, 1);
  });
}
