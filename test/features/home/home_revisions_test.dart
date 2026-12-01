import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/profile/domain/models/profile_style.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_style_view_model.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/widgets/daily_mission_section.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_recommendation_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_almost_unlocked_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';

void main() {
  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pump(WidgetTester tester, Widget child) async {
    useTallView(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  final nearbyItems = HomeRecommendationsWidget.catalogItems(
    DestinationCatalog.nearbyRecommendationIds,
  );

  List<String> visibleCardIds(WidgetTester tester) {
    return tester
        .widgetList<InkWell>(
          find.byWidgetPredicate((w) {
            final key = w.key;
            return w is InkWell &&
                key is ValueKey<String> &&
                key.value.startsWith('home-reco-card-');
          }),
        )
        .map(
          (w) => (w.key! as ValueKey<String>).value.replaceFirst(
            'home-reco-card-',
            '',
          ),
        )
        .toList();
  }

  group('Misi Harian card', () {
    testWidgets(
      'bonus row directly follows the last mission row even with safe-area insets',
      (tester) async {
        useTallView(tester);
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(1080, 2400),
                  padding: EdgeInsets.only(top: 47, bottom: 34),
                ),
                child: Scaffold(
                  body: SingleChildScrollView(child: DailyMissionSection()),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bagikan 1 postingan'), findsOneWidget);
        final rowsBottom = tester
            .getBottomLeft(find.byKey(const Key('daily_mission_rows')))
            .dy;
        final bonusTop = tester
            .getTopLeft(find.byKey(const Key('daily_mission_bonus_row')))
            .dy;
        expect(bonusTop - rowsBottom, 12);

        final lastRowBottom = tester
            .getBottomLeft(find.text('Ceritakan perjalananmu ke Feeds'))
            .dy;
        expect(bonusTop - lastRowBottom, lessThan(24));
      },
    );
  });

  group('Hampir Terbuka badge', () {
    testWidgets(
      'shows the profile badge with progress and opens badge detail',
      (tester) async {
        await pump(
          tester,
          const SingleChildScrollView(child: HomeAlmostUnlockedWidget()),
        );

        expect(find.text('Hampir Terbuka'), findsOneWidget);
        expect(find.text('Penjelajah Jawa Tengah'), findsOneWidget);
        expect(find.text('10/12'), findsOneWidget);
        expect(
          find.text('Kunjungi 2 destinasi lagi untuk membuka lencana ini.'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('home_almost_unlocked_badge_emblem')),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.map_rounded), findsOneWidget);
        expect(find.byIcon(Icons.lock_open_rounded), findsNothing);

        await tester.tap(find.byKey(const Key('home_almost_unlocked_card')));
        await tester.pumpAndSettle();
        expect(find.byType(BadgeDetailSheet), findsOneWidget);
        expect(find.text('Jawa Tengah Penjelajah'), findsOneWidget);
      },
    );
  });

  group('Koleksi Lencana counts', () {
    test(
      'collection stats are computed from data and include the new badge',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final state = container.read(profileViewModelProvider);

        final badge = state.badgeById(
          ProfileRepository.jawaTengahExplorerBadgeId,
        )!;
        expect(badge.category, BadgeCategory.regional);
        expect(badge.isUnlocked, isFalse);
        expect(badge.progressLabel, '10/12');
        expect(badge.remainingProgress, 2);

        final all = state.badgeCollectionStats(BadgeCategory.all);
        expect(all.total, 64);
        expect(all.unlocked, 30);
        expect(state.badgeCollectionStats(BadgeCategory.mission).total, 6);
        expect(state.badgeCollectionStats(BadgeCategory.rareAndEvent).total, 8);
        expect(state.badgeCollectionStats(BadgeCategory.unesco).total, 6);
        expect(state.badgeCollectionStats(BadgeCategory.regional).total, 1);
        expect(state.listedBadgeStats(BadgeCategory.unesco).unlocked, 1);
      },
    );

    testWidgets('badges list shows computed totals and locked progress', (
      tester,
    ) async {
      final container = await pump(tester, const BadgesListView());
      container
          .read(profileStyleProvider.notifier)
          .setStyle(ProfileStyle.classic);
      await tester.pumpAndSettle();

      expect(find.text('Semua (64)'), findsOneWidget);
      expect(find.text('Misi (6)'), findsOneWidget);
      expect(find.text('Koleksi Terbuka'), findsNothing);
      expect(find.textContaining('Total Lencana Terbuka'), findsNothing);
      expect(find.text('Langka & Event (8)'), findsOneWidget);
      expect(find.text('UNESCO (6)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(
          const ValueKey(
            'badge-card-${ProfileRepository.jawaTengahExplorerBadgeId}',
          ),
        ),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Penjelajah Wilayah'), findsOneWidget);
      expect(find.text('0/1 Terbuka'), findsOneWidget);
      expect(find.text('10/12'), findsWidgets);
      expect(find.text('Wilayah (1)'), findsOneWidget);
    });
  });

  group('Rekomendasi Wisata filters', () {
    testWidgets('category chips are replaced by region selector and filters', (
      tester,
    ) async {
      await pump(
        tester,
        SingleChildScrollView(
          child: HomeRecommendationsWidget(items: nearbyItems),
        ),
      );

      for (final label in ['Alam', 'Budaya', 'Bahari', 'Kuliner']) {
        expect(find.text(label), findsNothing);
      }
      expect(find.text('WILAYAH'), findsOneWidget);
      expect(find.text('Semua Wilayah'), findsOneWidget);
      expect(find.text('Terdekat'), findsOneWidget);
      expect(find.text('Populer'), findsOneWidget);
      expect(find.text('Urutan: Jarak'), findsOneWidget);
      expect(find.text('Favorit'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('home-reco-chip-visited')),
          matching: find.text('Sudah Dikunjungi'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('home-reco-chip-hidden-gems')),
          matching: find.text('Hidden Gems'),
        ),
        findsOneWidget,
      );
      expect(visibleCardIds(tester).length, 4);
    });

    testWidgets('sub-filters, tabs and region change the cards', (
      tester,
    ) async {
      final container = await pump(
        tester,
        SingleChildScrollView(
          child: HomeRecommendationsWidget(items: nearbyItems),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey('home-reco-chip-hidden-gems')),
      );
      await tester.pumpAndSettle();
      expect(visibleCardIds(tester), [DestinationCatalog.curugLaweBenowoId]);

      await tester.tap(
        find.byKey(const ValueKey('home-reco-chip-hidden-gems')),
      );
      await tester.tap(find.byKey(const ValueKey('home-reco-chip-visited')));
      await tester.pumpAndSettle();
      expect(visibleCardIds(tester).toSet(), {
        DestinationCatalog.lawangSewuId,
        DestinationCatalog.curugLaweBenowoId,
        DestinationCatalog.candiGedongSongoId,
      });
      await tester.tap(find.byKey(const ValueKey('home-reco-chip-visited')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home-reco-tab-popular')));
      await tester.pumpAndSettle();
      expect(find.text('Urutan: Jarak'), findsNothing);
      expect(
        visibleCardIds(tester).first,
        DestinationCatalog.kotaLamaSemarangId,
      );

      await tester.tap(find.byKey(const ValueKey('home-reco-chip-favorite')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-reco-empty')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home-reco-chip-favorite')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(
          const ValueKey(
            'home-reco-favorite-${DestinationCatalog.lawangSewuId}',
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('home-reco-chip-favorite')));
      await tester.pumpAndSettle();
      expect(visibleCardIds(tester), [DestinationCatalog.lawangSewuId]);
      await tester.tap(find.byKey(const ValueKey('home-reco-chip-favorite')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home-reco-wilayah')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('home-region-dropdown')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('home-region-option-magelang')),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('home-reco-wilayah')),
          matching: find.text('Magelang, Jawa Tengah'),
        ),
        findsOneWidget,
      );
      final magelangIds = visibleCardIds(tester);
      expect(magelangIds, contains(DestinationCatalog.candiBorobudurId));
      expect(magelangIds, isNot(contains(DestinationCatalog.lawangSewuId)));
      expect(
        container.read(homeRecommendationViewModelProvider).selectedRegion?.id,
        'magelang',
      );

      await tester.tap(find.byKey(const ValueKey('home-reco-wilayah')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('home-region-option-semarang')),
      );
      await tester.pumpAndSettle();
      final semarangIds = visibleCardIds(tester);
      expect(semarangIds, contains(DestinationCatalog.lawangSewuId));
      expect(
        semarangIds,
        isNot(contains(DestinationCatalog.candiBorobudurId)),
      );
    });

    test('nearest tab sorts by rating and xp when selected', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(
        homeRecommendationViewModelProvider.notifier,
      );
      final query = HomeRecommendationQuery(nearbyItems);

      viewModel.selectRegion(
        const RegionItem(
          id: 'semarang',
          name: 'Semarang, Jawa Tengah',
          shortName: 'Semarang',
          missionCount: 4,
        ),
      );
      viewModel.setSortBy(HomeRecommendationSort.xp);
      final byXp = container.read(homeRecommendationResultsProvider(query));
      expect(byXp.length, 4);
      for (var i = 1; i < byXp.length; i++) {
        expect(byXp[i - 1].xpReward >= byXp[i].xpReward, isTrue);
      }

      viewModel.setSortBy(HomeRecommendationSort.rating);
      final byRating = container.read(homeRecommendationResultsProvider(query));
      expect(byRating.first.id, DestinationCatalog.curugLaweBenowoId);
    });
  });

  group('Event naming', () {
    test('notification uses the event name from the event repository', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final eventTitle = container
          .read(eventViewModelProvider)
          .activeBabak
          .title;
      expect(eventTitle, 'Berburu Cahaya Timur');

      final item = container.read(notificationViewModelProvider).itemById('2')!;
      expect(item.title, 'Event Dimulai: Berburu Cahaya Timur');
      expect(item.placeName, eventTitle);
      expect(item.title.contains('Lawe'), isFalse);
    });

    testWidgets('home event banner reads title and round from event state', (
      tester,
    ) async {
      await pump(
        tester,
        SingleChildScrollView(child: HomeEventBannerWidget(onAction: () {})),
      );
      expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
      expect(find.text('Jejak Nusantara'), findsOneWidget);
      expect(find.textContaining('Babak'), findsNothing);
    });
  });

  group('Nadia Salsabila follower sync', () {
    test('Nadia is a follower with the notification handle and level', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final profile = container.read(profileViewModelProvider);
      final nadia = profile.followers.firstWhere((u) => u.id == 'user-nadia');
      final notification = container
          .read(notificationViewModelProvider)
          .itemById('3')!;

      expect(nadia.name, notification.actorName);
      expect(nadia.handle, notification.actorHandle);
      expect(nadia.level, notification.actorLevel);
      expect(nadia.hasAvatar, isFalse);
      expect(nadia.initials, 'NS');
      expect(profile.following.any((u) => u.id == 'user-nadia'), isFalse);
    });

    test('follow back from notification and profile share one state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final followingBefore = container
          .read(profileViewModelProvider)
          .userProfile
          .followingCount;

      container
          .read(notificationViewModelProvider.notifier)
          .toggleFollowBack('user-nadia');
      var profile = container.read(profileViewModelProvider);
      expect(profile.following.any((u) => u.id == 'user-nadia'), isTrue);
      expect(profile.userProfile.followingCount, followingBefore + 1);
      expect(
        container
            .read(notificationViewModelProvider)
            .isFollowedBack('user-nadia'),
        isTrue,
      );

      container
          .read(profileViewModelProvider.notifier)
          .toggleFollow('user-nadia');
      profile = container.read(profileViewModelProvider);
      expect(profile.following.any((u) => u.id == 'user-nadia'), isFalse);
      expect(
        container
            .read(notificationViewModelProvider)
            .isFollowedBack('user-nadia'),
        isFalse,
      );
    });

    testWidgets('followers list shows Nadia with an initials avatar', (
      tester,
    ) async {
      useTallView(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(profileViewModelProvider.notifier)
          .setFollowTab(FollowTab.followers);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: FollowersView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nadia Salsabila'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('follower-initials-user-nadia')),
        findsOneWidget,
      );
      expect(find.text('NS'), findsOneWidget);
    });
  });
}
