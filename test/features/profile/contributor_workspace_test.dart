import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_manage_participants_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_destinations_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_missions_view.dart';

/// Fake `/api/contributor/*` endpoints with one live destination that has
/// a pending change, one rejected proposal, two events and one mission.
class _FakeContributorServer {
  final List<http.Request> requests = [];
  final List<Map<String, dynamic>> events = [
    {
      'id': 8,
      'title': 'Berburu Kode Kota Lama',
      'status': 'published',
      'start_time': '2026-10-01T01:00:00Z',
      'end_time': '2026-12-01T10:00:00Z',
      'grand_prize_name': 'Voucher menginap',
      'participants_count': 4,
      'spread_km': 1.2,
      'event_destinations': [
        {
          'destination_id': 1,
          'key_clue': 'Di tiang lampu sisi utara gerbang.',
          'code': 'LAWANG1',
          'points': 50,
          'destination': {
            'name': 'Lawang Sewu',
            'city': 'Semarang',
            'latitude': -6.984,
            'longitude': 110.4108,
          },
        },
      ],
    },
    {
      'id': 9,
      'title': 'Jelajah Dieng',
      'status': 'rejected',
      'review_notes': 'Jadwal bertabrakan dengan event lain.',
      'start_time': '2026-11-10T01:00:00Z',
      'end_time': '2026-11-12T10:00:00Z',
      'participants_count': 0,
      'spread_km': 3.4,
      'event_destinations': [],
    },
  ];

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (path == '/api/contributor/destinations' && request.method == 'GET') {
      return json({
        'data': {
          'destinations': [
            {
              'id': 1,
              'name': 'Lawang Sewu',
              'city': 'Semarang',
              'province': 'Jawa Tengah',
              'latitude': -6.984,
              'longitude': 110.4108,
              'category_id': 2,
              'created_at': '2026-09-01T00:00:00Z',
              'reviews_count': 3,
              'reviews_avg_rating': 4.5,
              'favorited_by_users_count': 2,
              'visited_by_users_count': 7,
              'timezone': 'Asia/Jakarta',
              'opening_hours': {
                for (final day in [
                  'mon',
                  'tue',
                  'wed',
                  'thu',
                  'fri',
                  'sat',
                  'sun',
                ])
                  day: [
                    ['08:00', '20:00'],
                  ],
              },
              'ticket_prices': [
                {
                  'type': 'entry',
                  'label': 'Dewasa',
                  'amount': 20000,
                  'days': 'all',
                },
              ],
              'ticket_price_min': 20000,
            },
          ],
          'submissions': [
            {
              'id': 5,
              'action': 'update',
              'status': 'pending',
              'destination_id': 1,
              'name': 'Lawang Sewu',
              'payload': <String, dynamic>{},
              'created_at': '2026-10-20T00:00:00Z',
            },
            {
              'id': 6,
              'action': 'create',
              'status': 'rejected',
              'destination_id': null,
              'name': 'Curug Lawe',
              'payload': {'name': 'Curug Lawe', 'city': 'Semarang'},
              'review_notes': 'Foto sampul buram.',
              'created_at': '2026-10-21T00:00:00Z',
            },
          ],
        },
      });
    }
    if (path == '/api/contributor/destinations' && request.method == 'POST') {
      return json({'message': 'Pengajuan destinasi dikirim.', 'data': {}}, 201);
    }
    if (path == '/api/contributor/events' && request.method == 'GET') {
      return json({'data': events});
    }
    if (path == '/api/contributor/events' && request.method == 'POST') {
      return json({
        'message': 'Tanggal mulai harus setelah sekarang.',
        'errors': {
          'start_time': ['Tanggal mulai harus setelah sekarang.'],
        },
      }, 422);
    }
    if (path == '/api/contributor/events/8/participants') {
      return json({
        'data': {
          'participants': [
            {
              'user_id': 21,
              'name': 'Sari Penjelajah',
              'username': 'sari',
              'keys_found': 1,
              'total_keys': 1,
              'last_claimed_at': '2026-10-02T03:00:00Z',
            },
            {
              'user_id': 22,
              'name': 'Budi',
              'keys_found': 0,
              'total_keys': 1,
            },
          ],
        },
      });
    }
    if (path == '/api/contributor/missions') {
      return json({
        'data': [
          {
            'id': 3,
            'destination_id': 1,
            'title': 'Jejak Arsitektur',
            'difficulty': 'medium',
            'estimated_duration_mins': 45,
            'xp_reward': 200,
            'status': 'pending',
            'destination': {
              'name': 'Lawang Sewu',
              'latitude': -6.984,
              'longitude': 110.4108,
            },
            'steps': [
              {
                'title': 'Gerbang',
                'latitude': -6.9841,
                'longitude': 110.4109,
                'geofence_radius_meters': 40,
                'xp_reward': 100,
              },
              {
                'title': 'Menara',
                'latitude': -6.9838,
                'longitude': 110.4105,
                'xp_reward': 100,
                'qr_payload_hash': 'abc',
              },
            ],
          },
        ],
      });
    }
    if (path == '/api/destinations') {
      return json({
        'data': {
          'data': [
            {
              'id': 1,
              'name': 'Lawang Sewu',
              'city': 'Semarang',
              'latitude': -6.984,
              'longitude': 110.4108,
            },
            {
              'id': 2,
              'name': 'Kota Lama',
              'city': 'Semarang',
              'latitude': -6.968,
              'longitude': 110.428,
            },
            {
              'id': 3,
              'name': 'Raja Ampat',
              'city': 'Raja Ampat',
              'latitude': -0.5,
              'longitude': 130.5,
            },
          ],
        },
      });
    }
    if (path == '/api/categories') {
      return json({
        'data': [
          {'id': 2, 'name': 'Sejarah'},
          {'id': 4, 'name': 'Alam'},
        ],
      });
    }
    return json({'message': 'Not found'}, 404);
  });

  List<http.Request> sent(String method, String path) => requests
      .where((r) => r.method == method && r.url.path == path)
      .toList();
}

