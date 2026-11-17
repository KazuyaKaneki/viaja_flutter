import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/home/data/repositories/quest_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_location_service.dart';

const double _rawaLat = -7.2857;
const double _rawaLng = 110.4372;

Map<String, dynamic> _quest(
  String id, {
  required String title,
  required String destination,
  required int destinationId,
  required String city,
  required String province,
  required String regionId,
  required double latitude,
  required double longitude,
  int xp = 300,
  int current = 0,
  int max = 3,
  bool completed = false,
  int duration = 60,
  String? imageUrl,
}) => {
  'id': id,
  'title': title,
  'subtitle': destination,
  'xp_reward': xp,
  'current_progress': current,
  'max_progress': max,
  'is_completed': completed,
  'completed_at': null,
  'badge_rarity': null,
  'badge_title': null,
  'image_path': null,
  'image_url': imageUrl,
  'duration_minutes': duration,
  'waypoint_count': max,
  'difficulty': 'medium',
  'required_level': null,
  'is_locked': false,
  'destination_id': destinationId,
  'destination_name': destination,
  'city': city,
  'province': province,
  'latitude': latitude,
  'longitude': longitude,
  'region_id': regionId,
  'region_name': '$city, $province',
};

final List<Map<String, dynamic>> _serverQuests = [
  _quest(
    '3',
    title: 'Jejak Rawa Pening',
    destination: 'Rawa Pening',
    destinationId: 12,
    city: 'Semarang',
    province: 'Jawa Tengah',
    regionId: 'semarang',
    latitude: _rawaLat,
    longitude: _rawaLng,
    xp: 350,
    current: 2,
    max: 3,
    imageUrl: 'https://images.example.com/rawa.jpg',
  ),
  _quest(
    '5',
    title: 'Ekspedisi Komodo',
    destination: 'Pulau Komodo',
    destinationId: 31,
    city: 'Manggarai Barat',
    province: 'Nusa Tenggara Timur',
    regionId: 'manggarai-barat',
    latitude: -8.55,
    longitude: 119.4833,
    xp: 500,
    duration: 120,
  ),
  _quest(
    '6',
    title: 'Puncak Padar',
    destination: 'Pulau Padar',
    destinationId: 32,
    city: 'Manggarai Barat',
    province: 'Nusa Tenggara Timur',
    regionId: 'manggarai-barat',
    latitude: -8.65,
    longitude: 119.58,
    xp: 400,
    current: 2,
    max: 2,
    completed: true,
  ),
];

http.Response _json(Object data, [int status = 200]) =>
    http.Response(jsonEncode(data), status);

MockClient _server({bool questsFail = false}) => MockClient((request) async {
  final path = request.url.path;
  if (path == '/api/gamification/quests') {
    if (questsFail) return _json({'status': 500, 'error': 'boom'}, 500);
    return _json({'data': _serverQuests, 'message': 'ok'});
  }
  if (path == '/api/destinations') {
    return _json({
      'data': [
        {
          'id': 31,
          'name': 'Pulau Komodo Server',
          'latitude': -8.55,
          'longitude': 119.4833,
        },
      ],
      'current_page': 1,
      'last_page': 1,
      'message': 'ok',
    });
  }
  return _json({'data': [], 'message': 'ok'});
});

List<Override> _overrides(MockClient client, FakeLocationService location) => [
  authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
  apiClientProvider.overrideWithValue(
    ApiClient(client: client, baseUrl: 'http://fake.local'),
  ),
  locationServiceProvider.overrideWithValue(location),
];

