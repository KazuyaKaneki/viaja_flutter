import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/journey/presentation/views/journey_view.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/views/streak_view.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> pumpHub(
    WidgetTester tester, {
    double width = 390,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        leagueClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 22, 20, 0),
        ),
        streakClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 22, 12, 0),
        ),
        journeyClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 22, 12, 0),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HubMisiView(showBackButton: false)),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('stat cards and streak pill read live view models', (
    tester,
  ) async {
    await pumpHub(tester);

    expect(find.text('5 hari streak'), findsOneWidget);
    expect(find.text('5 hari'), findsOneWidget);
    expect(find.text('Rekor 12 hari'), findsOneWidget);
    expect(find.text('1.428 km'), findsOneWidget);
    expect(find.text('+12,5 km minggu ini'), findsOneWidget);
  });

  testWidgets('streak pill opens StreakView, not the league sheet', (
    tester,
  ) async {
    await pumpHub(tester);

    await tester.tap(find.byKey(const ValueKey('hub-streak-pill')));
    await tester.pumpAndSettle();

    expect(find.byType(StreakView), findsOneWidget);
    expect(find.byKey(const ValueKey('league-sheet')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('streak-back-button')));
    await tester.pumpAndSettle();
    expect(find.byType(StreakView), findsNothing);
  });

  testWidgets('streak stat card opens StreakView', (tester) async {
    await pumpHub(tester);

    await tester.tap(find.byKey(const ValueKey('hub-streak-card')));
    await tester.pumpAndSettle();

    expect(find.byType(StreakView), findsOneWidget);
    expect(find.text('Jaga apimu tetap menyala'), findsOneWidget);
  });

  testWidgets('Jarak tempuh stat card opens the journey screen', (
    tester,
  ) async {
    await pumpHub(tester);

    await tester.tap(find.byKey(const ValueKey('hub-journey-card')));
    await tester.pumpAndSettle();

    expect(find.byType(JourneyView), findsOneWidget);
    expect(find.text('Jarak Tempuh'), findsOneWidget);
    expect(find.text('Jejak perjalananmu'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('journey-back-button')));
    await tester.pumpAndSettle();
    expect(find.byType(JourneyView), findsNothing);
  });

  for (final width in [360.0, 430.0]) {
    testWidgets('Hub top cards render without overflow at ${width.toInt()}px', (
      tester,
    ) async {
      await pumpHub(tester, width: width);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('hub-journey-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('hub-streak-card')), findsOneWidget);
    });
  }
}
