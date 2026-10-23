import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_remote_repository.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';
import 'package:viaja_app/features/mission_history/presentation/view_models/mission_history_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

Map<String, dynamic> _entry({
  String id = '31',
  String completedAt = '2026-10-20T01:45:00+00:00',
  Map<String, dynamic>? destination,
}) => {
  'id': id,
  'mission_id': '4',
  'title': 'Ekspedisi Pantai',
  'started_at': '2026-10-20T01:00:00+00:00',
  'completed_at': completedAt,
  'duration_seconds': 2700,
  'distance_km': 1.25,
  'xp_earned': 375,
  'destination':
      destination ??
      {
        'id': '77',
        'name': 'Pantai Server',
        'city': 'Gunungkidul',
        'province': 'DI Yogyakarta',
        'category': {'name': 'Bahari & Kepulauan'},
        'cover_image_url': 'https://cdn.test/pantai.jpg',
      },
  'waypoints': [
    {
      'step_number': 1,
      'title': 'Gerbang',
      'reached_at': '2026-10-20T01:00:00+00:00',
    },
    {
      'step_number': 2,
      'title': 'Mercusuar',
      'reached_at': '2026-10-20T01:45:00+00:00',
    },
  ],
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('MissionHistoryServerMapper', () {
    test('maps a server-only destination', () {
      final mission = MissionHistoryServerMapper.mission(
        _entry(),
        const DestinationOverlay.empty(),
      )!;

      expect(mission.missionId, 'srv-4');
      expect(mission.title, 'Ekspedisi Pantai');
      expect(mission.destinationId, 'srv-77');
      expect(mission.destinationName, 'Pantai Server');
      expect(mission.regionLabel, 'Gunungkidul, DI Yogyakarta');
      expect(mission.category, MissionHistoryCategory.bahari);
      expect(mission.imagePath, 'https://cdn.test/pantai.jpg');
      expect(mission.duration, const Duration(minutes: 45));
      expect(mission.distanceKm, 1.25);
      expect(mission.xpEarned, 375);
      expect(mission.waypoints.map((w) => w.name), ['Gerbang', 'Mercusuar']);
      expect(
        mission.waypoints.last.reachedAt,
        DateTime.utc(2026, 10, 20, 1, 45).toLocal(),
      );
      expect(mission.completedAt.isUtc, isFalse);
    });

    test('keeps the catalog photo and category for a known destination', () {
      final catalog = DestinationCatalog.byId(
        DestinationCatalog.candiBorobudurId,
      )!;
      final overlay = DestinationOverlay(
        byCatalogId: {
          catalog.id: const RemoteDestination(id: 5, name: 'Candi Borobudur'),
        },
      );

      final mission = MissionHistoryServerMapper.mission(
        _entry(
          destination: {
            'id': '5',
            'name': 'Candi Borobudur',
            'category': {'name': 'Gunung'},
          },
        ),
        overlay,
      )!;

      expect(mission.destinationId, catalog.id);
      expect(mission.imagePath, catalog.imagePath);
      expect(mission.category, MissionHistoryCategory.budaya);
    });

    test('skips an entry without completed_at', () {
      expect(
        MissionHistoryServerMapper.mission(
          _entry(completedAt: ''),
          const DestinationOverlay.empty(),
        ),
        isNull,
      );
    });
  });

  test('history shows the server missions instead of the sample', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        apiClientProvider.overrideWithValue(
          ApiClient(
            baseUrl: 'http://fake.local',
            client: MockClient((request) async {
              expect(request.url.path, '/api/me/mission-history');
              return http.Response(
                jsonEncode({
                  'data': [
                    _entry(id: '1', completedAt: '2026-09-01T03:00:00+00:00'),
                    _entry(id: '2'),
                  ],
                }),
                200,
              );
            }),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final sampleCount = container
        .read(missionHistoryViewModelProvider)
        .missions
        .length;
    expect(sampleCount, greaterThan(0));

    expect(
      await container.read(serverMissionHistoryProvider.notifier).refresh(),
      isTrue,
    );

    final state = container.read(missionHistoryViewModelProvider);
    expect(state.missions.map((m) => m.id), [
      'srv-history-2',
      'srv-history-1',
    ]);
    expect(state.totalXp, 750);
  });

  test('an empty server history replaces the sample with nothing', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        apiClientProvider.overrideWithValue(
          ApiClient(
            baseUrl: 'http://fake.local',
            client: MockClient(
              (_) async => http.Response(jsonEncode({'data': []}), 200),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(serverMissionHistoryProvider.notifier).refresh();

    expect(container.read(missionHistoryViewModelProvider).missions, isEmpty);
  });
}
