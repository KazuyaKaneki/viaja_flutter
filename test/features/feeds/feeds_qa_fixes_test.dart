import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_location_resolver.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_post_xp_provider.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_add_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart'
    as history_models;
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

ExplorationDestination _dest({
  required String id,
  required String name,
  required double lat,
  required double lng,
  required String regionLabel,
  int checkInRadiusMeters = 100,
}) {
  return ExplorationDestination(
    id: id,
    name: name,
    category: ExplorationCategory.wisataBudaya,
    latitude: lat,
    longitude: lng,
    rating: 4.8,
    reviewCount: 100,
    xpReward: 150,
    isOpen: true,
    openingHours: '08:00 - 17:00',
    ticketPrice: 'Gratis',
    address: regionLabel,
    regionLabel: regionLabel,
    description: 'Desc',
    checkInRadiusMeters: checkInRadiusMeters,
  );
}

class _FixedServerMissionHistoryNotifier extends ServerMissionHistoryNotifier {
  @override
  List<history_models.CompletedMission>? build() => null;

  @override
  Future<bool> refresh() async {
    state = const [];
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('B-012 (D5, D6, D7): FeedCreatePostView & Location Resolver', () {
    test('D5: resolveFeedLocationFromState returns empty when GPS is off', () {
      final destinations = [
        _dest(
          id: 'lawang-sewu',
          name: 'Lawang Sewu',
          lat: -6.9839,
          lng: 110.4105,
          regionLabel: 'Semarang, Jawa Tengah',
        ),
      ];

      final denied = resolveFeedLocationFromState(
        const UserLocationState(access: LocationAccess.denied),
        destinations,
      );
      expect(denied.location, isEmpty);
      expect(denied.spot, isEmpty);
      expect(denied.hasGpsFix, isFalse);

      final serviceDisabled = resolveFeedLocationFromState(
        const UserLocationState(access: LocationAccess.serviceDisabled),
        destinations,
      );
      expect(serviceDisabled.location, isEmpty);
      expect(serviceDisabled.hasGpsFix, isFalse);
    });

    test(
      'D5: resolveFeedLocationFromState picks destination within check-in radius, else nearest region',
      () {
        final destinations = [
          _dest(
            id: 'lawang-sewu',
            name: 'Lawang Sewu',
            lat: -6.9839,
            lng: 110.4105,
            regionLabel: 'Semarang, Jawa Tengah',
            checkInRadiusMeters: 150,
          ),
          _dest(
            id: 'borobudur',
            name: 'Candi Borobudur',
            lat: -7.6079,
            lng: 110.2038,
            regionLabel: 'Magelang, Jawa Tengah',
            checkInRadiusMeters: 150,
          ),
        ];

        final atLawangSewu = resolveFeedLocationFromState(
          UserLocationState(
            access: LocationAccess.granted,
            fix: LocationFix(
              latitude: -6.9840,
              longitude: 110.4105,
              accuracyMeters: 10,
              timestamp: DateTime.now(),
              source: LocationSource.gps,
            ),
          ),
          destinations,
        );
        expect(atLawangSewu.hasGpsFix, isTrue);
        expect(atLawangSewu.location, 'Lawang Sewu, Semarang, Jawa Tengah');
        expect(atLawangSewu.spot, 'Spot: Lawang Sewu');
        expect(atLawangSewu.destinationName, 'Lawang Sewu');

        final inSemarangRegion = resolveFeedLocationFromState(
          UserLocationState(
            access: LocationAccess.granted,
            fix: LocationFix(
              latitude: -7.0527,
              longitude: 110.4354,
              accuracyMeters: 12,
              timestamp: DateTime.now(),
              source: LocationSource.gps,
            ),
          ),
          destinations,
        );
        expect(inSemarangRegion.hasGpsFix, isTrue);
        expect(inSemarangRegion.location, 'Semarang, Jawa Tengah');
        expect(inSemarangRegion.spot, isEmpty);
      },
    );

    testWidgets(
      'D5/D6/D7: removes hardcoded Danau Toba, WANDERER, auto-hashtags, Bonus XP & Quest card when empty/0',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        final container = ProviderContainer(
          overrides: [
            feedResolvedLocationProvider.overrideWithValue(
              ResolvedFeedLocation.empty,
            ),
            feedPostXpQuotaProvider.overrideWith(
              (ref) async => const PostXpQuota(remainingToday: 0, xpAmount: 150),
            ),
            serverMissionHistoryProvider.overrideWith(
              () => _FixedServerMissionHistoryNotifier(),
            ),
          ],
        );
        addTearDown(container.dispose);

        container
            .read(profileViewModelProvider.notifier)
            .applyRemoteProfile(
              const RemoteProfile(
                id: '42',
                name: 'Sinta',
                username: 'sinta',
                email: 'sinta@viaja.com',
                level: 7,
                levelTitle: 'Level 7 Perintis',
                rankBadge: 'Perintis Nusantara',
                xp: 1000,
                destinationsCount: 3,
                followersCount: 1,
                followingCount: 2,
                isContributor: false,
              ),
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: FeedCreatePostView(
                initialImagePath: 'assets/images/feeds/feed_danau_toba.png',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Danau Toba, Sumatera Utara'), findsNothing);
        expect(find.text('Spot: Bukit Holbung Samosir'), findsNothing);
        expect(find.text('WANDERER'), findsNothing);
        expect(find.textContaining('Level 10-19'), findsNothing);
        expect(find.textContaining('Bonus XP Aktif'), findsNothing);
        expect(find.textContaining('+150 XP'), findsNothing);
        expect(find.textContaining('Quest: Eksplorasi'), findsNothing);
        expect(find.textContaining('Misi Selesai:'), findsNothing);
        expect(find.text('#PetualangNusantara'), findsNothing);

        expect(find.text('Pilih atau ketik lokasi'), findsOneWidget);
        expect(find.text('Level 7 Perintis'), findsOneWidget);
        expect(find.text('Lv.7'), findsOneWidget);
        expect(find.text('#ViajaQuest'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField).first,
          'Pagi yang cerah',
        );
        await tester.tap(find.text('Publikasikan Postingan'));
        await tester.pumpAndSettle();

        final published = container.read(feedsViewModelProvider).posts.first;
        expect(published.caption, 'Pagi yang cerah');
        expect(published.hashtags, isEmpty);
        expect(published.location, isEmpty);
        expect(published.completedMission, isNull);
      },
    );

    testWidgets(
      'D6/D7: shows Bonus XP from GET /api/me/profile when remaining > 0, and includes only tapped hashtags',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        final requests = <http.BaseRequest>[];
        final client = MockClient((request) async {
          requests.add(request);
          if (request.url.path == '/api/me/profile') {
            return http.Response(
              jsonEncode({
                'data': {
                  'id': 42,
                  'name': 'Sinta',
                  'post_xp_remaining_today': 2,
                  'post_xp_amount': 150,
                },
              }),
              200,
            );
          }
          if (request.url.path == '/api/posts' && request.method == 'POST') {
            return http.Response(
              jsonEncode({
                'data': {
                  'id': 99,
                  'user_id': 42,
                  'user': {'id': 42, 'name': 'Sinta'},
                  'caption': 'Jalan-jalan #ViajaQuest',
                  'location': 'Semarang, Jawa Tengah',
                  'hashtags': ['ViajaQuest'],
                },
              }),
              201,
            );
          }
          if (request.url.path == '/api/gamification/progress') {
            return http.Response(
              jsonEncode({
                'data': {'total_xp': 500, 'weekly_xp': 150},
              }),
              200,
            );
          }
          return http.Response(jsonEncode({'data': []}), 200);
        });

        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            apiClientProvider.overrideWithValue(
              ApiClient(client: client, baseUrl: 'http://fake.local'),
            ),
            feedResolvedLocationProvider.overrideWithValue(
              const ResolvedFeedLocation(
                location: 'Semarang, Jawa Tengah',
                spot: '',
                destinationName: 'Semarang',
                hasGpsFix: true,
                accuracyMeters: 8,
              ),
            ),
            serverMissionHistoryProvider.overrideWith(
              () => _FixedServerMissionHistoryNotifier(),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('sinta@viaja.com'));

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: FeedCreatePostView(
                initialImagePath: 'assets/images/feeds/feed_danau_toba.png',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bonus XP Aktif • +150 XP'), findsOneWidget);
        expect(find.text('Semarang, Jawa Tengah'), findsOneWidget);
        expect(find.text('GPS ±8m'), findsOneWidget);
        expect(find.text('#ViajaQuest'), findsOneWidget);
        expect(find.text('#Semarang'), findsOneWidget);

        await tester.tap(find.text('#ViajaQuest'));
        await tester.pump();
        await tester.tap(find.text('Publikasikan Postingan'));
        await tester.pumpAndSettle();

        final upload = requests.whereType<http.Request>().singleWhere(
          (r) => r.method == 'POST' && r.url.path == '/api/posts',
        );
        final body = latin1.decode(upload.bodyBytes);
        expect(body, contains('name="hashtags[0]"'));
        expect(body, isNot(contains('name="hashtags[1]"')));
      },
    );

    testWidgets(
      'D7: shows Quest overlay & Mission card only when a completed mission is selected',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        final container = ProviderContainer(
          overrides: [
            feedResolvedLocationProvider.overrideWithValue(
              ResolvedFeedLocation.empty,
            ),
            feedPostXpQuotaProvider.overrideWith(
              (ref) async => const PostXpQuota(),
            ),
            serverMissionHistoryProvider.overrideWith(
              () => _FixedServerMissionHistoryNotifier(),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: FeedCreatePostView(
                initialDestinationName: 'Candi Borobudur',
                initialLocation: 'Candi Borobudur, Magelang',
                initialImagePath: 'assets/images/feeds/feed_danau_toba.png',
                initialMissionName: 'Misi Selesai: Candi Borobudur',
                initialXp: 250,
                missionServerId: 5,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Misi Selesai: Candi Borobudur'), findsWidgets);
        expect(find.text('+250 XP'), findsOneWidget);
      },
    );
  });

  group('B-013 & B-024 (D9): FeedAddStoryView', () {
    testWidgets(
      'starts with empty caption, no Labuan Bajo fallback, camera fallback shows Buka Pengaturan, and share button disabled until photo chosen',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        const imagePickerChannel = MethodChannel(
          'plugins.flutter.io/image_picker',
        );
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(imagePickerChannel, (call) async {
              if (call.method == 'pickImage') {
                return 'assets/images/feeds/feed_danau_toba.png';
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(imagePickerChannel, null);
        });

        final container = ProviderContainer(
          overrides: [
            feedResolvedLocationProvider.overrideWithValue(
              ResolvedFeedLocation.empty,
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: FeedAddStoryView()),
          ),
        );
        await tester.pumpAndSettle();

        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(textField.controller?.text, isEmpty);
        expect(find.textContaining('Labuan Bajo'), findsNothing);
        expect(find.textContaining('Sepotong surga'), findsNothing);
        expect(find.text('Buka Pengaturan'), findsOneWidget);
        expect(find.text('Galeri'), findsOneWidget);

        var shareButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Bagikan Story'),
        );
        expect(shareButton.onPressed, isNull);

        await tester.tap(find.text('Galeri'));
        await tester.pumpAndSettle();

        shareButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Bagikan Story'),
        );
        expect(shareButton.onPressed, isNotNull);

        await tester.tap(find.text('Bagikan Story'));
        await tester.pumpAndSettle();

        final ownStory = container
            .read(feedsViewModelProvider)
            .stories
            .firstWhere((s) => s.userId == 'kamu');
        expect(ownStory.items.last.caption, isEmpty);
        expect(ownStory.items.last.location, isEmpty);
      },
    );
  });

  group('B-014 (D8): FeedInteractionSheets Share Sheet', () {
    testWidgets(
      'removes fake contacts & IG/WA, shares via SharePlus, increments count only after share invoked, saves photo or handles denied permission, uses Lanjutkan',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        var shareResultStatus = ShareResultStatus.success;
        var shareCalls = 0;
        var galleryOutcome = FeedGallerySaveOutcome.saved;

        final container = ProviderContainer(
          overrides: [
            feedShareInvokerProvider.overrideWithValue(({
              required String text,
              String? subject,
            }) async {
              shareCalls++;
              return ShareResult('shared', shareResultStatus);
            }),
            feedGallerySaverProvider.overrideWithValue(
              (String path) async => galleryOutcome,
            ),
          ],
        );
        addTearDown(container.dispose);

        final post = container.read(feedsViewModelProvider).posts.first;
        final initialShares = post.sharesCount;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) => ElevatedButton(
                    onPressed: () => FeedInteractionSheets.showShare(
                      context: context,
                      ref: ref,
                      post: post,
                    ),
                    child: const Text('Open Share'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Share'));
        await tester.pumpAndSettle();

        expect(find.text('Opung'), findsNothing);
        expect(find.text('Febri'), findsNothing);
        expect(find.text('Kirim Secara Terpisah'), findsNothing);
        expect(find.text('IG Story'), findsNothing);
        expect(find.text('WhatsApp'), findsNothing);
        expect(find.text('Bagikan ke Aplikasi Lain'), findsOneWidget);
        expect(find.text('Salin Tautan'), findsOneWidget);
        expect(find.text('Unduh Foto'), findsOneWidget);

        // Unavailable share sheet does not increment count.
        shareResultStatus = ShareResultStatus.unavailable;
        await tester.tap(find.text('Bagikan ke Aplikasi Lain'));
        await tester.pumpAndSettle();
        expect(shareCalls, 1);
        expect(
          container
              .read(feedsViewModelProvider)
              .posts
              .firstWhere((p) => p.id == post.id)
              .sharesCount,
          initialShares,
        );

        // Successful share sheet invocation increments count.
        shareResultStatus = ShareResultStatus.success;
        await tester.tap(find.text('Open Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bagikan ke Aplikasi Lain'));
        await tester.pumpAndSettle();
        expect(shareCalls, 2);
        expect(
          container
              .read(feedsViewModelProvider)
              .posts
              .firstWhere((p) => p.id == post.id)
              .sharesCount,
          initialShares + 1,
        );

        // Permission denied when downloading photo shows clear message.
        galleryOutcome = FeedGallerySaveOutcome.permissionDenied;
        await tester.tap(find.text('Open Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unduh Foto'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Izin penyimpanan galeri ditolak'),
          findsOneWidget,
        );

        // Saved photo shows dialog with 'Lanjutkan' (not 'Continue').
        galleryOutcome = FeedGallerySaveOutcome.saved;
        await tester.tap(find.text('Unduh Foto'));
        await tester.pumpAndSettle();
        expect(find.text('Lanjutkan'), findsOneWidget);
        expect(find.text('Continue'), findsNothing);
        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();
      },
    );
  });

  group('B-023 & U-019 (D25): Independent posts/stories loading & error states', () {
    testWidgets(
      'story fetch failure keeps posts visible and shows retry in story bar; retry reloads stories',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        var failStories = true;
        var postsCalls = 0;
        var storiesCalls = 0;

        final client = MockClient((request) async {
          if (request.url.path == '/api/posts') {
            postsCalls++;
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 10,
                    'user_id': 77,
                    'user': {'id': 77, 'name': 'Raka'},
                    'caption': 'Postingan Raka tetap tampil',
                    'location': 'Semarang',
                    'likes_count': 2,
                    'comments_count': 0,
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path == '/api/stories') {
            storiesCalls++;
            if (failStories) {
              return http.Response(jsonEncode({'message': 'err'}), 500);
            }
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'user_id': 77,
                    'name': 'Raka',
                    'items': [
                      {
                        'id': 501,
                        'image_path': 'assets/images/feeds/feed_danau_toba.png',
                        'caption': 'Story aktif',
                        'location': 'Semarang',
                        'expires_at': DateTime.now()
                            .add(const Duration(hours: 12))
                            .toIso8601String(),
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

        final container = ProviderContainer(
          overrides: [
            feedsRepositoryProvider.overrideWithValue(
              const EmptyFeedsRepository(),
            ),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            apiClientProvider.overrideWithValue(
              ApiClient(client: client, baseUrl: 'http://fake.local'),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('u@viaja.com'));

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: FeedsMainView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(container.read(feedsViewModelProvider).postsError, isNull);
        expect(container.read(feedsViewModelProvider).storiesError, isNotNull);
        expect(find.text('Postingan Raka tetap tampil'), findsOneWidget);
        expect(find.textContaining('Gagal memuat. Coba lagi'), findsOneWidget);
        expect(find.text('Coba Lagi'), findsOneWidget);

        failStories = false;
        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();

        expect(container.read(feedsViewModelProvider).storiesError, isNull);
        expect(find.text('Raka'), findsWidgets);
        expect(storiesCalls, greaterThanOrEqualTo(2));

        final prevPostsCalls = postsCalls;
        final prevStoriesCalls = storiesCalls;
        await tester.fling(
          find.byType(CustomScrollView),
          const Offset(0, 800),
          1000,
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(postsCalls, greaterThan(prevPostsCalls));
        expect(storiesCalls, greaterThan(prevStoriesCalls));
      },
    );

    testWidgets(
      'distinguishes empty state (Belum Ada Postingan) from posts error state (Gagal memuat. Coba lagi)',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        var failPosts = true;
        final client = MockClient((request) async {
          if (request.url.path == '/api/posts') {
            if (failPosts) {
              return http.Response(jsonEncode({'message': 'server err'}), 500);
            }
            return http.Response(jsonEncode({'data': []}), 200);
          }
          if (request.url.path == '/api/stories') {
            return http.Response(jsonEncode({'data': []}), 200);
          }
          return http.Response(jsonEncode({'data': []}), 200);
        });

        final container = ProviderContainer(
          overrides: [
            feedsRepositoryProvider.overrideWithValue(
              const EmptyFeedsRepository(),
            ),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            apiClientProvider.overrideWithValue(
              ApiClient(client: client, baseUrl: 'http://fake.local'),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('u@viaja.com'));

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: FeedsMainView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Gagal memuat. Coba lagi'), findsOneWidget);
        expect(find.text('Belum Ada Postingan'), findsNothing);

        failPosts = false;
        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();

        expect(find.text('Belum Ada Postingan'), findsOneWidget);
        expect(find.text('Gagal memuat. Coba lagi'), findsNothing);
      },
    );
  });

  group('B-025: Story delete button matches session userId', () {
    testWidgets(
      'shows delete button when story.userId matches session userId, hides for other users',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(FakeAuthRepository())],
        );
        addTearDown(container.dispose);

        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('me@viaja.com'));

        const stories = [
          FeedStory(
            id: 'story-42',
            userId: '42',
            name: 'Saya',
            avatarPath: 'assets/images/avatar_default.png',
            items: [
              FeedStoryItem(
                id: '101',
                imagePath: 'assets/images/feeds/feed_danau_toba.png',
                caption: 'Cerita sesi saya',
              ),
            ],
          ),
          FeedStory(
            id: 'story-99',
            userId: '99',
            name: 'Teman',
            avatarPath: 'assets/images/avatar_default.png',
            items: [
              FeedStoryItem(
                id: '102',
                imagePath: 'assets/images/feeds/feed_danau_toba.png',
                caption: 'Cerita teman',
              ),
            ],
          ),
        ];

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: FeedStoryView(initialIndex: 0, stories: stories),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byTooltip('Hapus Cerita'), findsOneWidget);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: FeedStoryView(
                key: ValueKey('other'),
                initialIndex: 1,
                stories: stories,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byTooltip('Hapus Cerita'), findsNothing);
      },
    );
  });

  group('B-026: Story expiration filtering', () {
    test(
      'FeedsRemoteRepository.fetchStories parses expires_at and filters expired items & empty groups',
      () async {
        final now = DateTime.now();
        final client = MockClient((request) async {
          if (request.url.path == '/api/stories') {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'user_id': 11,
                    'name': 'Kadaluarsa Semua',
                    'items': [
                      {
                        'id': 1,
                        'image_path': '/storage/stories/1.jpg',
                        'caption': 'Lama',
                        'expires_at': now
                            .subtract(const Duration(minutes: 5))
                            .toIso8601String(),
                      },
                    ],
                  },
                  {
                    'user_id': 12,
                    'name': 'Campur',
                    'items': [
                      {
                        'id': 2,
                        'image_path': '/storage/stories/2.jpg',
                        'caption': 'Sudah lewat',
                        'expires_at': now
                            .subtract(const Duration(hours: 1))
                            .toIso8601String(),
                      },
                      {
                        'id': 3,
                        'image_path': '/storage/stories/3.jpg',
                        'caption': 'Masih aktif',
                        'expires_at': now
                            .add(const Duration(hours: 10))
                            .toIso8601String(),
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

        final repo = FeedsRemoteRepository(
          FeedsApiService(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
        );

        final stories = await repo.fetchStories();
        expect(stories, hasLength(1));
        expect(stories.first.userId, '12');
        expect(stories.first.items, hasLength(1));
        expect(stories.first.items.first.id, '3');
        expect(stories.first.items.first.expiresAt, isNotNull);
      },
    );

    test(
      'FeedsState.sortedStories filters expired stories from local cache and keeps add-story slot',
      () {
        final now = DateTime.now();
        final state = FeedsState(
          stories: [
            FeedStory(
              id: 'your-story',
              userId: 'kamu',
              name: 'Ceritamu',
              avatarPath: 'assets/images/avatar_default.png',
              items: [
                FeedStoryItem(
                  id: 's1',
                  imagePath: 'assets/images/feeds/feed_danau_toba.png',
                  caption: 'Kadaluarsa',
                  expiresAt: now.subtract(const Duration(minutes: 1)),
                ),
              ],
            ),
            FeedStory(
              id: 'story-friend-expired',
              userId: 'friend-1',
              name: 'Teman Lama',
              avatarPath: 'assets/images/avatar_default.png',
              items: [
                FeedStoryItem(
                  id: 's2',
                  imagePath: 'assets/images/feeds/feed_danau_toba.png',
                  caption: 'Expired',
                  expiresAt: now.subtract(const Duration(hours: 2)),
                ),
              ],
            ),
            FeedStory(
              id: 'story-friend-active',
              userId: 'friend-2',
              name: 'Teman Aktif',
              avatarPath: 'assets/images/avatar_default.png',
              items: [
                FeedStoryItem(
                  id: 's3',
                  imagePath: 'assets/images/feeds/feed_danau_toba.png',
                  caption: 'Aktif',
                  expiresAt: now.add(const Duration(hours: 5)),
                ),
              ],
            ),
          ],
        );

        final visible = state.sortedStories;
        expect(visible.map((s) => s.userId).toList(), ['kamu', 'friend-2']);
        expect(visible.first.items, isEmpty);
        expect(visible.last.items.single.id, 's3');
      },
    );
  });

  group('Indonesian UI text in Feeds', () {
    testWidgets(
      'displays Untukmu, Mengikuti, and Ceritamu instead of English labels',
      (tester) async {
        _useTallViewport(tester);
        SharedPreferences.setMockInitialValues({});

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: FeedsMainView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Untukmu'), findsOneWidget);
        expect(find.text('Mengikuti'), findsOneWidget);
        expect(find.text('Ceritamu'), findsOneWidget);
        expect(find.text('For You'), findsNothing);
        expect(find.text('Following'), findsNothing);
        expect(find.text('Your Story'), findsNothing);

        await tester.tap(find.text('Mengikuti'));
        await tester.pumpAndSettle();
        expect(container.read(feedsViewModelProvider).followingOnly, isTrue);

        await tester.tap(find.text('Untukmu'));
        await tester.pumpAndSettle();
        expect(container.read(feedsViewModelProvider).followingOnly, isFalse);
      },
    );
  });

  group('Story bar ordering (oldest left, newest right)', () {
    test(
      'FeedsRemoteRepository.fetchStories sorts items oldest-first using created_at or expires_at and id',
      () async {
        final now = DateTime.now().toUtc();
        final client = MockClient((request) async {
          if (request.url.path == '/api/stories') {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'user_id': 20,
                    'name': 'Dengan CreatedAt',
                    'items': [
                      {
                        'id': 30,
                        'image_path': '/storage/stories/30.jpg',
                        'caption': 'Terbaru',
                        'created_at': now
                            .subtract(const Duration(minutes: 5))
                            .toIso8601String(),
                        'expires_at': now
                            .add(const Duration(hours: 23, minutes: 55))
                            .toIso8601String(),
                      },
                      {
                        'id': 10,
                        'image_path': '/storage/stories/10.jpg',
                        'caption': 'Paling Lama',
                        'created_at': now
                            .subtract(const Duration(hours: 3))
                            .toIso8601String(),
                        'expires_at': now
                            .add(const Duration(hours: 21))
                            .toIso8601String(),
                      },
                      {
                        'id': 20,
                        'image_path': '/storage/stories/20.jpg',
                        'caption': 'Tengah',
                        'created_at': now
                            .subtract(const Duration(hours: 1))
                            .toIso8601String(),
                        'expires_at': now
                            .add(const Duration(hours: 23))
                            .toIso8601String(),
                      },
                    ],
                  },
                  {
                    'user_id': 21,
                    'name': 'Tanpa CreatedAt',
                    'items': [
                      {
                        'id': 102,
                        'image_path': '/storage/stories/102.jpg',
                        'caption': 'Baru',
                        'expires_at': now
                            .add(const Duration(hours: 23))
                            .toIso8601String(),
                      },
                      {
                        'id': 101,
                        'image_path': '/storage/stories/101.jpg',
                        'caption': 'Lama',
                        'expires_at': now
                            .add(const Duration(hours: 20))
                            .toIso8601String(),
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

        final repo = FeedsRemoteRepository(
          FeedsApiService(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
        );

        final stories = await repo.fetchStories();
        expect(stories, hasLength(2));
        expect(stories[0].items.map((e) => e.id).toList(), ['10', '20', '30']);
        expect(stories[0].items.map((e) => e.caption).toList(), [
          'Paling Lama',
          'Tengah',
          'Terbaru',
        ]);
        expect(stories[1].items.map((e) => e.id).toList(), ['101', '102']);
      },
    );

    test(
      'FeedsViewModel.addStory appends new story to the rightmost bar slot',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(feedsViewModelProvider.notifier);
        notifier.addStory(imagePath: 'first.jpg', caption: 'Story Lama');
        notifier.addStory(imagePath: 'second.jpg', caption: 'Story Baru');

        final ownStory = container
            .read(feedsViewModelProvider)
            .stories
            .firstWhere((s) => s.userId == 'kamu');
        final captions = ownStory.items.map((item) => item.caption).toList();
        final lamaIndex = captions.indexOf('Story Lama');
        final baruIndex = captions.indexOf('Story Baru');
        expect(lamaIndex, greaterThanOrEqualTo(0));
        expect(baruIndex, lamaIndex + 1);
        expect(ownStory.items.last.caption, 'Story Baru');
      },
    );
  });
}
