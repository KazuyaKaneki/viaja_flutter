import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_application_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_account_section.dart';

class _Server {
  final List<http.Request> requests = [];
  Map<String, dynamic>? application;

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (request.url.path == '/api/contributor-application' &&
        request.method == 'GET') {
      return json({'data': application});
    }
    if (request.url.path == '/api/contributor-application' &&
        request.method == 'POST') {
      application = {
        'id': 12,
        ...jsonDecode(request.body) as Map<String, dynamic>,
        'status': 'pending',
      };
      return json({
        'data': application,
        'message': 'Permintaan kontributor berhasil dikirim.',
      }, 201);
    }
    return json({'message': 'Not found'}, 404);
  });
}

List<Override> _overrides(_Server server) => [
  apiClientProvider.overrideWithValue(
    ApiClient(client: server.client, baseUrl: 'http://fake.local'),
  ),
  tileLayerBuilderProvider.overrideWithValue((_) => const SizedBox.shrink()),
];

Future<void> _pump(WidgetTester tester, _Server server) async {
  tester.view.physicalSize = const Size(1080, 20000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(server),
      child: const MaterialApp(
        home: ContributorApplicationView(
          initialName: 'Rani Putri',
          initialLocation: 'Semarang',
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'profile account menu exposes the contributor application action',
    (tester) async {
      var opened = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfileAccountSection(
              onEditProfileTap: () {},
              onContributorApplicationTap: () => opened = true,
              onChangePasswordTap: () {},
              onLogoutTap: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ajukan sebagai Kontributor'));

      expect(opened, isTrue);
    },
  );

  testWidgets('a pending request is shown without allowing a duplicate', (
    tester,
  ) async {
    final server = _Server()
      ..application = {
        'id': 4,
        'name': 'Rani',
        'birth_date': '1998-06-15',
        'location': 'Semarang',
        'latitude': -6.96,
        'longitude': 110.4,
        'status': 'pending',
      };

    await _pump(tester, server);

    expect(find.text('Menunggu persetujuan'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('contributor-application-submit')),
      findsNothing,
    );
    expect(server.requests.where((r) => r.method == 'GET'), hasLength(1));
  });

  testWidgets('application form sends identity and selected map coordinates', (
    tester,
  ) async {
    final server = _Server();
    await _pump(tester, server);

    await tester.enterText(
      find.byKey(const ValueKey('contributor-application-name')),
      'Rani Pratama',
    );
    await tester.enterText(
      find.byKey(const ValueKey('contributor-application-location')),
      'Semarang, Jawa Tengah',
    );
    await tester.tap(
      find.byKey(const ValueKey('contributor-application-birth-date')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('contributor-picker-open')));
    await tester.pumpAndSettle();
    final map = find.byKey(const ValueKey('contributor-map-picker-map'));
    await tester.tapAt(tester.getCenter(map));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('picker-use-point')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('contributor-application-submit')),
    );
    await tester.tap(
      find.byKey(const ValueKey('contributor-application-submit')),
    );
    await tester.pumpAndSettle();

    final body = jsonDecode(
      server.requests.singleWhere((r) => r.method == 'POST').body,
    ) as Map<String, dynamic>;
    expect(body['name'], 'Rani Pratama');
    expect(body['birth_date'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    expect(body['location'], 'Semarang, Jawa Tengah');
    expect(body['latitude'], isA<num>());
    expect(body['longitude'], isA<num>());
    expect(find.text('Menunggu persetujuan'), findsOneWidget);
  });
}
