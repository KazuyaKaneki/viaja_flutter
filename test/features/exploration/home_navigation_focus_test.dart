import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_check_in_card.dart';

class _TestDirectory extends DestinationDirectoryNotifier {
  @override
  DestinationOverlay build() => DestinationOverlay.build(const [
    RemoteDestination(
      id: 1,
      name: 'Candi Borobudur',
      city: 'Magelang',
      province: 'Jawa Tengah',
      latitude: -7.6079,
      longitude: 110.2038,
      xpReward: 150,
      checkInRadiusMeters: 100,
    ),
  ]);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'B-027: tapping Navigasi on HomeCheckInCard focuses destination in Exploration',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          destinationDirectoryProvider.overrideWith(_TestDirectory.new),
        ],
      );
      addTearDown(container.dispose);
      container
          .read(homeArrivalViewModelProvider.notifier)
          .setAtDestination(false);
      final expectedId = container
          .read(homeArrivalViewModelProvider)
          .destinationId;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: HomeCheckInCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home-navigating-button')));
      await tester.pump();

      expect(container.read(explorationFocusDestinationProvider), expectedId);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    },
  );
}
