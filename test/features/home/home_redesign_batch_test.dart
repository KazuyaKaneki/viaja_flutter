import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/daily_mission_reward_dialog.dart';
import 'package:viaja_app/core/widgets/daily_mission_section.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';
import 'package:viaja_app/features/home/domain/models/home_recommendation_card.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/home/presentation/view_models/daily_mission_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_check_in_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendation_card_widget.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

class _FakeHomeArrivalNotifier extends HomeArrivalViewModel {
  final HomeArrival _arrival;

  _FakeHomeArrivalNotifier(this._arrival);

  @override
  HomeArrival build() => _arrival;
}

class _FakeStreakNotifier extends StreakViewModel {
  final int _currentStreak;

  _FakeStreakNotifier(this._currentStreak);

  @override
  StreakState build() {
    final now = DateTime(2026, 12, 2);
    return StreakState(
      data: StreakData(
        currentStreak: _currentStreak,
        recordStreak: _currentStreak,
        activeSince: now,
        lastActiveDate: now,
        activeDays: {now},
        milestones: const [],
        shieldsUsed: 0,
        dailyXpReward: 25,
      ),
      now: now,
      visibleMonth: now,
    );
  }
}

class _FakeNotificationNotifier extends NotificationViewModel {
  final int _unreadCount;

  _FakeNotificationNotifier(this._unreadCount);

  @override
  NotificationState build() => NotificationState(
    items: [
      for (var i = 0; i < _unreadCount; i++)
        NotificationItem(
          id: 'n-$i',
          title: 'Notif $i',
          message: 'Msg $i',
          timeAgo: '1 mnt lalu',
          category: NotificationCategory.semua,
          isUnread: true,
        ),
    ],
  );

  @override
  Future<void> refresh() async {}
}

class _FakeUserProgressNotifier extends UserProgressNotifier {
  final UserProgress _progress;

  _FakeUserProgressNotifier(this._progress);

  @override
  UserProgress build() => _progress;
}

