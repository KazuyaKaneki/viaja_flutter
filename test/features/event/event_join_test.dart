import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_join_dialog.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_data.dart';

import '../../helpers/fake_auth_repository.dart';

/// Fake Laravel event endpoints for an event that runs right now.
class _FakeEventServer {
  bool joined = false;
  String? joinError;
  DateTime startsAt = DateTime.now().subtract(const Duration(hours: 1));
  DateTime endsAt = DateTime.now().add(const Duration(days: 1));
  final List<http.Request> requests = [];

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (path == '/api/events/active') {
      return json({
        'data': {
          'id': 8,
          'title': 'Festival Candi',
          'start_time': startsAt.toUtc().toIso8601String(),
          'end_time': endsAt.toUtc().toIso8601String(),
          'grand_prize_name': 'Tiket Komodo',
          'total_points': 240,
          'participants_count': 5,
          'is_joined': joined,
          'locations': const [],
        },
      });
    }
    if (path == '/api/events/8/leaderboard') {
      return json({
        'data': {'leaderboard': const [], 'my_rank': null},
      });
    }
    if (path == '/api/events/8/join') {
      if (joinError != null) return json({'error': joinError}, 422);
      joined = true;
      return json({
        'data': {'event_id': 8, 'is_joined': true, 'participants_count': 6},
      });
    }
    if (path == '/api/events/validate-code') {
      return json({
        'data': {'is_success': true, 'status': 'success', 'message': 'ok'},
      });
    }
    return json({'message': 'not found'}, 404);
  });
}

Future<(ProviderContainer, _FakeEventServer)> _signedIn([
  void Function(_FakeEventServer)? configure,
]) async {
  SharedPreferences.setMockInitialValues({});
  final server = _FakeEventServer();
  configure?.call(server);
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
  return (container, server);
}

String _label(ProviderContainer container) =>
    EventHeroData.fromState(container.read(eventViewModelProvider)).actionLabel;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('join status and hero button', () {
    test('running event, not joined: "Ikuti Event"', () async {
      final (container, _) = await _signedIn();

      final state = container.read(eventViewModelProvider);
      expect(state.joinStatus, EventJoinStatus.canJoin);
      expect(state.activeBabak.totalParticipants, 5);
      expect(_label(container), 'Ikuti Event');
      expect(EventHeroData.fromState(state).actionEnabled, isTrue);
    });

    test('running event, joined: "Lanjutkan Event"', () async {
      final (container, _) = await _signedIn((s) => s.joined = true);

      expect(
        container.read(eventViewModelProvider).joinStatus,
        EventJoinStatus.joined,
      );
      expect(_label(container), 'Lanjutkan Event');
    });

    test('not started: "Segera dimulai" and disabled', () async {
      final (container, _) = await _signedIn((s) {
        s.startsAt = DateTime.now().add(const Duration(hours: 2));
        s.endsAt = DateTime.now().add(const Duration(days: 1));
      });

      final state = container.read(eventViewModelProvider);
      expect(state.joinStatus, EventJoinStatus.notStarted);
      expect(_label(container), 'Segera dimulai');
      expect(EventHeroData.fromState(state).actionEnabled, isFalse);
    });

    test('ended: "Lihat Hasil", even if never joined', () async {
      final (container, _) = await _signedIn((s) {
        s.startsAt = DateTime.now().subtract(const Duration(days: 3));
        s.endsAt = DateTime.now().subtract(const Duration(days: 1));
      });

      expect(
        container.read(eventViewModelProvider).joinStatus,
        EventJoinStatus.ended,
      );
      expect(_label(container), 'Lihat Hasil');
    });

    test('empty offline repository reports ended join status', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      expect(
        container.read(eventViewModelProvider).joinStatus,
        EventJoinStatus.ended,
      );
    });
  });

  group('joinEvent', () {
    test('success joins and refreshes the state', () async {
      final (container, server) = await _signedIn();

      final error = await container
          .read(eventViewModelProvider.notifier)
          .joinEvent();

      expect(error, isNull);
      expect(
        server.requests.where((r) => r.url.path == '/api/events/8/join'),
        hasLength(1),
      );
      expect(
        container.read(eventViewModelProvider).joinStatus,
        EventJoinStatus.joined,
      );
      expect(_label(container), 'Lanjutkan Event');
    });

    test('server error is returned and the user stays unjoined', () async {
      final (container, _) = await _signedIn(
        (s) => s.joinError = 'Event belum dimulai.',
      );

      final error = await container
          .read(eventViewModelProvider.notifier)
          .joinEvent();

      expect(error, 'Event belum dimulai.');
      expect(
        container.read(eventViewModelProvider).joinStatus,
        EventJoinStatus.canJoin,
      );
    });
  });

  group('claiming before joining', () {
    test('claimKey is refused without calling the server', () async {
      final (container, server) = await _signedIn();

      final result = await container
          .read(eventViewModelProvider.notifier)
          .claimKey('11', 'CK01A');

      expect(result.status, EventValidationStatus.invalidCode);
      expect(result.message, 'Ikuti event dulu untuk mengklaim kode.');
      expect(
        server.requests.any((r) => r.url.path == '/api/events/validate-code'),
        isFalse,
      );
    });

    testWidgets('ensureEventJoined opens the dialog instead of scanning', (
      tester,
    ) async {
      final (container, _) = await _signedIn();
      var mayScan = true;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    mayScan = await ensureEventJoined(context),
                child: const Text('Pindai'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Pindai'));
      await tester.pumpAndSettle();

      expect(find.text('Ikuti Event?'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(mayScan, isFalse);
    });
  });

  group('EventJoinDialog', () {
    Future<void> openDialog(WidgetTester tester, ProviderContainer container) {
      return tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => EventJoinDialog.show(context),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('shows the summary and joins on "Ya, ikuti"', (tester) async {
      final (container, server) = await _signedIn();
      await openDialog(tester, container);
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Ikuti Event?'), findsOneWidget);
      expect(find.text('Festival Candi'), findsOneWidget);
      expect(find.text('Tiket Komodo'), findsOneWidget);
      expect(find.text('5 penjelajah'), findsOneWidget);

      await tester.tap(find.byKey(const Key('event-join-confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Ikuti Event?'), findsNothing);
      expect(server.joined, isTrue);
      expect(
        container.read(eventViewModelProvider).joinStatus,
        EventJoinStatus.joined,
      );
    });

    testWidgets('shows the server error and stays open', (tester) async {
      final (container, _) = await _signedIn(
        (s) => s.joinError = 'Event sudah selesai.',
      );
      await openDialog(tester, container);
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('event-join-confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('event-join-error')), findsOneWidget);
      expect(find.text('Event sudah selesai.'), findsOneWidget);
      expect(find.text('Ikuti Event?'), findsOneWidget);
    });

    testWidgets('"Batal" closes without joining', (tester) async {
      final (container, server) = await _signedIn();
      await openDialog(tester, container);
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(find.text('Ikuti Event?'), findsNothing);
      expect(server.joined, isFalse);
    });
  });
}
