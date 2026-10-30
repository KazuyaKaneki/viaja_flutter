import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

http.Response _json(Object body) => http.Response(jsonEncode(body), 200);

Map<String, dynamic> _progress(int id, String status, {int done = 0}) => {
  'data': {
    'mission': {'id': id, 'title': 'Misi $id', 'completion_bonus_xp': 100},
    'progress': {'status': status, 'accumulated_xp': done * 50},
    'steps': [
      for (var i = 1; i <= 2; i++)
        {
          'id': id * 10 + i,
          'step_number': i,
          'title': 'Waypoint $i',
          'latitude': -7.6079,
          'longitude': 110.2038,
          'radius_meters': 40,
          'xp_reward': 50,
          'status': i <= done
              ? 'completed'
              : (i == done + 1 ? 'current' : 'locked'),
        },
    ],
  },
};

MockClient _server({required Map<int, Map<String, dynamic>> progress}) =>
    MockClient((request) async {
      final path = request.url.path;
      if (path == '/api/missions') {
        return _json({
          'data': [
            for (final id in progress.keys)
              {'id': id, 'destination_id': 2, 'title': 'Misi $id'},
          ],
        });
      }
      final match = RegExp(r'^/api/missions/(\d+)/progress$').firstMatch(path);
      if (match != null) return _json(progress[int.parse(match.group(1)!)]!);
      return http.Response('{}', 404);
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ExplorationDestination destination;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    destination = const ExplorationRepositoryImpl()
        .getAllDestinations()
        .first
        .copyWith(serverId: 2);
  });
  tearDown(SampleData.reset);

  ProviderContainer containerWith(http.Client? client) {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        if (client != null)
          apiClientProvider.overrideWithValue(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
      ],
    );
    final sub = container.listen(
      explorationActiveMissionViewModelProvider,
      (_, _) {},
    );
    addTearDown(() {
      sub.close();
      container.dispose();
    });
    return container;
  }

  Future<void> signIn(ProviderContainer container) async {
    await container.read(sessionProvider.future);
    await container
        .read(sessionProvider.notifier)
        .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
  }

  test('with a server mission the id is known as soon as it starts', () async {
    final container = containerWith(
      _server(progress: {1: _progress(1, 'in_progress', done: 1)}),
    );
    await signIn(container);
    final notifier = container.read(
      explorationActiveMissionViewModelProvider.notifier,
    );

    final started = await notifier.startMission(destination);

    expect(started, isTrue);
    final state = container.read(explorationActiveMissionViewModelProvider);
    expect(state.serverMissionId, 1);
    expect(state.completedCount, 1);
    expect(state.currentWaypointIndex, 1);
  });

  test('with several missions the one in progress is started', () async {
    final container = containerWith(
      _server(
        progress: {
          1: _progress(1, 'completed', done: 2),
          2: _progress(2, 'in_progress', done: 1),
          3: _progress(3, 'not_started'),
        },
      ),
    );
    await signIn(container);

    await container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(destination);

    expect(
      container.read(explorationActiveMissionViewModelProvider).serverMissionId,
      2,
    );
  });

  group('release build', () {
    setUp(() => SampleData.enabled = false);

    test('a mission is never started without the server', () async {
      final container = containerWith(null);
      final notifier = container.read(
        explorationActiveMissionViewModelProvider.notifier,
      );

      final started = await notifier.startMission(destination);

      expect(started, isFalse);
      expect(notifier.lastStartError, isNotNull);
      expect(
        container.read(explorationActiveMissionViewModelProvider).destination,
        isNull,
      );
    });

    test('a waypoint is not accepted without a server mission', () async {
      final container = containerWith(null);
      final notifier = container.read(
        explorationActiveMissionViewModelProvider.notifier,
      );

      final error = await notifier.verifyCurrentWaypointOnServer('APA-SAJA');

      expect(error, ExplorationActiveMissionViewModel.notOnServerMessage);
      expect(
        container
            .read(explorationActiveMissionViewModelProvider)
            .completedWaypointIds,
        isEmpty,
      );
    });

    test('a finished mission cannot be replayed', () {
      final container = containerWith(null);

      expect(ExplorationActiveMissionViewModel.canReplay, isFalse);
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .restartMissionForReplay(destination);
      expect(
        container.read(explorationActiveMissionViewModelProvider).destination,
        isNull,
      );
    });
  });
}
