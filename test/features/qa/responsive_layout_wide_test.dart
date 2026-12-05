import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_list_section.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/domain/models/home_recommendation_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendation_card_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_recommendation_view_model.dart';

void main() {
  group('ResponsiveLayout breakpoints', () {
    test('mobile, tablet and desktop widths resolve correctly', () {
      expect(ResponsiveLayout.fromWidth(360), ScreenType.mobile);
      expect(ResponsiveLayout.fromWidth(599), ScreenType.mobile);
      expect(ResponsiveLayout.fromWidth(600), ScreenType.tablet);
      expect(ResponsiveLayout.fromWidth(1023), ScreenType.tablet);
      expect(ResponsiveLayout.fromWidth(1024), ScreenType.desktop);
    });

    test('two-pane content starts at 900, not 600', () {
      expect(ResponsiveLayout.isTwoPaneWidth(600), isFalse);
      expect(ResponsiveLayout.isTwoPaneWidth(899), isFalse);
      expect(ResponsiveLayout.isTwoPaneWidth(900), isTrue);
      expect(
        ResponsiveLayout.fromConstraints(const BoxConstraints(maxWidth: 850)),
        ScreenType.tablet,
      );
    });

    test('side panel width stays usable inside the same pane', () {
      expect(ResponsiveLayout.sidePanelWidth(720), 320);
      expect(ResponsiveLayout.sidePanelWidth(900), 378);
      expect(ResponsiveLayout.sidePanelWidth(1440), 420);
    });

    test('map preview grows with width', () {
      expect(ResponsiveLayout.mapPreviewHeight(360), 170);
      expect(ResponsiveLayout.mapPreviewHeight(600), 200);
      expect(ResponsiveLayout.mapPreviewHeight(900), 240);
      expect(ResponsiveLayout.mapPreviewHeight(1200), 280);
    });

    test('grid columns can be resolved from a pane width', () {
      expect(ResponsiveLayout.gridColumnsFor(500, tablet: 2, desktop: 3), 1);
      expect(ResponsiveLayout.gridColumnsFor(800, tablet: 2, desktop: 3), 2);
      expect(ResponsiveLayout.gridColumnsFor(1200, tablet: 2, desktop: 3), 3);
    });
  });

  group('wide layout widgets', () {
    final card = HomeRecommendationCard(
      item: const DestinationItem(
        id: 'responsive-test',
        title: 'Candi Prambanan',
        location: 'Klaten, Jawa Tengah',
        rating: 4.8,
        xpReward: 150,
        imagePath: '',
        category: 'Budaya',
      ),
      isOpen: true,
      isHiddenGem: true,
    );

    for (final size in const [
      Size(600, 900),
      Size(768, 1024),
      Size(1024, 768),
      Size(1440, 900),
    ]) {
      testWidgets('card renders without overflow at $size', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: size.width >= 900 ? 280 : 198,
                  height: size.width >= 900 ? 345 : 244,
                  child: HomeRecommendationCardWidget(
                    card: card,
                    isFavorite: false,
                    widthOverride: double.infinity,
                    heightOverride: double.infinity,
                    onTap: () {},
                    onFavoriteTap: () {},
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('ResponsiveCenter refuses to stretch past max width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ResponsiveCenter(
              maxWidth: 720,
              child: SizedBox(
                key: ValueKey('content'),
                width: double.infinity,
                height: 100,
              ),
            ),
          ),
        ),
      );

      final width = tester.getSize(find.byKey(const ValueKey('content'))).width;
      expect(width, 720);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home recommendations switch to a grid on wide panes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const items = [
        DestinationItem(
          id: 'grid-test-1',
          title: 'Candi Prambanan',
          location: 'Klaten',
          rating: 4.8,
          xpReward: 150,
          imagePath: '',
          category: 'Budaya',
        ),
      ];

      final scope = ProviderScope(
        overrides: [
          homeRecommendationCardsProvider.overrideWith(
            (ref, query) => [
              HomeRecommendationCard(item: items.first, isOpen: true),
            ],
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HomeRecommendationsWidget(items: items),
            ),
          ),
        ),
      );

      await tester.pumpWidget(scope);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('home-reco-grid')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('event list becomes two columns on desktop without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      EventLocation location(int i) => EventLocation(
        id: 'loc-$i',
        name: 'Lokasi Event $i',
        region: 'Semarang, Jawa Tengah',
        hint: 'Cari patung di dekat alun-alun dan pindai kode QR.',
        photoAsset: '',
        status: EventKeyStatus.available,
        orderIndex: i,
        totalLocations: 4,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 600,
              child: EventListSection(
                locations: [for (var i = 1; i <= 4; i++) location(i)],
                currentUserEntry: const EventLeaderboardEntry(
                  rank: 1,
                  name: 'Explorer',
                  initials: 'EX',
                  keysCount: 0,
                  locationsCompleted: 0,
                ),
                onScan: (_) {},
                onOpenLeaderboard: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Lokasi Event 1'), findsOneWidget);
      expect(find.text('Lokasi Event 4'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ResponsiveBuilder reports pane width, not window width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      ScreenType? innerType;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 640,
                child: ResponsiveBuilder(
                  builder: (context, type, constraints) {
                    innerType = type;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        ),
      );

      expect(innerType, ScreenType.tablet);
    });
  });
}