FakeLocationService _atRawaPening() => FakeLocationService(
  lastKnown: FakeLocationService.gpsFix(
    latitude: _rawaLat,
    longitude: _rawaLng,
  ),
);

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Future<void> _signIn(ProviderContainer container) async {
  await container.read(sessionProvider.future);
  await container
      .read(sessionProvider.notifier)
      .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('QuestRemoteRepository.parse', () {
    test('reads a server quest with progress and destination', () {
      final quest = QuestRemoteRepository.parse(_serverQuests.first);

      expect(quest.id, '3');
      expect(quest.title, 'Jejak Rawa Pening');
      expect(quest.subtitle, 'Rawa Pening');
      expect(quest.xpReward, 350);
      expect(quest.currentProgress, 2);
      expect(quest.maxProgress, 3);
      expect(quest.waypointCount, 3);
      expect(quest.isCompleted, isFalse);
      expect(quest.isInProgress, isTrue);
      expect(quest.difficulty, MissionDifficulty.medium);
      expect(quest.requiredLevel, isNull);
      expect(quest.isLocked(1), isFalse);
      expect(quest.badgeRarity, isNull);
      expect(quest.badgeTitle, isNull);
      expect(quest.regionId, 'semarang');
      expect(quest.regionName, 'Semarang, Jawa Tengah');
      expect(quest.city, 'Semarang');
      expect(quest.destinationId, 12);
      expect(quest.latitude, _rawaLat);
      expect(quest.longitude, _rawaLng);
      expect(quest.imageUrl, 'https://images.example.com/rawa.jpg');
      expect(quest.imagePath, QuestRemoteRepository.fallbackImage);
    });

    test('reads the server sample quests (no destination)', () {
      final quest = QuestRemoteRepository.parse({
        'id': 'quest-kawah-ijen-bluefire',
        'title': 'Misteri Api Biru Ijen',
        'subtitle': 'Eksplorasi danau kawah',
        'xp_reward': 600,
        'current_progress': 0,
        'max_progress': 4,
        'is_completed': false,
        'badge_rarity': 'legendary',
        'badge_title': 'Puncak Es',
        'image_path': 'assets/images/search/kawah_ijen_hd.jpg',
        'duration_minutes': 180,
        'waypoint_count': 4,
        'difficulty': 'hard',
        'required_level': 10,
        'is_locked': true,
        'region_id': 'banyuwangi',
        'distance_km': 12.8,
      });

      expect(quest.badgeRarity, MissionRarity.legendary);
      expect(quest.badgeTitle, 'Puncak Es');
      expect(quest.imagePath, 'assets/images/search/kawah_ijen_hd.jpg');
      expect(quest.imageUrl, isNull);
      expect(quest.requiredLevel, 10);
      expect(quest.isLocked(5), isTrue);
      expect(quest.difficulty, MissionDifficulty.hard);
      expect(quest.distanceKm, 12.8);
      expect(quest.hasCoordinates, isFalse);
    });

    test('regions group quests by region id, biggest first', () {
      final quests = _serverQuests.map(QuestRemoteRepository.parse).toList();
      final regions = QuestRemoteRepository.regionsOf(quests);

      expect(regions.map((r) => r.id), ['manggarai-barat', 'semarang']);
      expect(regions.first.name, 'Manggarai Barat, Nusa Tenggara Timur');
      expect(regions.first.shortName, 'Manggarai Barat');
      expect(regions.first.missionCount, 2);
      expect(regions.last.province, 'Jawa Tengah');
    });
  });

  group('HubMisiViewModel', () {
    test('signed out shows the sample quests', () async {
      final container = ProviderContainer(
        overrides: _overrides(_server(), _atRawaPening()),
      );
      addTearDown(container.dispose);

      container.read(hubMisiViewModelProvider);
      await _settle();

      final state = container.read(hubMisiViewModelProvider);
      expect(state.isServerBacked, isFalse);
      expect(state.regions.map((r) => r.id), [
        'magelang',
        'semarang',
        'yogyakarta',
        'dieng',
      ]);
      expect(state.selectedRegion.id, 'magelang');
      expect(state.ongoingQuest, isNull);
    });

    test(
      'signed in, quests and regions come from the server near the user',
      () async {
        final container = ProviderContainer(
          overrides: _overrides(_server(), _atRawaPening()),
        );
        addTearDown(container.dispose);
        container.read(userLocationProvider);
        await _settle();
        await _signIn(container);

        container.read(hubMisiViewModelProvider);
        await container.read(hubMisiViewModelProvider.notifier).refresh();

        final state = container.read(hubMisiViewModelProvider);
        expect(state.isServerBacked, isTrue);
        expect(state.regions.map((r) => r.id), ['manggarai-barat', 'semarang']);
        // The user stands at Rawa Pening: their region is picked.
        expect(state.selectedRegion.id, 'semarang');
        expect(state.regionalQuests.single.id, '3');
        expect(state.regionalQuests.single.distanceKm, lessThan(0.1));
        expect(state.ongoingQuest?.id, '3');

        await container
            .read(hubMisiViewModelProvider.notifier)
            .selectRegionById('manggarai-barat');
        final komodo = container.read(hubMisiViewModelProvider);
        expect(komodo.regionalQuests.map((q) => q.id), ['5', '6']);
        expect(komodo.regionalQuests.first.distanceKm, greaterThan(900));

        container
            .read(hubMisiViewModelProvider.notifier)
            .setSortOption(MissionSortOption.highestXp);
        expect(
          container.read(hubMisiViewModelProvider).regionalQuests.first.id,
          '5',
        );
      },
    );

    test('a server error falls back to the sample quests', () async {
      final container = ProviderContainer(
        overrides: _overrides(_server(questsFail: true), _atRawaPening()),
      );
      addTearDown(container.dispose);
      await _signIn(container);

      container.read(hubMisiViewModelProvider);
      await container.read(hubMisiViewModelProvider.notifier).refresh();

      final state = container.read(hubMisiViewModelProvider);
      expect(state.isServerBacked, isFalse);
      expect(state.selectedRegion.id, 'magelang');
    });

    test('user level follows the real progress', () async {
      final container = ProviderContainer(
        overrides: _overrides(_server(), _atRawaPening()),
      );
      addTearDown(container.dispose);

      container.read(hubMisiViewModelProvider);
      await _settle();
      container.read(userProgressProvider.notifier).addXp(100000);

      expect(
        container.read(hubMisiViewModelProvider).userLevel,
        container.read(userProgressProvider).level,
      );
      expect(container.read(hubMisiViewModelProvider).userLevel, isNot(14));
    });
  });

  group('HubMisiView signed in', () {
    Future<ProviderContainer> pumpHub(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          ..._overrides(_server(), _atRawaPening()),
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
      await tester.runAsync(() async {
        container.read(userLocationProvider);
        await _settle();
        await _signIn(container);
        await container.read(destinationDirectoryProvider.notifier).refresh();
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: HubMisiView(showBackButton: false)),
        ),
      );
      await tester.runAsync(
        () => container.read(hubMisiViewModelProvider.notifier).refresh(),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('server quest shows progress and the ongoing card', (
      tester,
    ) async {
      await pumpHub(tester);

      final ongoing = find.byKey(const ValueKey('hub-misi-ongoing-card'));
      expect(ongoing, findsOneWidget);
      expect(
        find.descendant(of: ongoing, matching: find.text('Jejak Rawa Pening')),
        findsOneWidget,
      );
      expect(find.text('Waypoint 2 dari 3'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);
      expect(find.text('Tantangan Borobudur'), findsNothing);

      expect(find.text('2/3 waypoint'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('hub-quest-progress-3')),
        findsOneWidget,
      );
      // No badge from the server: no "Lencana" label.
      expect(find.textContaining('Lencana: Jejak Rawa Pening'), findsNothing);
    });

    testWidgets('completed quest shows Selesai, tap opens its destination', (
      tester,
    ) async {
      final container = await pumpHub(tester);

      await tester.runAsync(
        () => container
            .read(hubMisiViewModelProvider.notifier)
            .selectRegionById('manggarai-barat'),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('hub-quest-done-6')), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('hub-quest-5')));
      await tester.pumpAndSettle();

      expect(container.read(explorationFocusDestinationProvider), 'srv-31');
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    });

    testWidgets(
      'quest with missing destination shows snackbar and stays on Hub Misi',
      (tester) async {
        final container = await pumpHub(tester);

        // Quest 3 has destinationId 12 which is not in /api/destinations.
        await tester.tap(find.byKey(const ValueKey('hub-quest-3')));
        await tester.pump();

        expect(find.text('Misi ini belum siap dimainkan'), findsOneWidget);
        expect(container.read(homeViewModelProvider).selectedNavIndex, 0);
      },
    );

    testWidgets(
      'quest with zero waypoints shows snackbar and stays on Hub Misi',
      (tester) async {
        final zeroWaypointClient = MockClient((request) async {
          final path = request.url.path;
          if (path == '/api/gamification/quests') {
            return _json({
              'data': [
                _quest(
                  '7',
                  title: 'Misi Kosong',
                  destination: 'Pulau Komodo',
                  destinationId: 31,
                  city: 'Manggarai Barat',
                  province: 'Nusa Tenggara Timur',
                  regionId: 'manggarai-barat',
                  latitude: -8.55,
                  longitude: 119.4833,
                  max: 0,
                ),
              ],
              'message': 'ok',
            });
          }
          if (path == '/api/destinations') {
            return _json({
              'data': [
                {
                  'id': 31,
                  'name': 'Pulau Komodo Server',
                  'latitude': -8.55,
                  'longitude': 119.4833,
                },
              ],
              'current_page': 1,
              'last_page': 1,
              'message': 'ok',
            });
          }
          return _json({'data': [], 'message': 'ok'});
        });
        tester.view.physicalSize = const Size(390, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final container = ProviderContainer(
          overrides: [
            ..._overrides(zeroWaypointClient, _atRawaPening()),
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
        await tester.runAsync(() async {
          container.read(userLocationProvider);
          await _settle();
          await _signIn(container);
          await container.read(destinationDirectoryProvider.notifier).refresh();
        });
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: HubMisiView(showBackButton: false)),
          ),
        );
        await tester.runAsync(
          () => container.read(hubMisiViewModelProvider.notifier).refresh(),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('hub-quest-7')));
        await tester.pump();

        expect(find.text('Misi ini belum siap dimainkan'), findsOneWidget);
        expect(container.read(homeViewModelProvider).selectedNavIndex, 0);
      },
    );
  });
}
