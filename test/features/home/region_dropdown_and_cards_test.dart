import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/utils/opening_hours_parser.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_header_widget.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_region_empty_card.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_recommendation_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void setViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  final nearbyItems = HomeRecommendationsWidget.catalogItems(
    DestinationCatalog.nearbyRecommendationIds,
  );

  Future<ProviderContainer> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 900),
    DateTime? now,
  }) async {
    setViewport(tester, size);
    final clock = now ?? DateTime(2026, 10, 21, 18, 0);
    final container = ProviderContainer(
      overrides: [homeClockProvider.overrideWithValue(() => clock)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  HomeRecommendationsWidget(items: nearbyItems),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<ProviderContainer> pumpExploration(
    WidgetTester tester, {
    required Size size,
  }) async {
    setViewport(tester, size);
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
        child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<ProviderContainer> pumpHub(WidgetTester tester, Size size) async {
    setViewport(tester, size);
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

  void expectPanelBelowTrigger(
    WidgetTester tester, {
    required Key triggerKey,
    required Key panelKey,
  }) {
    final trigger = tester.getRect(find.byKey(triggerKey));
    final panel = tester.getRect(find.byKey(panelKey));
    expect(panel.top, greaterThanOrEqualTo(trigger.bottom));
    expect(panel.top - trigger.bottom, lessThanOrEqualTo(16));
    expect(panel.left, moreOrLessEquals(trigger.left, epsilon: 0.5));
    expect(panel.width, moreOrLessEquals(trigger.width, epsilon: 0.5));
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(panel.bottom, lessThanOrEqualTo(screen.height));
  }

  Future<void> searchAndCheck(
    WidgetTester tester, {
    required String prefix,
    required String query,
    required List<String> visibleIds,
    required List<String> hiddenIds,
  }) async {
    await tester.enterText(find.byKey(ValueKey('$prefix-search')), query);
    await tester.pumpAndSettle();
    for (final id in visibleIds) {
      expect(find.byKey(ValueKey('$prefix-option-$id')), findsOneWidget);
    }
    for (final id in hiddenIds) {
      expect(find.byKey(ValueKey('$prefix-option-$id')), findsNothing);
    }
  }

  Future<void> expectEmptyThenClear(
    WidgetTester tester, {
    required String prefix,
    required String restoredId,
  }) async {
    await tester.enterText(find.byKey(ValueKey('$prefix-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Lokasi tidak ditemukan'), findsOneWidget);
    expect(find.byKey(ValueKey('$prefix-empty')), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('$prefix-search-clear')));
    await tester.pumpAndSettle();
    expect(find.text('Lokasi tidak ditemukan'), findsNothing);
    expect(find.byKey(ValueKey('$prefix-option-$restoredId')), findsOneWidget);
  }

  group('RegionDropdownItem and OpeningHoursParser', () {
    test('matches name and province case-insensitively', () {
      const item = RegionDropdownItem(
        id: 'yogyakarta',
        name: 'Yogyakarta, D.I. Yogyakarta',
        subtitle: 'D.I. Yogyakarta',
        count: 2,
      );
      expect(item.matches(''), isTrue);
      expect(item.matches('YOGYA'), isTrue);
      expect(item.matches('d.i.'), isTrue);
      expect(item.matches('semarang'), isFalse);
      expect(const RegionDropdownItem.all(count: 4).isAll, isTrue);
    });

    test('parses catalog opening hours formats', () {
      final morning = DateTime(2026, 10, 21, 7, 30);
      final evening = DateTime(2026, 10, 21, 19, 0);
      expect(OpeningHoursParser.isOpenAt('06:30–17:00', morning), isTrue);
      expect(OpeningHoursParser.isOpenAt('06:30–17:00', evening), isFalse);
      expect(
        OpeningHoursParser.isOpenAt('Setiap hari, 08.00–20.00', morning),
        isFalse,
      );
      expect(
        OpeningHoursParser.isOpenAt('Setiap hari, 08.00–20.00', evening),
        isTrue,
      );
      expect(
        OpeningHoursParser.isOpenAt('Setiap hari, 24 jam', evening),
        isTrue,
      );
      expect(
        OpeningHoursParser.isOpenAt('22:00–02:00', DateTime(2026, 1, 1, 1)),
        isTrue,
      );
      expect(OpeningHoursParser.isOpenAt('Info di lokasi', evening), isNull);
    });
  });

  group('Home Rekomendasi Wisata region dropdown', () {
    testWidgets(
      'opens below the selector, filters, shows empty text and selects',
      (tester) async {
        final container = await pumpHome(tester);
        const trigger = ValueKey('home-reco-wilayah');

        await tester.tap(find.byKey(trigger));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('home-region-dropdown')),
          findsOneWidget,
        );
        expect(find.text('Cari lokasi…'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('home-region-option-all')),
          findsOneWidget,
        );
        expectPanelBelowTrigger(
          tester,
          triggerKey: trigger,
          panelKey: const ValueKey('home-region-dropdown'),
        );

        await searchAndCheck(
          tester,
          prefix: 'home-region',
          query: 'SEMA',
          visibleIds: ['semarang'],
          hiddenIds: ['magelang', 'manggarai-barat', 'all'],
        );
        await searchAndCheck(
          tester,
          prefix: 'home-region',
          query: 'jawa tengah',
          visibleIds: ['magelang', 'semarang', 'ungaran', 'bandungan'],
          hiddenIds: ['manggarai-barat'],
        );
        await expectEmptyThenClear(
          tester,
          prefix: 'home-region',
          restoredId: 'magelang',
        );

        await tester.tap(
          find.byKey(const ValueKey('home-region-option-magelang')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('home-region-dropdown')),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byKey(trigger),
            matching: find.text('Magelang, Jawa Tengah'),
          ),
          findsOneWidget,
        );
        expect(
          container
              .read(homeRecommendationViewModelProvider)
              .selectedRegion
              ?.id,
          'magelang',
        );

        await tester.tap(find.byKey(trigger));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('home-region-dropdown')),
          findsNothing,
        );

        await tester.tap(find.byKey(trigger));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('home-region-option-all')));
        await tester.pumpAndSettle();
        expect(
          container.read(homeRecommendationViewModelProvider).selectedRegion,
          isNull,
        );
        expect(
          find.descendant(
            of: find.byKey(trigger),
            matching: find.text('Semua Wilayah'),
          ),
          findsOneWidget,
        );
      },
    );

    for (final width in [360.0, 430.0]) {
      testWidgets(
        'renders cards and the open dropdown without overflow at $width',
        (tester) async {
          await pumpHome(tester, size: Size(width, 760));
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('home-reco-tab-popular')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('home-reco-wilayah')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expectPanelBelowTrigger(
            tester,
            triggerKey: const ValueKey('home-reco-wilayah'),
            panelKey: const ValueKey('home-region-dropdown'),
          );
        },
      );
    }
  });

  group('Home Rekomendasi Wisata card labels', () {
    testWidgets('shows Buka or Tutup from opening hours and the clock', (
      tester,
    ) async {
      await pumpHome(
        tester,
        size: const Size(1100, 900),
        now: DateTime(2026, 10, 21, 18, 0),
      );

      Finder status(String id) => find.descendant(
        of: find.byKey(ValueKey('home-reco-status-$id')),
        matching: find.byType(Text),
      );
      String statusText(String id) => tester.widget<Text>(status(id)).data!;

      expect(statusText(DestinationCatalog.lawangSewuId), 'Buka');
      expect(statusText(DestinationCatalog.kotaLamaSemarangId), 'Buka');
      expect(statusText(DestinationCatalog.curugLaweBenowoId), 'Tutup');
      expect(statusText(DestinationCatalog.candiGedongSongoId), 'Tutup');
    });

    testWidgets('late-night clock closes Lawang Sewu but keeps 24 jam open', (
      tester,
    ) async {
      await pumpHome(
        tester,
        size: const Size(1100, 900),
        now: DateTime(2026, 10, 21, 21, 30),
      );
      final lawang = find.descendant(
        of: find.byKey(
          const ValueKey('home-reco-status-${DestinationCatalog.lawangSewuId}'),
        ),
        matching: find.text('Tutup'),
      );
      final kotaLama = find.descendant(
        of: find.byKey(
          const ValueKey(
            'home-reco-status-${DestinationCatalog.kotaLamaSemarangId}',
          ),
        ),
        matching: find.text('Buka'),
      );
      expect(lawang, findsOneWidget);
      expect(kotaLama, findsOneWidget);
    });

    testWidgets(
      'Hidden Gems and Sudah Dikunjungi chips follow existing rules',
      (tester) async {
        await pumpHome(tester, size: const Size(1100, 900));

        expect(
          find.byKey(
            const ValueKey(
              'home-reco-hidden-gem-${DestinationCatalog.curugLaweBenowoId}',
            ),
          ),
          findsOneWidget,
        );
        for (final id in [
          DestinationCatalog.lawangSewuId,
          DestinationCatalog.kotaLamaSemarangId,
          DestinationCatalog.candiGedongSongoId,
        ]) {
          expect(
            find.byKey(ValueKey('home-reco-hidden-gem-$id')),
            findsNothing,
          );
        }

        for (final id in [
          DestinationCatalog.lawangSewuId,
          DestinationCatalog.curugLaweBenowoId,
          DestinationCatalog.candiGedongSongoId,
        ]) {
          expect(find.byKey(ValueKey('home-reco-visited-$id')), findsOneWidget);
        }
        expect(
          find.byKey(
            const ValueKey(
              'home-reco-visited-${DestinationCatalog.kotaLamaSemarangId}',
            ),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('cards keep a consistent height', (tester) async {
      await pumpHome(tester, size: const Size(360, 760));
      final heights = {
        for (final id in DestinationCatalog.nearbyRecommendationIds)
          if (find.byKey(ValueKey('home-reco-card-$id')).evaluate().isNotEmpty)
            tester.getSize(find.byKey(ValueKey('home-reco-card-$id'))).height,
      };
      expect(heights.length, 1);
    });

    testWidgets(
      'trending capsules appear only in Populer with rank numbering',
      (tester) async {
        final container = await pumpHome(tester);

        expect(
          find.byWidgetPredicate((w) {
            final key = w.key;
            return key is ValueKey<String> &&
                key.value.startsWith('home-reco-trending-');
          }),
          findsNothing,
        );
        expect(find.textContaining('Trending'), findsNothing);

        await tester.tap(find.byKey(const ValueKey('home-reco-tab-popular')));
        await tester.pumpAndSettle();

        final ordered = container.read(
          homeRecommendationResultsProvider(
            HomeRecommendationQuery(nearbyItems),
          ),
        );
        expect(ordered.first.id, DestinationCatalog.kotaLamaSemarangId);
        for (var i = 0; i < ordered.length; i++) {
          final capsule = find.byKey(
            ValueKey('home-reco-trending-${ordered[i].id}'),
          );
          await tester.dragUntilVisible(
            capsule,
            find.byKey(const ValueKey('home-reco-list')),
            const Offset(-120, 0),
          );
          expect(
            find.descendant(
              of: capsule,
              matching: find.text('#${i + 1} Trending'),
            ),
            findsOneWidget,
          );
        }

        await tester.tap(find.byKey(const ValueKey('home-reco-tab-nearest')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Trending'), findsNothing);
      },
    );
  });

  group('Eksplorasi header region dropdown', () {
    for (final size in [const Size(360, 700), const Size(430, 900)]) {
      testWidgets('opens over the map, filters and selects at ${size.width}', (
        tester,
      ) async {
        final container = await pumpExploration(tester, size: size);
        const trigger = ValueKey('exploration-header-wilayah');

        await tester.tap(find.byKey(trigger));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        const panelKey = ValueKey('exploration-region-dropdown');
        expect(find.byKey(panelKey), findsOneWidget);
        expectPanelBelowTrigger(
          tester,
          triggerKey: trigger,
          panelKey: panelKey,
        );

        final header = tester.getRect(find.byType(ExplorationHeaderWidget));
        final panel = tester.getRect(find.byKey(panelKey));
        expect(panel.bottom, greaterThan(header.bottom));

        await searchAndCheck(
          tester,
          prefix: 'exploration-region',
          query: 'banyu',
          visibleIds: ['banyuwangi'],
          hiddenIds: ['magelang', 'semarang', 'malang'],
        );
        await expectEmptyThenClear(
          tester,
          prefix: 'exploration-region',
          restoredId: 'semarang',
        );

        await tester.tap(
          find.byKey(const ValueKey('exploration-region-option-semarang')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(panelKey), findsNothing);
        expect(
          container.read(explorationSelectedRegionProvider).id,
          'semarang',
        );
        expect(
          find.descendant(
            of: find.byKey(trigger),
            matching: find.text('Semarang, Jawa Tengah'),
          ),
          findsOneWidget,
        );
        // Real regions always have destinations.
        expect(find.byType(ExplorationRegionEmptyCard), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('lists regions built from the destinations', (tester) async {
      final container = await pumpExploration(
        tester,
        size: const Size(390, 844),
      );
      final regions = container.read(explorationRegionOptionsProvider);
      final magelang = regions.firstWhere((r) => r.id == 'magelang');
      expect(magelang.count, greaterThanOrEqualTo(8));
      expect(regions.map((r) => r.id), contains('banyuwangi'));
      expect(regions.every((r) => r.count > 0), isTrue);

      // A region that has no destination cannot be picked.
      expect(
        container
            .read(explorationPickedRegionProvider.notifier)
            .selectById('dieng'),
        isNull,
      );
      expect(container.read(explorationSelectedRegionProvider).id, 'magelang');
    });
  });

  group('Hub Misi region dropdown', () {
    for (final size in [const Size(360, 760), const Size(430, 900)]) {
      testWidgets(
        'opens below the selector, filters and selects at ${size.width}',
        (tester) async {
          final container = await pumpHub(tester, size);
          const trigger = ValueKey('hub-misi-wilayah');

          await tester.scrollUntilVisible(
            find.byKey(trigger),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(trigger));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          const panelKey = ValueKey('hub-region-dropdown');
          expect(find.byKey(panelKey), findsOneWidget);
          expect(find.text('6 misi'), findsOneWidget);
          expectPanelBelowTrigger(
            tester,
            triggerKey: trigger,
            panelKey: panelKey,
          );

          await searchAndCheck(
            tester,
            prefix: 'hub-region',
            query: 'Dieng',
            visibleIds: ['dieng'],
            hiddenIds: ['magelang', 'semarang', 'yogyakarta'],
          );
          await expectEmptyThenClear(
            tester,
            prefix: 'hub-region',
            restoredId: 'yogyakarta',
          );

          await tester.tap(
            find.byKey(const ValueKey('hub-region-option-yogyakarta')),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(panelKey), findsNothing);
          expect(
            container.read(hubMisiViewModelProvider).selectedRegion.id,
            'yogyakarta',
          );
          expect(
            find.descendant(
              of: find.byKey(trigger),
              matching: find.text('Yogyakarta, D.I. Yogyakarta'),
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
