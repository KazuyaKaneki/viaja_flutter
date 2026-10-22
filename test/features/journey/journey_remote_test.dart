import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_remote_repository.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';

import '../../helpers/fake_auth_repository.dart';

Map<String, dynamic> _journeyJson() => {
  'total_km': 2.85,
  'monthly_km': 2.85,
  'last_7_days': [
    {'date': '2026-10-16', 'km': 0},
    {'date': '2026-10-17', 'km': 0},
    {'date': '2026-10-18', 'km': 0},
    {'date': '2026-10-19', 'km': 0},
    {'date': '2026-10-20', 'km': 1.75},
    {'date': '2026-10-21', 'km': 0},
    {'date': '2026-10-22', 'km': 1.1},
  ],
  'check_ins_count': 3,
  'destinations_visited': 3,
  'completed_missions': 1,
};

ProviderContainer _container(MockClient client) {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: client, baseUrl: 'http://fake.local'),
      ),
      journeyClockProvider.overrideWithValue(() => DateTime(2026, 10, 22, 10)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

MockClient _okClient() => MockClient(
  (request) async =>
      http.Response(jsonEncode({'data': _journeyJson(), 'message': 'ok'}), 200),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('ServerJourney parses the server payload', () {
    final journey = ServerJourney.fromJson(_journeyJson());
    expect(journey.totalKm, 2.85);
    expect(journey.lastSevenDays, hasLength(7));
    expect(journey.lastSevenDays[4].date, DateTime(2026, 10, 20));
    expect(journey.lastSevenDays[4].km, 1.75);
    expect(journey.checkInsCount, 3);
    expect(journey.completedMissions, 1);
  });

  test('the journey screen uses server stats after refresh', () async {
    final container = _container(_okClient());

    final ok = await container.read(serverJourneyProvider.notifier).refresh();
    final state = container.read(journeyViewModelProvider);

    expect(ok, isTrue);
    expect(state.totalDistanceKm, 2.85);
    expect(state.monthlyDistanceKm, 2.85);
    expect(state.checkIns, 3);
    expect(state.destinationsVisited, 3);
    expect(state.completedMissions, 1);
    expect(state.weekDays.map((d) => d.km), [0, 0, 0, 0, 1.75, 0, 1.1]);
    expect(state.weekDays.last.isToday, isTrue);
    expect(state.weekDays.last.date, DateTime(2026, 10, 22));
  });

  test('logout clears the server journey', () async {
    final container = _container(_okClient());
    await container.read(sessionProvider.future);
    await container
        .read(sessionProvider.notifier)
        .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
    await container.read(serverJourneyProvider.notifier).refresh();
    expect(container.read(serverJourneyProvider), isNotNull);

    await container.read(sessionProvider.notifier).signOut();

    expect(container.read(serverJourneyProvider), isNull);
  });

  test('RemoteProfile reads distance_km', () {
    final profile = RemoteProfile.fromJson({
      'data': {'id': '3', 'name': 'Viaja', 'distance_km': 2.85},
    });
    expect(profile.distanceKm, 2.85);
    expect(RemoteProfile.fromJson({'id': '3'}).distanceKm, isNull);
  });
}
