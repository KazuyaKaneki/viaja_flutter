import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/geo/geo_search_history.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/widgets/daily_mission_section.dart';
import 'package:viaja_app/features/auth/data/repositories/session_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_ui.dart';

void main() {
  group('P3 & P4 functional & generalization fixes', () {
    test('ApiClient.getAllPages supports nested data.data pagination', () async {
      final client = ApiClient(
        client: MockClient((request) async {
          final page = int.tryParse(request.url.queryParameters['page'] ?? '1') ?? 1;
          if (page == 1) {
            return http.Response(
              jsonEncode({
                'data': {
                  'data': [
                    {'id': 1, 'name': 'Spot A'},
                  ],
                  'last_page': 2,
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'data': {
                'data': [
                  {'id': 2, 'name': 'Spot B'},
                ],
                'last_page': 2,
              },
            }),
            200,
          );
        }),
      );

      final all = await client.getAllPages('/api/destinations');
      expect(all.length, 2);
      expect(all.map((e) => e['id']), [1, 2]);
    });

    test('FeedsRemoteRepository handles meta.last_page and nested data.data', () async {
      final client = ApiClient(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'data': {
                'data': [
                  {
                    'id': 10,
                    'caption': 'Post uji',
                    'user': {'id': 2, 'name': 'Tester', 'username': 'tester'},
                  },
                ],
              },
              'meta': {'last_page': 3},
            }),
            200,
          );
        }),
      );

      final repo = FeedsRemoteRepository(FeedsApiService(client));
      final page = await repo.fetchPostPage(page: 1);
      expect(page.posts.length, 1);
      expect(page.posts.first.id, '10');
      expect(page.hasNextPage, isTrue);
    });

    test('RemoteDestination.fromJson parses info when difficulty or best_time exists', () {
      final dest = RemoteDestination.fromJson({
        'id': 5,
        'name': 'Puncak Uji',
        'difficulty': 'Menantang',
        'best_time': 'Pagi hari',
      });
      expect(dest.info, isNotNull);
      expect(dest.info?.difficulty, 'Menantang');
      expect(dest.info?.bestTime, 'Pagi hari');
    });

    test('GeoSearchHistoryNotifier clear prevents stale _load from restoring entries', () async {
      SharedPreferences.setMockInitialValues({
        GeoSearchHistoryNotifier.storageKey: jsonEncode([
          {'name': 'Spot Lama', 'latitude': -7.0, 'longitude': 110.0},
        ]),
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(geoSearchHistoryProvider);
      await container.read(geoSearchHistoryProvider.notifier).clear();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(container.read(geoSearchHistoryProvider), isEmpty);
    });

    test('ExplorationActiveMissionState.currentWaypointOrNull handles empty list safely', () {
      const state = ExplorationActiveMissionState();
      expect(state.currentWaypointOrNull, isNull);
    });

    test('ProfileState.almostUnlockedBadge picks closest in-progress server badge dynamically', () {
      final base = ProfileState(
        userProfile: const UserProfile(
          id: '1',
          name: 'Explorer',
          username: 'explorer',
          email: 'e@viaja.com',
          bio: '',
          domicile: '',
          avatarPath: '',
          coverPath: '',
        ),
        badges: const [
          ProfileBadge(
            id: '1',
            name: 'Rendah',
            subtitle: '',
            location: '',
            description: '',
            category: BadgeCategory.mission,
            xpReward: 100,
            isUnlocked: false,
            progressCurrent: 1,
            progressTarget: 10,
          ),
          ProfileBadge(
            id: '42',
            name: 'Hampir Terbuka Server',
            subtitle: '',
            location: '',
            description: '',
            category: BadgeCategory.regional,
            xpReward: 200,
            isUnlocked: false,
            progressCurrent: 9,
            progressTarget: 10,
          ),
        ],
        badgeCatalogExtras: const [],
        photos: const [],
        followers: const [],
        following: const [],
        destinations: const [],
      );

      expect(base.almostUnlockedBadge?.id, '42');
      expect(base.almostUnlockedBadge?.name, 'Hampir Terbuka Server');
    });

    test('DailyMissionSection.dailyResetLabel computes dynamic WIB countdown', () {
      // 18:00 UTC == 01:00 WIB -> 23 hours until next WIB midnight
      final label = DailyMissionSection.dailyResetLabel(
        DateTime.utc(2026, 12, 2, 18, 0),
      );
      expect(label, 'Reset 23j lagi');

      // 16:30 UTC == 23:30 WIB -> < 1 hour left
      final soon = DailyMissionSection.dailyResetLabel(
        DateTime.utc(2026, 12, 2, 16, 30),
      );
      expect(soon, 'Reset < 1j lagi');
    });

    test('FeedsViewModel badge-only publishPost uploads in-memory PNG bytes and destinationId', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      String? capturedPath;
      String? capturedBody;
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/api/posts') && request.method == 'POST') {
          capturedPath = request.url.path;
          capturedBody = utf8.decode(request.bodyBytes, allowMalformed: true);
          return http.Response(
            jsonEncode({
              'data': {
                'id': 99,
                'caption': 'Badge post',
                'location': 'Lokasi Uji',
                'image_url': '/storage/posts/badge-post.png',
                'user': {'id': 1, 'name': 'User', 'username': 'user'},
              },
            }),
            201,
          );
        }
        return http.Response(jsonEncode({'data': []}), 200);
      });

      final container = ProviderContainer(
        overrides: [
          sessionRepositoryProvider.overrideWithValue(
            SessionRepository(prefs, InMemorySecureTokenStorage()),
          ),
          apiClientProvider.overrideWithValue(ApiClient(client: mockClient)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(sessionProvider.future);
      await container.read(sessionProvider.notifier).signIn(
            const AuthResult(
              accessToken: 'tok-user',
              userId: '1',
              name: 'User',
              email: 'user@viaja.com',
              role: 'user',
            ),
          );

      final result = await container.read(feedsViewModelProvider.notifier).publishPost(
            caption: 'Meraih lencana!',
            location: 'Lokasi Uji',
            destinationId: '77',
          );

      expect(result.isSuccess, isTrue);
      expect(capturedPath, '/api/posts');
      expect(capturedBody, contains('badge-post.png'));
      expect(capturedBody, contains('77'));
    });

    testWidgets(
      'ContributorScaffold(requireAdmin: true) blocks contributor and allows admin',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [
            sessionRepositoryProvider.overrideWithValue(
              SessionRepository(prefs, InMemorySecureTokenStorage()),
            ),
            apiClientProvider.overrideWithValue(
              ApiClient(
                client: MockClient((_) async => http.Response('{"data":[]}', 200)),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container.read(sessionProvider.notifier).signIn(
              const AuthResult(
                accessToken: 'tok-contrib',
                userId: '2',
                name: 'Kontributor',
                email: 'c@viaja.com',
                role: 'contributor',
              ),
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: ContributorScaffold(
                title: 'Antrean Kurasi',
                requireAdmin: true,
                body: Text('RAHASIA ADMIN'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Akses Ditolak'), findsOneWidget);
        expect(find.text(adminForbiddenMessage), findsOneWidget);
        expect(find.text('RAHASIA ADMIN'), findsNothing);

        await container.read(sessionProvider.notifier).signIn(
              const AuthResult(
                accessToken: 'tok-admin',
                userId: '1',
                name: 'Admin',
                email: 'a@viaja.com',
                role: 'admin',
              ),
            );
        await tester.pumpAndSettle();

        expect(find.text('RAHASIA ADMIN'), findsOneWidget);
      },
    );
  });
}
