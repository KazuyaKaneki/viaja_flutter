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
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/home/presentation/views/laporan_masalah_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/features/profile/data/repositories/account_remote_repository.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_account_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_badges_showcase.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_explorer_id_card.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_location_service.dart';

class _TestProfileRepo extends ProfileRepository {
  final List<FollowerUser> customFollowers;

  _TestProfileRepo({
    this.customFollowers = const [],
  });

  @override
  List<FollowerUser> getFollowers() => customFollowers;
}

class _FakeReportRepo extends ExplorationRepositoryImpl {
  final List<ExplorationDestination> items;

  const _FakeReportRepo(this.items);

  @override
  List<ExplorationDestination> getAllDestinations({
    DateTime? currentTime,
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  }) {
    return items;
  }
}

ExplorationDestination _dest({
  required String id,
  required String name,
  int? serverId,
  double distanceMeters = 120,
}) {
  return ExplorationDestination(
    id: id,
    serverId: serverId,
    name: name,
    category: 'Gunung & Alam',
    latitude: -7.05,
    longitude: 110.44,
    rating: 4.5,
    reviewCount: 10,
    xpReward: 100,
    isOpen: true,
    openingHours: '08:00-17:00',
    ticketPrice: 'Gratis',
    address: 'Semarang, Jawa Tengah',
    description: 'Destinasi uji coba.',
    distanceMeters: distanceMeters,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('B-006 / D10 issue reports', () {
    testWidgets('HomeHeaderWidget no longer shows warning triangle button', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: HomeHeaderWidget())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    });

    testWidgets(
      'LaporanMasalahView starts with empty attachments, defaults to nearest server destination, and submits POST /api/reports/issues',
      (tester) async {
        tester.view.physicalSize = const Size(400, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final requests = <http.Request>[];
        final client = MockClient((req) async {
          requests.add(req);
          return http.Response(
            jsonEncode({'message': 'Laporan diterima tim Viaja.'}),
            201,
          );
        });

        final destinations = [
          _dest(
            id: 'far',
            name: 'Candi Gedong Songo',
            serverId: 9,
            distanceMeters: 5000,
          ),
          _dest(
            id: 'near',
            name: 'Lawang Sewu',
            serverId: 3,
            distanceMeters: 150,
          ),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              apiClientProvider.overrideWithValue(
                ApiClient(client: client, baseUrl: 'http://fake.local'),
              ),
              explorationRepositoryProvider.overrideWithValue(
                _FakeReportRepo(destinations),
              ),
              locationServiceProvider.overrideWithValue(
                FakeLocationService(access: LocationAccess.denied),
              ),
            ],
            child: const MaterialApp(home: LaporanMasalahView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lawang Sewu'), findsOneWidget);
        expect(find.textContaining('laporan_bukti'), findsNothing);

        await tester.enterText(
          find.byKey(const ValueKey('laporan-description-field')),
          'Pin lokasi pintu masuk bergeser sekitar 200 meter dari gerbang.',
        );
        await tester.tap(find.text('Mendesak'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('laporan-submit-button')));
        await tester.pumpAndSettle();

        expect(requests, hasLength(1));
        expect(requests.single.method, 'POST');
        expect(requests.single.url.path, '/api/reports/issues');
        final payload = jsonDecode(requests.single.body) as Map<String, dynamic>;
        expect(payload['destination_id'], 3);
        expect(payload['priority'], 3);
        expect(find.text('Laporan Terkirim'), findsOneWidget);
      },
    );

    testWidgets('LaporanMasalahView shows server error and keeps form open', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = MockClient((req) async {
        return http.Response(
          jsonEncode({'message': 'Deskripsi laporan tidak valid.'}),
          422,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            apiClientProvider.overrideWithValue(
              ApiClient(client: client, baseUrl: 'http://fake.local'),
            ),
            explorationRepositoryProvider.overrideWithValue(
              _FakeReportRepo([_dest(id: 'near', name: 'Lawang Sewu', serverId: 3)]),
            ),
            locationServiceProvider.overrideWithValue(
              FakeLocationService(access: LocationAccess.denied),
            ),
          ],
          child: const MaterialApp(home: LaporanMasalahView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('laporan-description-field')),
        'Deskripsi cukup panjang untuk memicu error validasi server.',
      );
      await tester.tap(find.byKey(const ValueKey('laporan-submit-button')));
      await tester.pumpAndSettle();

      expect(find.text('Deskripsi laporan tidak valid.'), findsOneWidget);
      expect(find.text('Laporan Terkirim'), findsNothing);
      expect(find.byType(LaporanMasalahView), findsOneWidget);
    });

    testWidgets('ExplorationDetailSheet renders Laporkan masalah button', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final sheetController = DraggableScrollableController();
      addTearDown(sheetController.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            locationServiceProvider.overrideWithValue(
              FakeLocationService(access: LocationAccess.denied),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  ExplorationDetailSheet(
                    destination: _dest(
                      id: 'lawang',
                      name: 'Lawang Sewu',
                      serverId: 3,
                    ),
                    isAtLocation: false,
                    sheetController: sheetController,
                    initialExpanded: true,
                    onClose: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('detail-sheet-report-issue-button')),
        findsOneWidget,
      );
      expect(find.text('Laporkan masalah'), findsOneWidget);
    });
  });

  group('D20 delete account flow', () {
    test('AccountRemoteRepository.deleteAccount sends DELETE /api/me with password', () async {
      final requests = <http.Request>[];
      final client = MockClient((req) async {
        requests.add(req);
        return http.Response(jsonEncode({'message': 'Akun dihapus.'}), 200);
      });

      final repo = AccountRemoteRepository(
        ApiClient(client: client, baseUrl: 'http://fake.local', authToken: 'tok'),
      );
      await repo.deleteAccount(password: 'secret-pass');

      expect(requests, hasLength(1));
      expect(requests.single.method, 'DELETE');
      expect(requests.single.url.path, '/api/me');
      expect(jsonDecode(requests.single.body), {'password': 'secret-pass'});
    });

    testWidgets('Delete account shows 422 inline error then clears session on 200', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(420, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var attempts = 0;
      final client = MockClient((req) async {
        if (req.method == 'DELETE' && req.url.path == '/api/me') {
          attempts++;
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          if (body['password'] != 'correct-pass') {
            return http.Response(
              jsonEncode({'message': 'Kata sandi tidak sesuai.'}),
              422,
            );
          }
          return http.Response(jsonEncode({'message': 'Akun dihapus.'}), 200);
        }
        return http.Response(jsonEncode({'data': {}}), 200);
      });

      final container = ProviderContainer(
        overrides: <Override>[
          apiClientProvider.overrideWithValue(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(sessionProvider.future);
      await container.read(sessionProvider.notifier).signIn(
            const AuthResult(
              accessToken: 'tok-123',
              userId: '42',
              name: 'Rakha',
              email: 'rakha@example.com',
              role: 'user',
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ProfileMainView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Hapus Akun'));
      await tester.tap(find.text('Hapus Akun'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Akun Permanen?'), findsOneWidget);
      expect(find.textContaining('Penjelajah terhapus'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-password-field')),
        'wrong-pass',
      );
      await tester.tap(
        find.byKey(const ValueKey('delete-account-confirm-button')),
      );
      await tester.pumpAndSettle();

      expect(attempts, 1);
      expect(find.text('Kata sandi tidak sesuai.'), findsOneWidget);
      expect(container.read(sessionProvider).value?.isLoggedIn, isTrue);

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-password-field')),
        'correct-pass',
      );
      await tester.tap(
        find.byKey(const ValueKey('delete-account-confirm-button')),
      );
      await tester.pumpAndSettle();

      expect(attempts, 2);
      final session = container.read(sessionProvider).value!;
      expect(session.isLoggedIn, isFalse);
      expect(session.wasExpired, isFalse);
      expect(find.byType(WelcomeView), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump();
    });
  });

  group('B-011, B-015, B-017, MRZ, Teks', () {
    testWidgets('B-011 validates username format and shows 422 server error', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(420, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final client = MockClient((req) async {
        if (req.method == 'PUT' && req.url.path == '/api/me/profile') {
          return http.Response(
            jsonEncode({
              'message': 'Validation failed',
              'errors': {
                'username': ['Username sudah digunakan penjelajah lain.'],
              },
            }),
            422,
          );
        }
        return http.Response(jsonEncode({'data': {}}), 200);
      });

      final container = ProviderContainer(
        overrides: <Override>[
          apiClientProvider.overrideWithValue(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(sessionProvider.future);
      await container.read(sessionProvider.notifier).signIn(
            const AuthResult(
              accessToken: 'tok-123',
              userId: '42',
              name: 'Rakha',
              email: 'rakha@example.com',
              role: 'user',
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ProfileEditView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tersedia'), findsNothing);
      expect(find.byKey(const ValueKey('profile-edit-contributor-status')), findsOneWidget);
      expect(find.text('Penjelajah'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('profile-edit-username')),
        'INVALID USER!',
      );
      await tester.pump();
      expect(find.text('Format tidak valid'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('profile-edit-username')),
        'taken_user_99',
      );
      await tester.pump();
      expect(find.text('Dicek saat disimpan'), findsOneWidget);

      await tester.ensureVisible(find.text('Simpan Perubahan'));
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('profile-edit-username-error')),
        findsOneWidget,
      );
      expect(
        find.text('Username sudah digunakan penjelajah lain.'),
        findsOneWidget,
      );
    });

    testWidgets('B-015 hides follow button on signed-in user row', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final customRepo = _TestProfileRepo(
        customFollowers: const [
          FollowerUser(
            id: '42',
            name: 'Saya Sendiri',
            handle: '@saya_sendiri',
            avatarPath: 'assets/images/avatar_default.png',
            level: 5,
            visitedSpotsCount: 3,
            isFollowing: false,
            isFollower: true,
          ),
          FollowerUser(
            id: '99',
            name: 'Penjelajah Lain',
            handle: '@penjelajah_lain',
            avatarPath: 'assets/images/avatar_magelang.png',
            level: 4,
            visitedSpotsCount: 2,
            isFollowing: false,
            isFollower: true,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: <Override>[
          profileRepositoryProvider.overrideWithValue(customRepo),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(sessionProvider.future);
      await container.read(sessionProvider.notifier).signIn(
            const AuthResult(
              accessToken: 'tok-123',
              userId: '42',
              name: 'Saya Sendiri',
              email: 'saya@example.com',
              role: 'user',
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: FollowersView(initialTab: FollowTab.followers),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Saya Sendiri'), findsOneWidget);
      expect(find.text('Penjelajah Lain'), findsOneWidget);
      // Only Penjelajah Lain shows the '+ Ikuti' button; own row has none.
      expect(find.text('+ Ikuti'), findsOneWidget);
    });

    testWidgets('B-017 removes static Top 3% pill from ProfileBadgesShowcase', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfileBadgesShowcase(
              badges: const [],
              onViewAllTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Top 3%'), findsNothing);
    });

    testWidgets('MRZ preserves LV and title without 34-char truncation and animates', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProfileExplorerIdCard(
                name: 'Rakhmatullah Nusantara Pratama',
                username: 'rakhmatullah',
                levelTitle: 'Level 12 Penjelajah Nusantara',
                avatarPath: 'assets/images/avatar_default.png',
                coverPath: 'assets/images/avatar_magelang.png',
                animateMrz: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final mrzText = tester.widget<Text>(
        find.byKey(const ValueKey('profile-explorer-mrz')),
      );
      expect(mrzText.data, contains('LV12<PENJELAJAH<NUSANTARA'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Teks updates ProfileAccountSection labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfileAccountSection(
              onEditProfileTap: () {},
              onChangePasswordTap: () {},
              onLogoutTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Ubah Profil'), findsOneWidget);
      expect(find.text('Ubah Kata Sandi'), findsOneWidget);
      expect(find.text('Edit Profile'), findsNothing);
      expect(find.text('Ubah Password'), findsNothing);
    });
  });

  group('B-020 & Regresi contributor destination form', () {
    testWidgets(
      'shows all validation errors at once and offers Kamera/Galeri source sheet',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final client = MockClient((req) async {
          if (req.url.path == '/api/categories') {
            return http.Response(
              jsonEncode({
                'data': [
                  {'id': 7, 'name': 'Desa Wisata Adat'},
                ],
              }),
              200,
            );
          }
          if (req.url.path == '/api/contributor/destinations') {
            return http.Response(
              jsonEncode({'data': {'destinations': [], 'submissions': []}}),
              200,
            );
          }
          return http.Response(jsonEncode({'data': []}), 200);
        });

        final container = ProviderContainer(
          overrides: <Override>[
            apiClientProvider.overrideWithValue(
              ApiClient(client: client, baseUrl: 'http://fake.local'),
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
        await container.read(contributorViewModelProvider.notifier).load();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('destination-submit-button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('destination-cover-error')),
          findsOneWidget,
        );
        expect(
          find.text('Pilih minimal satu kategori destinasi.'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('destination-center-error')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('destination-hours-error')),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey('destination-cover-picker')),
        );
        await tester.tap(find.byKey(const ValueKey('destination-cover-picker')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('contributor-photo-source-camera')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('contributor-photo-source-gallery')),
          findsOneWidget,
        );
      },
    );
  });
}
