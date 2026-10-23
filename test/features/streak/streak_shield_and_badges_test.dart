import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_pins.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/views/streak_view.dart';

void main() {
  final fixedNow = DateTime(2026, 10, 10, 12, 40);

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [streakClockProvider.overrideWithValue(() => fixedNow)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('streak shield state', () {
    test('tracks stored shields and days to the next one', () {
      final state = createContainer().read(streakViewModelProvider);
      expect(state.shieldsOwned, 2);
      expect(state.shieldCapacity, 3);
      expect(state.isProtected, isTrue);
      expect(state.isShieldFull, isFalse);
      expect(state.daysToNextShield, 2);
      expect(state.shieldProgress, closeTo(5 / 7, 0.001));
    });
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('shield card renders and opens info at ${width.toInt()}px', (
      tester,
    ) async {
      useViewport(tester, Size(width, 3200));
      final container = createContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: StreakView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('streak-shield-card')), findsOneWidget);
      expect(find.text('2/3 tersimpan'), findsOneWidget);
      expect(
        find.text('2 hari beruntun lagi untuk pelindung berikutnya'),
        findsOneWidget,
      );
      expect(find.text('Streak-mu terlindungi besok'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('streak-shield-info')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('streak-shield-sheet')), findsOneWidget);
      expect(find.text('2 tersimpan · 0 digunakan'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('streak-shield-sheet-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('streak-shield-sheet')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('streak-stat-shields')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('streak-shield-sheet')), findsOneWidget);
    });
  }

  group('progress badges', () {
    test('streak and distance badges join the badge collection', () {
      final state = createContainer().read(profileViewModelProvider);
      final streak = state.badgesInCategory(BadgeCategory.streak);
      final distance = state.badgesInCategory(BadgeCategory.distance);

      expect(streak.map((b) => b.name), ['Api Kecil', 'Api Abadi']);
      expect(streak.every((b) => !b.isUnlocked), isTrue);
      expect(streak.first.progressLabel, '5/14');

      expect(distance.map((b) => b.name), [
        'Langkah Awal',
        'Jalur Panjang',
        'Lintas Pulau',
        'Nusantara',
      ]);
      expect(distance.where((b) => b.isUnlocked), hasLength(2));
      expect(distance[2].progressUnit, 'km');
      expect(state.badgeById('jarak-500')?.isUnlocked, isTrue);
    });

    testWidgets('badge menu lists Streak and Jarak Tempuh sections', (
      tester,
    ) async {
      useViewport(tester, const Size(390, 6000));
      final container = createContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: BadgesListView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Penjaga Api Streak'), findsOneWidget);
      expect(find.text('Jarak Tempuh'), findsOneWidget);
      expect(find.text('Api Kecil'), findsWidgets);
      expect(find.text('Lintas Pulau'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('mission pins', () {
    test('catalog mission destinations are part of the exploration data', () {
      final container = createContainer();
      // Every catalog destination is in the exploration repository now, so
      // no separate mission pins are needed.
      expect(
        container.read(explorationMissionPinDestinationsProvider),
        isEmpty,
      );
      final repository = container.read(explorationRepositoryProvider);
      for (final id in [
        DestinationCatalog.ranuKumboloId,
        DestinationCatalog.kawahIjenId,
        DestinationCatalog.lawangSewuId,
      ]) {
        expect(repository.getDestinationById(id)?.mission, isNotNull);
      }
      final ranu = repository.getDestinationById(
        DestinationCatalog.ranuKumboloId,
      )!;
      expect(ranu.mission?.title, 'Matahari Terbit Tanjakan Cinta');
      expect(ranu.category, ExplorationCategory.gunungAlam);
      expect(ranu.distanceMeters, greaterThan(100000));
    });

    testWidgets('destination detail mission card shows its badge', (
      tester,
    ) async {
      useViewport(tester, const Size(390, 3000));
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DestinationDetailView(
              destinationId: DestinationCatalog.ranuKumboloId,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('mission-card-badge')), findsOneWidget);
      expect(find.text('Ranu Kumbolo · Fajar Tanjakan'), findsOneWidget);
    });

    testWidgets(
      'Mulai Eksplorasi opens the standard detail sheet for a mission destination',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        useViewport(tester, const Size(390, 844));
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

        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const DestinationDetailView(
              destinationId: DestinationCatalog.ranuKumboloId,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mulai Eksplorasi'));
        await tester.pumpAndSettle();

        expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
        final selected = container.read(explorationViewModelProvider);
        expect(
          selected.selectedDestination?.id,
          DestinationCatalog.ranuKumboloId,
        );
        expect(selected.isCompactSheetOpen, isTrue);
        expect(find.byType(ExplorationDetailSheet), findsOneWidget);
        // Ranu Kumbolo's catalog mission has no waypoints of its own (not
        // built in, no server mission), so no mission card promises one.
        expect(find.byType(ExplorationMissionCard), findsNothing);
        expect(
          find.byKey(const ValueKey('mission-card-badge-compact')),
          findsNothing,
        );
        // Opening it switches Exploration to its region, so it is listed
        // (and pinned) like any destination there.
        expect(
          container
              .read(explorationViewModelProvider)
              .destinations
              .map((d) => d.id),
          contains(DestinationCatalog.ranuKumboloId),
        );

        container
            .read(explorationViewModelProvider.notifier)
            .setTab(ExplorationTab.popular);
        await tester.pumpAndSettle();
        expect(
          container.read(explorationViewModelProvider).selectedDestination?.id,
          DestinationCatalog.ranuKumboloId,
        );
      },
    );
  });
}
