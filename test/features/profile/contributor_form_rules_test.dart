import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_content_management_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_photo.dart';

import '../../helpers/fake_location_service.dart';

const _cover = 'assets/images/avatar_default.png';
const _gallery = [
  'assets/images/avatar_default.png',
  'assets/images/avatar_default.png',
  'assets/images/avatar_default.png',
  'assets/images/avatar_default.png',
];

class _Server {
  final List<http.Request> requests = [];

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);
    final path = request.url.path;
    if (path == '/api/contributor/destinations' && request.method == 'POST') {
      return json({'message': 'Pengajuan destinasi dikirim.', 'data': {}}, 201);
    }
    if (path == '/api/contributor/destinations') {
      return json({
        'data': {'destinations': [], 'submissions': []},
      });
    }
    if (path == '/api/destinations') {
      return json({'data': [], 'last_page': 1});
    }
    if (path == '/api/categories') {
      return json({
        'data': [
          {'id': 7, 'name': 'Desa Wisata Adat'},
        ],
      });
    }
    return json({'data': []});
  });

  List<http.Request> posts() => requests
      .where(
        (r) => r.method == 'POST' && r.url.path == '/api/contributor/destinations',
      )
      .toList();
}

Future<void> _pump(WidgetTester tester, Widget view, _Server server) async {
  SharedPreferences.setMockInitialValues({
    'session_has_seen_onboarding': true,
    'session_is_logged_in': true,
    'session_access_token': 'tok-contrib',
    'session_user_id': '1',
    'session_user_role': 'contributor',
  });
  tester.view.physicalSize = const Size(1080, 20000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: <Override>[
      apiClientProvider.overrideWithValue(
        ApiClient(client: server.client, baseUrl: 'http://fake.local'),
      ),
      locationServiceProvider.overrideWithValue(
        FakeLocationService(access: LocationAccess.denied),
      ),
      tileLayerBuilderProvider.overrideWithValue(
        (_) => const SizedBox.shrink(),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(sessionProvider.future);
  await container.read(contributorViewModelProvider.notifier).load();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: view),
    ),
  );
  await tester.pumpAndSettle();
}

ContributorDestinationEntry _proposal(
  Map<String, dynamic> fields, {
  DestinationEntryStatus status = DestinationEntryStatus.rejected,
  int? submissionId = 6,
}) =>
    ContributorDestinationEntry(
      submissionId: submissionId,
      name: 'Taman Tembalang',
      region: '',
      status: status,
      fields: {
        'name': 'Taman Tembalang',
        'category_id': 7,
        'latitude': -7.05,
        'longitude': 110.44,
        ...fields,
      },
    );

Future<void> _submitDestination(WidgetTester tester) async {
  await tester.ensureVisible(
    find.byKey(const ValueKey('destination-submit-button')),
  );
  await tester.tap(find.byKey(const ValueKey('destination-submit-button')));
  await tester.pumpAndSettle();
}

ContributorMission _mission(List<ContributorMissionStep> steps) =>
    ContributorMission(
      id: 3,
      destinationId: 1,
      destinationName: 'Lawang Sewu',
      destinationLatitude: -6.984,
      destinationLongitude: 110.4108,
      title: 'Jejak Arsitektur',
      status: ContributionStatus.pending,
      steps: steps,
    );

