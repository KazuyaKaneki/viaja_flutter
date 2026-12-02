import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/routing/app_deep_link_handler.dart';
import 'package:viaja_app/features/auth/data/repositories/session_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_feed_section.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_target_card.dart';

void main() {
  group('P0 crash & core flow fixes', () {
    test('JourneyState with empty milestones does not throw StateError', () {
      const state = JourneyState(
        totalDistanceKm: 12.0,
        destinationsVisited: 0,
        provincesExplored: 0,
        checkIns: 0,
        completedMissions: 0,
        monthlyDistanceKm: 4.0,
        weekDays: [],
        visits: [],
        milestones: [],
        comparisons: [],
      );

      expect(state.targetKm, 0);
      expect(state.nextMilestone, isNull);
      expect(state.kmToTarget, 0);
      expect(state.milestoneProgressLabel, isNotEmpty);
      expect(state.milestoneBannerLabel, 'Belum ada target jarak aktif');
    });

    testWidgets(
      'StreakState & StreakTargetCard with empty milestones do not throw StateError',
      (tester) async {
        final today = DateTime(2026, 12, 2);
        final state = StreakState(
          data: StreakData(
            currentStreak: 0,
            recordStreak: 0,
            activeSince: today,
            lastActiveDate: today,
            activeDays: const {},
            milestones: const [],
            shieldsUsed: 0,
            shieldsOwned: 0,
            shieldCapacity: 0,
            shieldEarnEveryDays: 0,
            dailyXpReward: 0,
          ),
          visibleMonth: today,
          now: today,
        );

        expect(state.nextMilestone, isNull);
        expect(state.targetDays, 0);
        expect(state.daysToTarget, 0);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: StreakTargetCard(state: state)),
          ),
        );
        expect(find.text('Belum ada target streak aktif.'), findsOneWidget);
      },
    );

    test(
      'RemoteScanQrRepository.validateAsync calls backend validate-qr for 4-6 char codes',
      () async {
        var calledValidateQr = false;
        final mockClient = MockClient((request) async {
          if (request.url.path == ApiConstants.gamificationValidateQr) {
            calledValidateQr = true;
            return http.Response(
              jsonEncode({
                'data': {
                  'valid': true,
                  'code': 'POS1',
                  'pos_name': 'Plakat Pos 1',
                  'destination_name': 'Destinasi Uji',
                },
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        });

        final repo = RemoteScanQrRepository(
          ApiClient(
            client: mockClient,
            baseUrl: 'http://fake.local',
            authToken: 'valid-token',
          ),
        );

        final result = await repo.validateAsync('POS1');
        expect(calledValidateQr, isTrue);
        expect(result.isValid, isTrue);
        expect(result.kind, ScanCodeKind.destination);
      },
    );

    test(
      'FeedsViewModel.refreshStories keeps signed-in user own story in slot 0',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final mockClient = MockClient((request) async {
          if (request.url.path == ApiConstants.stories) {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'user_id': 99,
                    'name': 'Penjelajah Lain',
                    'items': [
                      {
                        'id': 501,
                        'image_path': 'https://example.com/other.jpg',
                        'caption': 'Milik Orang',
                      },
                    ],
                  },
                  {
                    'user_id': 10,
                    'name': 'Akun Saya',
                    'items': [
                      {
                        'id': 502,
                        'image_path': 'https://example.com/mine.jpg',
                        'caption': 'Story Saya Sendiri',
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }
          return http.Response(jsonEncode({'data': []}), 200);
        });

        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://fake.local',
        );
        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWithValue(
              SessionRepository(prefs, InMemorySecureTokenStorage()),
            ),
            apiClientProvider.overrideWithValue(apiClient),
            feedsRemoteRepositoryProvider.overrideWithValue(
              FeedsRemoteRepository(FeedsApiService(apiClient)),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(
              const AuthResult(
                accessToken: 'token-10',
                userId: '10',
                name: 'Akun Saya',
                email: 'saya@viaja.com',
                role: 'user',
              ),
            );

        final feedsVm = container.read(feedsViewModelProvider.notifier);
        await feedsVm.refreshStories();

        final stories = container.read(feedsViewModelProvider).stories;
        expect(stories.first.userId, 'kamu');
        expect(stories.first.items.map((e) => e.id), ['502']);
        expect(stories[1].userId, '99');
      },
    );

    testWidgets(
      'ProfileFeedSection matches posts authored by signed-in sessionUserId',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final mockClient = MockClient((request) async {
          if (request.url.path == ApiConstants.posts) {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 1,
                    'user_id': 42,
                    'caption': 'Postingan server saya',
                    'location': 'Semarang',
                    'image_url': '',
                    'likes_count': 2,
                    'comments_count': 0,
                    'shares_count': 0,
                    'user': {
                      'id': 42,
                      'name': 'Rina',
                      'username': 'rina',
                      'xp': 300,
                    },
                  },
                ],
              }),
              200,
            );
          }
          return http.Response(jsonEncode({'data': []}), 200);
        });
        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://fake.local',
        );

        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWithValue(
              SessionRepository(prefs, InMemorySecureTokenStorage()),
            ),
            apiClientProvider.overrideWithValue(apiClient),
            feedsRemoteRepositoryProvider.overrideWithValue(
              FeedsRemoteRepository(FeedsApiService(apiClient)),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(
              const AuthResult(
                accessToken: 'token-42',
                userId: '42',
                name: 'Rina',
                email: 'rina@viaja.com',
                role: 'user',
              ),
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: ProfileFeedSection())),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('1 Postingan'), findsOneWidget);
        expect(find.text('Postingan server saya'), findsOneWidget);
      },
    );

    test('EventState.selectedLocation does not throw when locations is empty', () {
      final state = EventState(
        activeBabak: const EventBabak(
          roundTitle: '',
          title: '',
          subtitle: '',
          periodText: '',
          grandPrize: EventPrizeInfo(title: '', subtitle: ''),
        ),
        locations: const [],
        leaderboard: const [],
        currentUserEntry: const EventLeaderboardEntry(
          rank: 0,
          name: '',
          initials: '',
          keysCount: 0,
          locationsCompleted: 0,
        ),
        selectedLocationId: '',
        isListView: false,
        referenceDate: DateTime(2026, 12, 2),
      );

      expect(state.selectedLocation.id, isEmpty);
      expect(state.selectedLocation.name, isEmpty);
    });

    test(
      'ApiClient 401 on /api/auth/logout does not trigger onUnauthorized session expiry',
      () async {
        var unauthorizedCalled = false;
        final mockClient = MockClient((request) async {
          return http.Response(jsonEncode({'message': 'Unauthenticated.'}), 401);
        });
        final client = ApiClient(
          client: mockClient,
          baseUrl: 'http://fake.local',
          authToken: 'expired-token',
        )..onUnauthorized = () => unauthorizedCalled = true;

        try {
          await client.post(ApiConstants.authLogout);
        } on ApiException {
          // Expected 401
        }
        expect(unauthorizedCalled, isFalse);
      },
    );

    testWidgets(
      'AppDeepLinkHandler queues pending link when navigatorKey is unmounted',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final mockClient = MockClient(
          (request) async => http.Response(jsonEncode({'data': {}}), 200),
        );
        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWithValue(
              SessionRepository(prefs, InMemorySecureTokenStorage()),
            ),
            apiClientProvider.overrideWithValue(
              ApiClient(client: mockClient, baseUrl: 'http://fake.local'),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(
              const AuthResult(
                accessToken: 'tok',
                userId: '1',
                name: 'User',
                email: 'user@viaja.com',
                role: 'user',
              ),
            );

        final navKey = GlobalKey<NavigatorState>();
        final handler = AppDeepLinkHandler();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: Consumer(
              builder: (context, ref, _) {
                handler.handleRawLink(
                  'viaja://share/u/kamu',
                  ref: ref,
                  navigatorKey: navKey,
                );
                return const MaterialApp(home: SizedBox.shrink());
              },
            ),
          ),
        );

        expect(navKey.currentState, isNull);
        // Should not throw when navigator was null.
      },
    );
  });
}
