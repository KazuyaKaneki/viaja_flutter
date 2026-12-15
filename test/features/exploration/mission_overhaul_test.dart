import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/data/mappers/mission_server_mapper.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_check_in_success_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/mission_history/presentation/widgets/mission_history_parts.dart';
import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';
import 'package:viaja_app/features/profile/data/services/admin_curation_api_service.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_contribution_review_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_trail_section.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_check_in_gateway.dart';

class _WadukRepository extends ExplorationRepositoryImpl {
  _WadukRepository(ExplorationDestination waduk) : super(catalogExtras: [waduk]);
}

class _SpyAdminCurationApi extends AdminCurationApiService {
  _SpyAdminCurationApi() : super(ApiClient(baseUrl: 'http://localhost'));

  int? lastApprovedMissionId;
  int? lastApprovedBadgeId;

  @override
  Future<List<AdminDestinationSubmission>>
  fetchPendingDestinationSubmissions() async => const [];

  @override
  Future<void> approveMission(int id, {String? notes, int? badgeId}) async {
    lastApprovedMissionId = id;
    lastApprovedBadgeId = badgeId;
  }
}

class _FakeBadgeRemoteRepository extends BadgeRemoteRepository {
  _FakeBadgeRemoteRepository() : super(ApiClient(baseUrl: 'http://localhost'));

