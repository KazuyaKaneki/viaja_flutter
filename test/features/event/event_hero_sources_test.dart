import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_data.dart';

import '../../helpers/fake_auth_repository.dart';

/// Which of the three hero sources the fake server offers.
enum _Source { none, upcoming, finished }

class _FakeServer {
  _Source source;
  DateTime startsAt;
  final List<http.Request> requests = [];

  _FakeServer(this.source, {DateTime? startsAt})
    : startsAt = startsAt ?? DateTime.now().add(const Duration(days: 3));

  Map<String, dynamic> _event({required bool running}) => {
    'id': 8,
    'title': 'Festival Candi',
    'start_time': startsAt.toUtc().toIso8601String(),
    'end_time': startsAt.add(const Duration(days: 1)).toUtc().toIso8601String(),
    'grand_prize_name': 'Tiket Komodo',
    'total_points': 240,
    'participants_count': 4,
    'is_joined': running,
    'locations': const [],
  };

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object? body) => http.Response(jsonEncode(body), 200);
    final started = !DateTime.now().isBefore(startsAt);

    if (path == '/api/events/active') {
      return json({'data': started ? _event(running: false) : null});
    }
    if (path == '/api/events/upcoming') {
      return json({
        'data': source == _Source.upcoming && !started
            ? {..._event(running: false), 'posts_count': 4}
            : null,
      });
    }
    if (path == '/api/events/recent-finished') {
      return json({
        'data': source == _Source.finished
            ? {'id': 8, 'title': 'Festival'}
            : null,
      });
    }
    if (path == '/api/events/8') {
      return json({
        'data': {
          ..._event(running: true),
          'has_ended': true,
          'start_time': DateTime.now()
              .subtract(const Duration(days: 4))
              .toUtc()
              .toIso8601String(),
          'end_time': DateTime.now()
              .subtract(const Duration(hours: 5))
              .toUtc()
              .toIso8601String(),
        },
      });
    }
    if (path == '/api/events/8/leaderboard') {
      return json({
        'data': {'leaderboard': const [], 'my_rank': null},
      });
    }
    return http.Response('{}', 404);
  });
}

Future<ProviderContainer> _signedIn(_FakeServer server) async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: server.client, baseUrl: 'http://fake.local'),
      ),
    ],
  );
  addTearDown(container.dispose);
  final sub = container.listen(eventViewModelProvider, (_, _) {});
  addTearDown(sub.close);
  await container.read(sessionProvider.future);
  await container
      .read(sessionProvider.notifier)
      .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
  await container.read(eventViewModelProvider.notifier).refreshFromServer();
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'no running event, announced one: "Segera dimulai" with countdown',
    () async {
      final server = _FakeServer(_Source.upcoming);
      final container = await _signedIn(server);

      final state = container.read(eventViewModelProvider);
      final hero = EventHeroData.fromState(state);
      expect(state.isServerBacked, isTrue);
      expect(state.joinStatus, EventJoinStatus.notStarted);
      expect(hero.actionLabel, 'Segera dimulai');
      expect(hero.actionEnabled, isFalse);
      expect(hero.badgeLabel, 'SEGERA DIMULAI');
      expect(hero.countdownCaption, 'MULAI DALAM');
      expect(hero.countdownValue, startsWith('2 hari'));
      expect(state.totalDestinations, 4);
      // Posts stay secret: no locations, no pins, no leaderboard call.
      expect(state.locations, isEmpty);
      expect(container.read(eventStopsProximityProvider), isEmpty);
      expect(
        server.requests.any((r) => r.url.path.endsWith('/leaderboard')),
        isFalse,
      );
    },
  );

  test(
    'no running or announced event: "Lihat Hasil" of the one just ended',
    () async {
      final server = _FakeServer(_Source.finished);
      final container = await _signedIn(server);

      final state = container.read(eventViewModelProvider);
      expect(state.isServerBacked, isTrue);
      expect(state.serverEventId, '8');
      expect(state.joinStatus, EventJoinStatus.ended);
      expect(EventHeroData.fromState(state).actionLabel, 'Lihat Hasil');
      expect(container.read(eventStopsProximityProvider), isEmpty);
    },
  );

  test('nothing to show: no server event', () async {
    final container = await _signedIn(_FakeServer(_Source.none));

    expect(container.read(eventViewModelProvider).isServerBacked, isFalse);
  });

  test('running event wins over the other sources', () async {
    final server = _FakeServer(
      _Source.upcoming,
      startsAt: DateTime.now().subtract(const Duration(hours: 1)),
    );
    final container = await _signedIn(server);

    expect(
      container.read(eventViewModelProvider).joinStatus,
      EventJoinStatus.canJoin,
    );
    expect(
      server.requests.any((r) => r.url.path == '/api/events/upcoming'),
      isFalse,
    );
  });

  test('the start time passing refreshes to the running event', () async {
    final server = _FakeServer(
      _Source.upcoming,
      startsAt: DateTime.now().add(const Duration(milliseconds: 600)),
    );
    final container = await _signedIn(server);
    expect(
      container.read(eventViewModelProvider).joinStatus,
      EventJoinStatus.notStarted,
    );

    await Future<void>.delayed(const Duration(milliseconds: 2200));

    final state = container.read(eventViewModelProvider);
    expect(state.joinStatus, EventJoinStatus.canJoin);
    expect(EventHeroData.fromState(state).actionLabel, 'Ikuti Event');
  });

  group('announced event hero shows no empty numbers', () {
    for (final variant in EventHeroVariant.values) {
      testWidgets('${variant.name}: pos, peserta and start time', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final container = await _signedIn(_FakeServer(_Source.upcoming));

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: EventHeroCard(
                    placement: EventHeroPlacement.home,
                    variant: variant,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Segera dimulai'), findsOneWidget);
        expect(find.text('4 pos · 4 peserta'), findsOneWidget);
        expect(find.textContaining('Mulai '), findsWidgets);
        expect(find.textContaining('XP'), findsNothing);
        expect(find.textContaining('0/4 kunci'), findsNothing);
        expect(find.text('0%'), findsNothing);
        expect(find.textContaining('#0'), findsNothing);
        expect(find.text('Peringkat'), findsNothing);

        // The pending "start refresh" timer dies with the provider.
        await tester.pumpWidget(const SizedBox());
        container.dispose();
      });
    }

    test('the XP chip only shows when the event pays XP', () async {
      final container = await _signedIn(_FakeServer(_Source.upcoming));
      final upcoming = EventHeroData.fromState(
        container.read(eventViewModelProvider),
      );
      expect(upcoming.isAnnouncement, isTrue);
      expect(upcoming.showXp, isFalse);

      final finished = EventHeroData.fromState(
        (await _signedIn(_FakeServer(_Source.finished)))
            .read(eventViewModelProvider),
      );
      expect(finished.isAnnouncement, isFalse);
    });
  });
}