void _useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Home Header H6', () {
    for (final viewport in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(430, 932),
    ]) {
      testWidgets(
        'renders H6 header cleanly without overflow at ${viewport.width.toInt()}px',
        (tester) async {
          _useViewport(tester, viewport);
          final container = ProviderContainer(
            overrides: [
              notificationViewModelProvider.overrideWith(
                () => _FakeNotificationNotifier(3),
              ),
              userProgressProvider.overrideWith(
                () => _FakeUserProgressNotifier(
                  const UserProgress(
                    level: 4,
                    currentXp: 1745,
                    nextLevelXp: 1750,
                    totalXp: 1745,
                  ),
                ),
              ),
            ],
          );
          addTearDown(container.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const MaterialApp(home: Scaffold(body: HomeHeaderWidget())),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Viaja'), findsOneWidget);
          expect(find.text('Halo Penjelajah!'), findsOneWidget);
          expect(find.text('Lvl 4'), findsOneWidget);
          expect(find.text('1.745/1.750 XP'), findsOneWidget);
          expect(
            find.byKey(const ValueKey('home-header-avatar')),
            findsOneWidget,
          );
          expect(find.byType(AppSearchBar), findsOneWidget);
          expect(find.text('3'), findsOneWidget);
        },
      );
    }

    testWidgets('tapping H6 search bar opens SearchEntryView', (tester) async {
      _useViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: Scaffold(body: HomeHeaderWidget()))),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cari destinasi, waypoint, atau event...'));
      await tester.pumpAndSettle();

      expect(find.byType(SearchEntryView), findsOneWidget);
    });
  });

  group('Rekomendasi R2 — Poster Cards', () {
    const trendingCard = HomeRecommendationCard(
      item: DestinationItem(
        id: 'prambanan',
        title: 'Candi Prambanan',
        location: 'Sleman, DIY',
        rating: 4.8,
        xpReward: 150,
        imagePath: '',
        category: 'Wisata Budaya',
      ),
      isOpen: true,
      trendingRank: 1,
    );

    const hiddenGemCard = HomeRecommendationCard(
      item: DestinationItem(
        id: 'curug-cikaso',
        title: 'Curug Cikaso',
        location: 'Sukabumi',
        rating: 4.7,
        xpReward: 120,
        imagePath: '',
        category: 'Alam',
      ),
      isOpen: false,
      isHiddenGem: true,
      isVisited: true,
    );

    for (final viewport in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(430, 932),
    ]) {
      testWidgets(
        'poster card renders cleanly at ${viewport.width.toInt()}px',
        (tester) async {
          _useViewport(tester, viewport);
          var favCount = 0;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  height: HomeRecommendationCardWidget.height,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      HomeRecommendationCardWidget(
                        card: trendingCard,
                        isFavorite: false,
                        onTap: () {},
                        onFavoriteTap: () => favCount++,
                      ),
                      const SizedBox(width: 12),
                      HomeRecommendationCardWidget(
                        card: hiddenGemCard,
                        isFavorite: true,
                        onTap: () {},
                        onFavoriteTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          final cardSize = tester.getSize(
            find.byKey(const ValueKey('home-reco-card-prambanan')),
          );
          expect(cardSize.width, 198);
          expect(cardSize.height, 244);

          expect(find.text('#1 Trending'), findsOneWidget);
          expect(find.text('Hidden Gem'), findsOneWidget);
          expect(find.text('Dikunjungi'), findsOneWidget);
          expect(find.text('Buka'), findsOneWidget);
          expect(find.text('Tutup'), findsOneWidget);
          expect(find.text('4.8'), findsOneWidget);
          expect(find.text('+150 XP'), findsOneWidget);

          await tester.tap(
            find.byKey(const ValueKey('home-reco-favorite-prambanan')),
          );
          expect(favCount, 1);
        },
      );
    }
  });

  group('Destinasi Hero D1 — All 3 States', () {
    const sampleArrival = HomeArrival(
      destinationId: 'kawah-putih',
      destinationName: 'Kawah Putih Ciwidey',
      photoAsset: '',
      xpReward: 150,
      distanceLabel: '17 m',
      travelLabel: 'Jalan kaki 1 mnt',
      openUntilLabel: 'Buka 24 jam',
      categoryLabel: 'Wisata Alam',
    );

    for (final viewport in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(430, 932),
    ]) {
      testWidgets(
        'renders State 1, State 2, and State 3 without overflow at ${viewport.width.toInt()}px',
        (tester) async {
          _useViewport(tester, viewport);

          // State 1: Navigating
          final c1 = ProviderContainer(
            overrides: [
              homeArrivalViewModelProvider.overrideWith(
                () => _FakeHomeArrivalNotifier(
                  sampleArrival.copyWith(isAtDestination: false),
                ),
              ),
            ],
          );
          addTearDown(c1.dispose);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: c1,
              child: const MaterialApp(
                home: Scaffold(body: SingleChildScrollView(child: HomeCheckInCard())),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const ValueKey('home-navigating-card')),
            findsOneWidget,
          );
          expect(find.text('TERDEKAT · 17 M'), findsOneWidget);
          expect(find.text('Wisata Alam'), findsOneWidget);
          expect(find.text('+150 XP'), findsOneWidget);
          expect(find.text('Kawah Putih Ciwidey'), findsOneWidget);
          expect(
            find.text('Jalan kaki 1 mnt  ·  Buka 24 jam'),
            findsOneWidget,
          );
          expect(find.text('Navigasi ke Lokasi'), findsOneWidget);

          // State 2: Pending Check-in
          final c2 = ProviderContainer(
            overrides: [
              streakViewModelProvider.overrideWith(
                () => _FakeStreakNotifier(4),
              ),
              homeArrivalViewModelProvider.overrideWith(
                () => _FakeHomeArrivalNotifier(
                  sampleArrival.copyWith(
                    isAtDestination: true,
                    isCheckedIn: false,
                  ),
                ),
              ),
            ],
          );
          addTearDown(c2.dispose);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: c2,
              child: const MaterialApp(
                home: Scaffold(body: SingleChildScrollView(child: HomeCheckInCard())),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const ValueKey('home-check-in-card')),
            findsOneWidget,
          );
          expect(find.text('KAMU SUDAH TIBA'), findsOneWidget);
          expect(find.text('Wisata Alam'), findsOneWidget);
          expect(find.text('Streak → 5 Hari'), findsOneWidget);
          expect(
            find.text('Scan QR di lokasi untuk klaim +150 XP'),
            findsOneWidget,
          );
          expect(find.text('Check-in'), findsOneWidget);

          // State 3: Completed Check-in
          final c3 = ProviderContainer(
            overrides: [
              homeArrivalViewModelProvider.overrideWith(
                () => _FakeHomeArrivalNotifier(
                  sampleArrival.copyWith(
                    isAtDestination: true,
                    isCheckedIn: true,
                  ),
                ),
              ),
            ],
          );
          addTearDown(c3.dispose);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: c3,
              child: const MaterialApp(
                home: Scaffold(body: SingleChildScrollView(child: HomeCheckInCard())),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(
            find.byKey(const ValueKey('home-check-in-done')),
            findsOneWidget,
          );
          expect(find.text('SUDAH CHECK-IN'), findsOneWidget);
          expect(find.text('Wisata Alam'), findsOneWidget);
          expect(find.text('+150 XP diterima'), findsOneWidget);
        },
      );
    }

    testWidgets(
      'empty arrival renders SizedBox.shrink and State 1 CTA focuses Exploration',
      (tester) async {
        _useViewport(tester, const Size(390, 844));
        final emptyContainer = ProviderContainer(
          overrides: [
            homeArrivalViewModelProvider.overrideWith(
              () => _FakeHomeArrivalNotifier(const HomeArrival.empty()),
            ),
          ],
        );
        addTearDown(emptyContainer.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: emptyContainer,
            child: const MaterialApp(home: Scaffold(body: HomeCheckInCard())),
          ),
        );
        expect(find.byKey(const ValueKey('home-navigating-card')), findsNothing);
        expect(find.byKey(const ValueKey('home-check-in-card')), findsNothing);

        final navContainer = ProviderContainer(
          overrides: [
            homeArrivalViewModelProvider.overrideWith(
              () => _FakeHomeArrivalNotifier(sampleArrival),
            ),
          ],
        );
        addTearDown(navContainer.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: navContainer,
            child: const MaterialApp(home: Scaffold(body: HomeCheckInCard())),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('home-navigating-button')));
        await tester.pump();
        expect(
          navContainer.read(explorationFocusDestinationProvider),
          'kawah-putih',
        );
        expect(navContainer.read(homeViewModelProvider).selectedNavIndex, 1);
      },
    );
  });

  group('Popup M1A & M2A — Minimalist Daily Mission Reward', () {
    for (final viewport in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(430, 932),
    ]) {
      testWidgets(
        'M1A & M2A render cleanly without overflow at ${viewport.width.toInt()}px',
        (tester) async {
          _useViewport(tester, viewport);

          // M1A: Daily progress (2/3)
          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: DailyMissionRewardDialog(
                  missionTitle: 'Beri 3 suka',
                  xpAwarded: 15,
                  bonusXp: 0,
                  completedCount: 2,
                  totalCount: 3,
                  previousProgress: UserProgress(
                    level: 4,
                    currentXp: 1745,
                    nextLevelXp: 1900,
                    totalXp: 1745,
                  ),
                  currentProgress: UserProgress(
                    level: 4,
                    currentXp: 1760,
                    nextLevelXp: 1900,
                    totalXp: 1760,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('PROGRES HARIAN · 2/3'), findsOneWidget);
          expect(find.text('+15 XP'), findsOneWidget);
          expect(find.text('Beri 3 suka selesai'), findsOneWidget);
          expect(find.text('Level 4'), findsOneWidget);
          expect(find.text('1.760 / 1.900 XP'), findsOneWidget);
          expect(find.text('1 misi lagi untuk bonus +100 XP'), findsOneWidget);
          expect(find.text('Lanjutkan'), findsOneWidget);

          // M2A: All completed + level transition hint
          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: DailyMissionRewardDialog(
                  missionTitle: 'Bagikan 1 postingan',
                  xpAwarded: 25,
                  bonusXp: 100,
                  completedCount: 3,
                  totalCount: 3,
                  previousProgress: UserProgress(
                    level: 4,
                    currentXp: 1760,
                    nextLevelXp: 1900,
                    totalXp: 1760,
                  ),
                  currentProgress: UserProgress(
                    level: 4,
                    currentXp: 1885,
                    nextLevelXp: 1900,
                    totalXp: 1885,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('MISI HARIAN SELESAI · 3/3'), findsOneWidget);
          expect(find.text('+125 XP'), findsOneWidget);
          expect(find.text('Misi +25 XP  ·  Bonus +100 XP'), findsOneWidget);
          expect(find.text('Level 4 → 5'), findsOneWidget);
          expect(find.text('1.885 / 1.900 XP'), findsOneWidget);
          expect(find.text('15 XP lagi menuju Level 5'), findsOneWidget);
          expect(find.text('Selesai'), findsOneWidget);
        },
      );
    }

    testWidgets(
      'claiming mission in DailyMissionSection opens M1A on progress and M2A on all completed',
      (tester) async {
        _useViewport(tester, const Size(390, 844));
        var claimedFirst = false;
        var claimedSecond = false;

        final mockClient = MockClient((request) async {
          final path = request.url.path;
          if (path == '/api/gamification/daily-missions/m-1/claim') {
            claimedFirst = true;
            return http.Response(
              jsonEncode({
                'data': {
                  'mission_id': 'm-1',
                  'xp_awarded': 15,
                  'bonus_xp': 0,
                  'total_xp': 15,
                },
                'message': 'ok',
              }),
              200,
            );
          }
          if (path == '/api/gamification/daily-missions/m-2/claim') {
            claimedSecond = true;
            return http.Response(
              jsonEncode({
                'data': {
                  'mission_id': 'm-2',
                  'xp_awarded': 25,
                  'bonus_xp': 100,
                  'total_xp': 140,
                },
                'message': 'ok',
              }),
              200,
            );
          }
          if (path == '/api/gamification/daily-missions') {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 'm-1',
                    'title': 'Beri 3 suka',
                    'subtitle': 'Sub 1',
                    'xp_reward': 15,
                    'is_completed': true,
                    'is_claimed': claimedFirst,
                    'current_progress': 3,
                    'target_progress': 3,
                    'action_text': 'Klaim',
                    'type': 'stamp',
                  },
                  {
                    'id': 'm-2',
                    'title': 'Bagikan 1 postingan',
                    'subtitle': 'Sub 2',
                    'xp_reward': 25,
                    'is_completed': true,
                    'is_claimed': claimedSecond,
                    'current_progress': 1,
                    'target_progress': 1,
                    'action_text': 'Klaim',
                    'type': 'share',
                  },
                ],
                'message': 'ok',
              }),
              200,
            );
          }
          if (path == '/api/me/stats') {
            final xp = claimedSecond ? 140 : (claimedFirst ? 15 : 0);
            return http.Response(
              jsonEncode({
                'data': {
                  'level': 1,
                  'xp_in_level': xp,
                  'xp_for_level': 200,
                  'total_xp': xp,
                  'weekly_xp': xp,
                },
                'message': 'ok',
              }),
              200,
            );
          }
          return http.Response(jsonEncode({'data': {}, 'message': 'ok'}), 200);
        });

        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            apiClientProvider.overrideWithValue(
              ApiClient(client: mockClient, baseUrl: 'http://fake.local'),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
        await container.read(dailyMissionProvider.notifier).refresh();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(body: SingleChildScrollView(child: DailyMissionSection())),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // First claim -> M1A popup
        await tester.tap(find.byKey(const ValueKey('daily-mission-claim-m-1')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('daily-mission-reward-dialog')),
          findsOneWidget,
        );
        expect(find.text('PROGRES HARIAN · 1/2'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('daily-mission-reward-dialog')),
            matching: find.text('+15 XP'),
          ),
          findsOneWidget,
        );
        expect(find.text('Beri 3 suka selesai'), findsOneWidget);
        expect(find.text('Lanjutkan'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('daily-mission-reward-cta')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('daily-mission-reward-dialog')),
          findsNothing,
        );

        // Second claim -> M2A popup
        await tester.tap(find.byKey(const ValueKey('daily-mission-claim-m-2')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('daily-mission-reward-dialog')),
          findsOneWidget,
        );
        expect(find.text('MISI HARIAN SELESAI · 2/2'), findsOneWidget);
        expect(find.text('+125 XP'), findsOneWidget);
        expect(find.text('Misi +25 XP  ·  Bonus +100 XP'), findsOneWidget);
        expect(find.text('Selesai'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('daily-mission-reward-cta')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('daily-mission-reward-dialog')),
          findsNothing,
        );
      },
    );
  });
}