List<Override> _overrides(_FakeContributorServer server) => [
  apiClientProvider.overrideWithValue(
    ApiClient(client: server.client, baseUrl: 'http://fake.local'),
  ),
  tileLayerBuilderProvider.overrideWithValue((_) => const SizedBox.shrink()),
];

Future<ProviderContainer> _loaded(_FakeContributorServer server) async {
  final container = ProviderContainer(overrides: _overrides(server));
  addTearDown(container.dispose);
  await container.read(contributorViewModelProvider.notifier).load();
  return container;
}

final _formScrollable = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

Future<void> _pumpView(
  WidgetTester tester,
  _FakeContributorServer server,
  Widget view, {
  double height = 2400,
}) async {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(server),
      child: MaterialApp(home: view),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Contributor workspace', () {
    test('loads destinations, proposals, events and missions from the '
        'server', () async {
      final container = await _loaded(_FakeContributorServer());
      final state = container.read(contributorViewModelProvider);

      expect(state.errorMessage, isNull);
      final entries = state.destinations.entries;
      expect(entries, hasLength(2));
      final lawang = entries.firstWhere((e) => e.destinationId == 1);
      expect(lawang.status, DestinationEntryStatus.pendingChange);
      expect(lawang.averageRating, 4.5);
      expect(lawang.info.ticketSummary, isNotNull);
      final curug = entries.firstWhere((e) => e.name == 'Curug Lawe');
      expect(curug.status, DestinationEntryStatus.rejected);
      expect(curug.reviewNotes, 'Foto sampul buram.');
      expect(curug.canEdit, isTrue);

      expect(state.publishedEventsCount, 1);
      expect(state.publishedMissionsCount, 0);
      expect(state.missions.single.steps.last.hasPlaque, isTrue);
      expect(state.destinationOptions, hasLength(3));
      expect(state.categories.map((c) => c.name), ['Sejarah', 'Alam']);
    });

    test('a proposal is sent as structured fields and the list reloads', () async {
      final server = _FakeContributorServer();
      final container = await _loaded(server);
      final loads = server.sent('GET', '/api/contributor/destinations').length;

      final error = await container
          .read(contributorViewModelProvider.notifier)
          .proposeDestination({
            'name': 'Curug Lawe',
            'category_id': 4,
            'latitude': -7.1,
            'longitude': 110.3,
            'opening_hours': {
              'sat': [
                ['07:00', '17:00'],
              ],
            },
            'ticket_prices': [
              {'type': 'entry', 'label': 'Dewasa', 'amount': 10000},
            ],
          });

      expect(error, isNull);
      final body =
          jsonDecode(
                server.sent('POST', '/api/contributor/destinations').single.body,
              )
              as Map<String, dynamic>;
      expect(body['opening_hours'], {
        'sat': [
          ['07:00', '17:00'],
        ],
      });
      expect(
        server.sent('GET', '/api/contributor/destinations'),
        hasLength(loads + 1),
      );
    });

    test('a server validation message is returned to the form', () async {
      final container = await _loaded(_FakeContributorServer());

      final error = await container
          .read(contributorViewModelProvider.notifier)
          .saveEvent(
            ContributorEventDraft(
              title: 'Event Lampau',
              startTime: DateTime(2020),
              endTime: DateTime(2020, 1, 2),
              posts: const [
                ContributorEventPost(
                  destinationId: 1,
                  destinationName: 'Lawang Sewu',
                  keyClue: 'Di tiang lampu sisi utara.',
                ),
              ],
            ),
          );

      expect(error, 'Tanggal mulai harus setelah sekarang.');
    });

    test('event spread is the farthest post from the centre', () {
      expect(eventSpreadKm(const [LatLng(-6.984, 110.4108)]), 0);
      final nearby = eventSpreadKm(const [
        LatLng(-6.984, 110.4108),
        LatLng(-6.968, 110.428),
      ]);
      expect(nearby, inInclusiveRange(1, 2));
      final farApart = eventSpreadKm(const [
        LatLng(-6.984, 110.4108),
        LatLng(-0.5, 130.5),
      ]);
      expect(farApart, greaterThan(eventMaxSpreadKm));
    });

    testWidgets('Destinasi Saya shows status, ratings and admin notes', (
      tester,
    ) async {
      await _pumpView(
        tester,
        _FakeContributorServer(),
        const ContributorMyDestinationsView(),
      );

      expect(find.text('Lawang Sewu'), findsOneWidget);
      expect(find.text('Perubahan Ditinjau'), findsOneWidget);
      expect(find.text('4.5 (3)'), findsOneWidget);
      expect(find.text('Curug Lawe'), findsOneWidget);
      expect(find.textContaining('Foto sampul buram.'), findsOneWidget);
      expect(find.text('Perbaiki & Kirim Ulang'), findsOneWidget);
      // A destination with a change under review cannot be edited again.
      expect(find.byKey(const ValueKey('destination-edit-dest-1')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('destination-filter-rejected')));
      await tester.pumpAndSettle();
      expect(find.text('Lawang Sewu'), findsNothing);
      expect(find.text('Curug Lawe'), findsOneWidget);
    });

    testWidgets('the destination form asks for a category and a map point '
        'before sending', (tester) async {
      final server = _FakeContributorServer();
      // Tall enough that every section of the form is built.
      await _pumpView(
        tester,
        server,
        const ContributorDestinationFormView(),
        height: 20000,
      );

      await tester.enterText(
        find.byKey(const ValueKey('destination-name-field')),
        'Curug Lawe',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('destination-submit-button')),
      );
      await tester.tap(find.byKey(const ValueKey('destination-submit-button')));
      await tester.pump();

      expect(find.text('Pilih kategori destinasi.'), findsOneWidget);
      expect(server.sent('POST', '/api/contributor/destinations'), isEmpty);
      for (final section in ['Jam Buka', 'Biaya', 'Cara ke Sana']) {
        expect(find.text(section), findsOneWidget);
      }
    });

    testWidgets('editing a destination fills its hours and prices', (
      tester,
    ) async {
      final server = _FakeContributorServer();
      final container = await _loaded(server);
      final entry = container
          .read(contributorViewModelProvider)
          .destinations
          .entries
          .firstWhere((e) => e.destinationId == 1);

      await _pumpView(
        tester,
        server,
        ContributorDestinationFormView(entry: entry),
        height: 20000,
      );

      expect(find.text('Ajukan Perubahan'), findsOneWidget);
      expect(find.text('Lawang Sewu'), findsOneWidget);
      expect(find.text('Buka 08:00'), findsOneWidget);
      expect(find.text('Tutup 20:00'), findsOneWidget);
      expect(find.text('Dewasa'), findsOneWidget);
      expect(find.text('20000'), findsOneWidget);
    });

    testWidgets('Event Saya shows phases, notes and participants', (
      tester,
    ) async {
      await _pumpView(
        tester,
        _FakeContributorServer(),
        const ContributorMyEventsView(),
      );

      expect(find.text('Berburu Kode Kota Lama'), findsOneWidget);
      expect(find.text('Berlangsung'), findsOneWidget);
      expect(find.text('4 penjelajah ikut'), findsOneWidget);
      expect(
        find.textContaining('Jadwal bertabrakan dengan event lain.'),
        findsOneWidget,
      );
      // A running event can be neither edited nor deleted.
      expect(find.byKey(const ValueKey('event-edit-8')), findsNothing);
      expect(find.byKey(const ValueKey('event-delete-8')), findsNothing);
      expect(find.byKey(const ValueKey('event-edit-9')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('event-participants-8')));
      await tester.pumpAndSettle();

      expect(find.byType(ContributorManageParticipantsView), findsOneWidget);
      expect(find.text('2 peserta · 1 menemukan semua kode'), findsOneWidget);
      expect(find.text('Sari Penjelajah'), findsOneWidget);
      expect(find.text('1/1 kode'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('participant-search')),
        'budi',
      );
      await tester.pump();
      expect(find.text('Sari Penjelajah'), findsNothing);
      expect(find.text('Budi'), findsOneWidget);
    });

    testWidgets('the event form warns when posts are too far apart', (
      tester,
    ) async {
      await _pumpView(
        tester,
        _FakeContributorServer(),
        const ContributorEventFormView(),
      );

      for (final id in [1, 3]) {
        await tester.ensureVisible(
          find.byKey(const ValueKey('event-add-post')),
        );
        await tester.tap(find.byKey(const ValueKey('event-add-post')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('event-post-option-$id')));
        await tester.pumpAndSettle();
      }

      expect(find.byKey(const ValueKey('event-post-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('event-post-3')), findsOneWidget);
      expect(find.textContaining('(maks 100 km)'), findsOneWidget);
    });

    testWidgets('Misi Saya lists steps, plaques and difficulty', (
      tester,
    ) async {
      await _pumpView(
        tester,
        _FakeContributorServer(),
        const ContributorMyMissionsView(),
      );

      expect(find.text('Jejak Arsitektur'), findsOneWidget);
      expect(
        find.text('Sedang · ± 45 menit · 2 langkah · 1 plakat · 200 XP'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('mission-edit-3')));
      await tester.pumpAndSettle();

      expect(find.byType(ContributorAddMissionView), findsOneWidget);
      expect(find.text('Ubah Usulan Misi'), findsOneWidget);
      expect(find.byKey(const ValueKey('mission-step-1')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Kode plakat lama tidak bisa ditampilkan'),
        300,
        scrollable: _formScrollable,
      );
    });
  });
}