  @override
  Future<List<ProfileBadge>> fetchMissionBadges() async => const [
    ProfileBadge(
      id: 'server-badge-42',
      name: 'Penakluk Waduk',
      subtitle: 'Lencana Admin',
      location: 'Semarang',
      description: 'Tuntaskan misi waduk',
      category: BadgeCategory.mission,
      xpReward: 200,
      isUnlocked: false,
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'A1 Medallion: ExplorationMissionCard uses Cap Paspor pin by default and gold star when linkedBadge != null',
    (tester) async {
      const baseMission = ExplorationMission(
        id: 'm-1',
        title: 'Eksplorasi Waduk',
        xpReward: 300,
        waypointCount: 2,
        durationMinutes: 30,
        difficulty: 'Mudah',
      );
      const withBadge = ExplorationMission(
        id: 'm-2',
        title: 'Eksplorasi Candi',
        xpReward: 500,
        waypointCount: 3,
        durationMinutes: 45,
        difficulty: 'Sedang',
        linkedBadge: MissionLinkedBadge(
          id: '7',
          name: 'Penjaga Candi',
          description: 'Lencana khusus',
          xpReward: 200,
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ExplorationMissionCard(
                    mission: baseMission,
                    isAtLocation: true,
                    compact: true,
                  ),
                  SizedBox(height: 12),
                  ExplorationMissionCard(
                    mission: withBadge,
                    isAtLocation: true,
                    compact: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final medallions = tester
          .widgetList<MissionBadgeMedallion>(
            find.byKey(const ValueKey('mission-card-badge-compact')),
          )
          .toList();
      expect(medallions.length, 2);
      expect(medallions[0].badge.iconKey, 'pin');
      expect(medallions[1].badge.iconKey, 'star');
      expect(find.text('Misi terbuka — siap dimulai sekarang'), findsNWidgets(2));
    },
  );

  testWidgets(
    'Check-in sheet swap: ExplorationMainView swaps DetailSheet <-> CheckInSuccessSheet without stacking and restores on Nanti saja',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const mission = ExplorationMission(
        id: 'srv-mission-99',
        title: 'Jelajah Waduk',
        xpReward: 200,
        waypointCount: 1,
        durationMinutes: 20,
        difficulty: 'Mudah',
      );
      final serverRun = MissionServerMapper.run({
        'mission': {
          'id': 99,
          'title': 'Jelajah Waduk',
          'estimated_duration_mins': 20,
          'completion_bonus_xp': 100,
        },
        'progress': {'status': 'not_started'},
        'steps': [
          {
            'id': 991,
            'step_number': 1,
            'title': 'Gerbang Waduk',
            'verification': 'gps',
            'radius_meters': 50,
            'latitude': -7.05,
            'longitude': 110.44,
            'xp_reward': 100,
            'status': 'current',
          },
        ],
      });
      const waduk = ExplorationDestination(
        id: 'waduk-undip',
        serverId: 99,
        name: 'Waduk Undip',
        category: 'Danau & Air Terjun',
        latitude: -7.05,
        longitude: 110.44,
        rating: 4.5,
        reviewCount: 12,
        xpReward: 150,
        isOpen: true,
        openingHours: '24 jam',
        ticketPrice: 'Gratis',
        address: 'Semarang, Jawa Tengah',
        description: 'Waduk kampus',
        mission: mission,
      );
      const wadukCatalog = CatalogDestination(
        id: 'waduk-undip',
        name: 'Waduk Undip',
        location: 'Semarang, Jawa Tengah',
        category: 'Danau & Air Terjun',
        latitude: -7.05,
        longitude: 110.44,
        rating: 4.5,
        reviewCount: 12,
        xpReward: 150,
        openingHours: '24 jam',
        ticketPrice: 'Gratis',
        imagePath: '',
      );

      final container = ProviderContainer(
        overrides: [
          explorationRepositoryProvider.overrideWithValue(
            _WadukRepository(waduk),
          ),
          serverMissionRunProvider(99).overrideWith((ref) async => serverRun),
          checkInGatewayProvider.overrideWithValue(
            FakeCheckInGateway(
              xp: 150,
              checkedInAt: DateTime.utc(2026, 12, 2, 2, 15),
            ),
          ),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(serverMissionRunProvider(99).future);
      container.read(userLocationProvider.notifier).simulateAt(-7.05, 110.44);
      container.read(homeArrivalViewModelProvider.notifier).arriveAt(wadukCatalog);
      container.read(explorationViewModelProvider.notifier).selectDestination(waduk);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationDetailSheet), findsOneWidget);
      expect(find.byType(ExplorationCheckInSuccessSheet), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-checkin-now-button')),
      );
      await tester.pumpAndSettle();

      // Detail sheet hidden; check-in sheet shown in its place (not stacked).
      expect(find.byType(ExplorationDetailSheet), findsNothing);
      expect(find.byType(ExplorationCheckInSuccessSheet), findsOneWidget);
      expect(find.text('Check-in Berhasil!'), findsOneWidget);
      expect(find.text('+150 XP'), findsOneWidget);
      expect(find.text('MISI TERSEDIA'), findsOneWidget);
      expect(find.text('Misi terbuka — siap dimulai sekarang'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('checkin-success-later-button')),
      );
      await tester.pumpAndSettle();

      // Tapping Nanti saja restores ExplorationDetailSheet.
      expect(find.byType(ExplorationCheckInSuccessSheet), findsNothing);
      expect(find.byType(ExplorationDetailSheet), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'ActiveMissionView starts on navigating and MissionCompletedView renders Cap Paspor without unlockedBadge',
    (tester) async {
      final client = MockClient((request) async {
        final path = request.url.path;
        http.Response json(Object body) => http.Response(jsonEncode(body), 200);
        if (path == '/api/missions') {
          return json({
            'data': [
              {
                'id': 8,
                'destination_id': 8,
                'title': 'Eksplorasi Kawasan Undip',
              },
            ],
          });
        }
        if (path == '/api/missions/8/progress') {
          return json({
            'data': {
              'mission': {
                'id': 8,
                'title': 'Eksplorasi Kawasan Undip',
                'completion_bonus_xp': 200,
              },
              'progress': {'status': 'not_started'},
              'steps': [
                {
                  'id': 81,
                  'step_number': 1,
                  'title': 'Gerbang Utama Waduk',
                  'latitude': -7.05,
                  'longitude': 110.44,
                  'radius_meters': 50,
                  'xp_reward': 100,
                  'status': 'current',
                },
              ],
            },
          });
        }
        if (path == '/api/missions/8/steps/verify') {
          return json({
            'data': {
              'verified': true,
              'rewards': {
                'xp_earned': 100,
                'accumulated_xp': 100,
                'completion_bonus_xp': 200,
                'badge_xp_awarded': 0,
              },
              'unlocked_badge': null,
              'progress': {
                'completed_steps': 1,
                'total_steps': 1,
                'mission_complete': true,
              },
            },
          });
        }
        return json({'data': {}});
      });

      const dest = ExplorationDestination(
        id: 'srv-8',
        serverId: 8,
        name: 'Waduk Undip',
        category: 'Danau & Air Terjun',
        latitude: -7.05,
        longitude: 110.44,
        rating: 4.5,
        reviewCount: 10,
        xpReward: 150,
        isOpen: true,
        openingHours: '24 jam',
        ticketPrice: 'Gratis',
        address: 'Semarang, Jawa Tengah',
        description: '',
      );

      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          apiClientProvider.overrideWithValue(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.runAsync(() async {
        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
        container.read(userLocationProvider.notifier).simulateAt(-7.05, 110.44);

        final notifier = container.read(
          explorationActiveMissionViewModelProvider.notifier,
        );
        notifier.startMission(dest);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });

      expect(
        container.read(explorationActiveMissionViewModelProvider).stage,
        ExplorationActiveMissionStage.navigating,
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byKey(const ValueKey('active-waypoint-distance-pill')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('active-waypoint-distance-pill')),
          matching: find.text('0 m'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('confirm-waypoint-arrival-button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('scan-qr-plakat-button')), findsNothing);
      expect(find.text('Jejak Nusantara · Babak 02'), findsNothing);
      expect(find.text('AP'), findsNothing);

      await tester.runAsync(() async {
        await container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .confirmCurrentWaypointArrival();
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const ValueKey('finish-mission-button')), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMissionCompletedView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('mission-completed-passport-stamp')),
        findsOneWidget,
      );
      expect(find.byType(MissionPassportStamp), findsOneWidget);
      expect(find.byType(BadgePatch), findsNothing);
      expect(find.text('Lihat di Riwayat Misi'), findsOneWidget);
    },
  );

  testWidgets(
    'MissionCompletedView renders BadgePatch when unlockedBadge is returned by server',
    (tester) async {
      final client = MockClient((request) async {
        final path = request.url.path;
        http.Response json(Object body) => http.Response(jsonEncode(body), 200);
        if (path == '/api/missions') {
          return json({
            'data': [
              {
                'id': 9,
                'destination_id': 9,
                'title': 'Ekspedisi Khusus',
                'badge': {
                  'id': 42,
                  'name': 'Penakluk Waduk',
                  'description': 'Tuntaskan misi waduk',
                  'xp_reward': 200,
                  'category': 'mission',
                },
              },
            ],
          });
        }
        if (path == '/api/missions/9/progress') {
          return json({
            'data': {
              'mission': {
                'id': 9,
                'title': 'Ekspedisi Khusus',
                'completion_bonus_xp': 200,
              },
              'progress': {'status': 'not_started'},
              'steps': [
                {
                  'id': 91,
                  'step_number': 1,
                  'title': 'Gerbang Waduk',
                  'latitude': -7.05,
                  'longitude': 110.44,
                  'radius_meters': 50,
                  'xp_reward': 100,
                  'status': 'current',
                },
              ],
            },
          });
        }
        if (path == '/api/missions/9/steps/verify') {
          return json({
            'data': {
              'verified': true,
              'rewards': {
                'xp_earned': 100,
                'accumulated_xp': 100,
                'completion_bonus_xp': 200,
                'badge_xp_awarded': 200,
              },
              'unlocked_badge': {
                'id': 42,
                'name': 'Penakluk Waduk',
                'description': 'Tuntaskan misi waduk',
                'xp_reward': 200,
                'category': 'mission',
              },
              'progress': {
                'completed_steps': 1,
                'total_steps': 1,
                'mission_complete': true,
              },
            },
          });
        }
        return json({'data': {}});
      });

      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          apiClientProvider.overrideWithValue(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
        ],
      );
      addTearDown(container.dispose);

      const dest = ExplorationDestination(
        id: 'srv-9',
        serverId: 9,
        name: 'Waduk Undip',
        category: 'Danau & Air Terjun',
        latitude: -7.05,
        longitude: 110.44,
        rating: 4.5,
        reviewCount: 10,
        xpReward: 150,
        isOpen: true,
        openingHours: '24 jam',
        ticketPrice: 'Gratis',
        address: 'Semarang',
        description: '',
      );

      final error = await tester.runAsync(() async {
        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
        container.read(userLocationProvider.notifier).simulateAt(-7.05, 110.44);

        final notifier = container.read(
          explorationActiveMissionViewModelProvider.notifier,
        );
        notifier.startMission(dest);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return notifier.confirmCurrentWaypointArrival();
      });
      expect(error, isNull);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMissionCompletedView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('mission-completed-admin-badge-card')),
        findsOneWidget,
      );
      expect(find.byType(BadgePatch), findsOneWidget);
      expect(find.text('Penakluk Waduk'), findsWidgets);
      expect(find.text('Lihat Lencana & Riwayat'), findsOneWidget);
    },
  );

  testWidgets(
    'AdminContributionReviewView loads mission badges and passes selected badgeId on approval',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final spyApi = _SpyAdminCurationApi();
      const pendingMission = AdminPendingMission(
        id: 55,
        title: 'Jejak Waduk',
        description: 'Telusuri tepi waduk',
        destinationName: 'Waduk Undip',
        destinationRegion: 'Semarang, Jawa Tengah',
        creatorName: 'Budi',
        difficulty: 'easy',
        estimatedDurationMins: 25,
        xpReward: 200,
      );

      SharedPreferences.setMockInitialValues({
        'session_has_seen_onboarding': true,
        'session_is_logged_in': true,
        'session_access_token': 'tok-admin',
        'session_user_id': '1',
        'session_user_role': 'admin',
      });
      final container = ProviderContainer(
        overrides: [
          adminCurationApiServiceProvider.overrideWithValue(spyApi),
          badgeRemoteRepositoryProvider.overrideWithValue(
            _FakeBadgeRemoteRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(sessionProvider.future);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AdminContributionReviewView(mission: pendingMission),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dropdown = find.byKey(
        const ValueKey('admin-mission-badge-dropdown'),
      );
      expect(dropdown, findsOneWidget);

      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Penakluk Waduk (+200 XP)').last);
      await tester.pumpAndSettle();

      final approveBtn = find.text('Setujui & Terbit');
      await tester.ensureVisible(approveBtn);
      await tester.tap(approveBtn);
      await tester.pumpAndSettle();

      expect(spyApi.lastApprovedMissionId, 55);
      expect(spyApi.lastApprovedBadgeId, 42);
    },
  );

  testWidgets(
    'ActiveMissionView disables confirm button when simulated pin is outside waypoint radius even with DEBUG ON',
    (tester) async {
      final client = MockClient((request) async {
        final path = request.url.path;
        http.Response json(Object body) => http.Response(jsonEncode(body), 200);
        if (path == '/api/missions') {
          return json({
            'data': [
              {
                'id': 12,
                'destination_id': 12,
                'title': 'Jejak Uji Radius',
              },
            ],
          });
        }
        if (path == '/api/missions/12/progress') {
          return json({
            'data': {
              'mission': {
                'id': 12,
                'title': 'Jejak Uji Radius',
                'completion_bonus_xp': 100,
              },
              'progress': {'status': 'not_started'},
              'steps': [
                {
                  'id': 121,
                  'step_number': 1,
                  'title': 'Teras Stupa',
                  'latitude': -7.6079,
                  'longitude': 110.2038,
                  'radius_meters': 50,
                  'xp_reward': 50,
                  'status': 'current',
                },
              ],
            },
          });
        }
        return json({'data': {}});
      });

      const dest = ExplorationDestination(
        id: 'srv-12',
        serverId: 12,
        name: 'Borobudur',
        category: 'Budaya & Candi',
        latitude: -7.6079,
        longitude: 110.2038,
        rating: 4.9,
        reviewCount: 100,
        xpReward: 150,
        isOpen: true,
        openingHours: '06:00 - 17:00',
        ticketPrice: 'Gratis',
        address: 'Magelang',
        description: '',
      );

      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          apiClientProvider.overrideWithValue(
            ApiClient(client: client, baseUrl: 'http://fake.local'),
          ),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.runAsync(() async {
        await container.read(sessionProvider.future);
        await container
            .read(sessionProvider.notifier)
            .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
        // Enable debug mode and simulate user ~130 m away from -7.6079, 110.2038.
        container.read(explorationDebugProvider.notifier).setEnabled(true);
        container
            .read(userLocationProvider.notifier)
            .simulateAt(-7.6090, 110.2038);
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .startMission(dest);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Dekati titik waypoint'), findsOneWidget);
      expect(find.text('Dalam area konfirmasi'), findsNothing);
      final btn = tester.widget<ElevatedButton>(
        find.byKey(const ValueKey('confirm-waypoint-arrival-button')),
      );
      expect(btn.onPressed, isNull);
    },
  );

  testWidgets(
    'Away mission lock: ExplorationDetailSheet locks in_progress mission when user is far from destination',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const borobudur = ExplorationDestination(
        id: 'srv-2',
        serverId: 2,
        name: 'Candi Borobudur',
        category: 'Budaya & Candi',
        latitude: -7.6079,
        longitude: 110.2038,
        rating: 4.9,
        reviewCount: 0,
        xpReward: 150,
        isOpen: true,
        openingHours: '',
        ticketPrice: 'Gratis',
        address: 'Jl. Badrawati, Borobudur, Magelang',
        description: '',
        mission: ExplorationMission(
          id: 'srv-mission-2',
          title: 'Jejak Relief Borobudur',
          xpReward: 300,
          waypointCount: 3,
          durationMinutes: 90,
          difficulty: '',
        ),
      );
      final inProgressRun = MissionServerMapper.run({
        'mission': {
          'id': 2,
          'title': 'Jejak Relief Borobudur',
          'estimated_duration_mins': 90,
          'completion_bonus_xp': 200,
        },
        'progress': {'status': 'in_progress'},
        'steps': [
          {
            'id': 21,
            'step_number': 1,
            'title': 'WP 1',
            'latitude': -7.6079,
            'longitude': 110.2038,
            'radius_meters': 50,
            'xp_reward': 100,
            'status': 'completed',
          },
          {
            'id': 22,
            'step_number': 2,
            'title': 'WP 2',
            'latitude': -7.6078,
            'longitude': 110.2039,
            'radius_meters': 50,
            'xp_reward': 100,
            'status': 'current',
          },
        ],
      });

      final container = ProviderContainer(
        overrides: [
          serverMissionRunsProvider(2).overrideWith(
            (ref) async => [inProgressRun],
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(serverMissionRunsProvider(2).future);
      // User is in Semarang (~66 km away from Borobudur).
      container.read(userLocationProvider.notifier).simulateAt(-7.05, 110.44);

      final sheetController = DraggableScrollableController();
      addTearDown(sheetController.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ExplorationDetailSheet(
                destination: borobudur,
                isAtLocation: false,
                sheetController: sheetController,
                onClose: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Trailing middot omitted when difficulty is empty.
      expect(find.text('2 waypoint · ±1j 30m'), findsOneWidget);
      expect(find.text('Lanjutkan Misi'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsWidgets);

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-start-mission-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationActiveMissionView), findsNothing);
      expect(
        find.text('Tiba di lokasi destinasi untuk melanjutkan misi.'),
        findsOneWidget,
      );
    },
  );
}