void main() {
  group('mission steps are GPS arrival confirmation only', () {
    testWidgets('a new mission uses GPS confirmation with no photo or plaque fields', (
      tester,
    ) async {
      await _pump(tester, const ContributorAddMissionView(), _Server());

      expect(find.text('Verifikasi tiba GPS'), findsOneWidget);
      expect(find.textContaining('konfirmasi tiba di setiap titik'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('mission-step-photo-subject-0')),
        findsNothing,
      );
      expect(find.textContaining('Kode plakat'), findsNothing);
      expect(find.textContaining('Kode cadangan'), findsNothing);
    });

    testWidgets(
      'editing a legacy photo step opens cleanly as GPS arrival without convert prompt',
      (tester) async {
        await _pump(
          tester,
          ContributorAddMissionView(
            mission: _mission(const [
              ContributorMissionStep(
                title: 'Gerbang',
                latitude: -6.9841,
                longitude: 110.4109,
                isPhotoCheck: true,
                photoSubject: 'Gapura',
              ),
            ]),
          ),
          _Server(),
        );

        expect(
          find.byKey(const ValueKey('mission-step-gps-notice-0')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('mission-step-photo-subject-0')),
          findsNothing,
        );
        expect(find.text('Verifikasi tiba GPS'), findsOneWidget);
      },
    );

    testWidgets(
      'missing mission destination and step point show red inline errors without SnackBar',
      (tester) async {
        await _pump(tester, const ContributorAddMissionView(), _Server());

        await tester.ensureVisible(
          find.byKey(const ValueKey('mission-submit-button')),
        );
        await tester.tap(find.byKey(const ValueKey('mission-submit-button')));
        await tester.pumpAndSettle();

        expect(find.text('Pilih destinasi misi.'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('mission-step-point-error-0')),
          findsOneWidget,
        );
        expect(find.text('Taruh titik langkah 1 di peta.'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
      },
    );

    testWidgets(
      'missing event schedule and posts show red inline errors without SnackBar',
      (tester) async {
        await _pump(tester, const ContributorEventFormView(), _Server());

        await tester.ensureVisible(
          find.byKey(const ValueKey('event-submit-button')),
        );
        await tester.tap(find.byKey(const ValueKey('event-submit-button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('event-schedule-error')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('event-posts-error')), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
      },
    );

    testWidgets('the profile menu describes GPS check-in steps', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ContributorContentManagementSection(
                activeDestinationsCount: 1,
                activeEventsCount: 1,
                activeMissionsCount: 1,
                onDestinationsTap: () {},
                onEventsTap: () {},
                onMissionsTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Check-in GPS di destinasi'), findsOneWidget);
      expect(find.textContaining('foto objek'), findsNothing);
    });
  });

  group('destination form', () {
    testWidgets('the cover photo is required', (tester) async {
      await _pump(
        tester,
        ContributorDestinationFormView(entry: _proposal({})),
        _Server(),
      );

      await _submitDestination(tester);

      expect(find.text('Unggah foto sampul destinasi.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('destination-cover-error')),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('hours must be chosen; "Belum tahu" is an explicit answer', (
      tester,
    ) async {
      final server = _Server();
      await _pump(
        tester,
        ContributorDestinationFormView(
          entry: _proposal(
            {'cover_image_url': _cover},
            status: DestinationEntryStatus.pendingCreate,
            submissionId: null,
          ),
        ),
        server,
      );

      await _submitDestination(tester);

      expect(find.textContaining('Isi jam buka'), findsOneWidget);
      expect(server.posts(), isEmpty);

      await tester.tap(find.text('Belum tahu'));
      await tester.pumpAndSettle();
      await _submitDestination(tester);

      final body = jsonDecode(server.posts().single.body) as Map<String, dynamic>;
      expect(body['opening_hours'], isNull);
      expect(body['cover_image_url'], _cover);
    });

    testWidgets('chosen hours are sent as shown in the form', (tester) async {
      final server = _Server();
      await _pump(
        tester,
        ContributorDestinationFormView(
          entry: _proposal(
            {'cover_image_url': _cover},
            status: DestinationEntryStatus.pendingCreate,
            submissionId: null,
          ),
        ),
        server,
      );

      await tester.tap(find.text('Buka').first);
      await tester.pumpAndSettle();
      expect(find.text('Buka 08:00'), findsOneWidget);
      expect(find.text('Tutup 17:00'), findsOneWidget);
      await _submitDestination(tester);

      final body = jsonDecode(server.posts().single.body) as Map<String, dynamic>;
      final monday = (body['opening_hours'] as Map<String, dynamic>)['mon'];
      expect(monday, [
        ['08:00', '17:00'],
      ]);
    });

    testWidgets('the gallery is sent as visual_spots and holds four photos '
        'at most', (tester) async {
      final server = _Server();
      await _pump(
        tester,
        ContributorDestinationFormView(
          entry: _proposal({
            'cover_image_url': _cover,
            'visual_spots': [
              for (var i = 0; i < 2; i++)
                {'title': 'Foto ${i + 1}', 'image_url': _gallery[i]},
            ],
          }),
        ),
        server,
      );

      expect(
        find.byKey(const ValueKey('destination-gallery-add')),
        findsOneWidget,
      );

      await tester.tap(find.text('Buka').first);
      await tester.pumpAndSettle();
      await _submitDestination(tester);

      final body = jsonDecode(server.posts().single.body) as Map<String, dynamic>;
      expect(body['visual_spots'], [
        {'title': 'Foto 1', 'image_url': _gallery[0]},
        {'title': 'Foto 2', 'image_url': _gallery[1]},
      ]);
    });

    testWidgets('no add button once four gallery photos are present', (
      tester,
    ) async {
      await _pump(
        tester,
        ContributorDestinationFormView(
          entry: _proposal({
            'cover_image_url': _cover,
            'visual_spots': [
              for (var i = 0; i < 4; i++)
                {'title': 'Foto ${i + 1}', 'image_url': _gallery[i]},
            ],
          }),
        ),
        _Server(),
      );

      expect(find.byKey(const ValueKey('destination-gallery-add')), findsNothing);
    });
  });

  group('photo rules', () {
    test('accepts JPG, PNG and WebP up to 5 MB', () {
      for (final name in ['a.jpg', 'b.JPEG', 'c.png', 'd.webp']) {
        expect(validateContributorPhoto(path: '/x/$name', bytes: 1000), isNull);
      }
      expect(
        validateContributorPhoto(
          path: '/x/a.jpg',
          bytes: contributorPhotoMaxBytes,
        ),
        isNull,
      );
    });

    test('refuses other formats and photos over 5 MB', () {
      expect(
        validateContributorPhoto(path: '/x/a.gif', bytes: 10),
        'Foto harus berformat JPG, PNG, atau WebP.',
      );
      expect(
        validateContributorPhoto(path: '/x/noext', bytes: 10),
        isNotNull,
      );
      expect(
        validateContributorPhoto(
          path: '/x/a.jpg',
          bytes: contributorPhotoMaxBytes + 1,
        ),
        'Ukuran foto maksimal 5 MB.',
      );
    });

    test('photos are shrunk to 1920 px on the longest side', () {
      expect(contributorPhotoMaxSide, 1920);
      expect(contributorPhotoQuality, inInclusiveRange(1, 100));
    });
  });
}
