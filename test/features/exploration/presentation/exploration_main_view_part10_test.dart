import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_geo_point.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_check_in_record.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_waypoint_verification_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';

void main() {
  testWidgets(
    'T156: Bagikan ke Feeds membuka buat postingan berlencana, +50 XP hanya setelah publikasi sekali, lalu klaim hadiah',
    (WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);

      for (int i = 0; i < 5; i++) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .markCurrentWaypointVerified();
        if (i < 4) {
          container
              .read(explorationActiveMissionViewModelProvider.notifier)
              .advanceToNextWaypoint();
        }
      }

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMissionCompletedView()),
        ),
      );
      await tester.pumpAndSettle();

      final prevXp = container.read(userProgressProvider).weeklyXp;
      await tester.ensureVisible(
        find.byKey(const ValueKey('share-to-feeds-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('share-to-feeds-button')));
      await tester.pumpAndSettle();

      expect(find.byType(FeedCreatePostView), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey('feed-badge-attachment-borobudur-master-kuil'),
        ),
        findsOneWidget,
      );
      expect(container.read(userProgressProvider).weeklyXp, equals(prevXp));

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(FeedCreatePostView), findsNothing);
      expect(container.read(userProgressProvider).weeklyXp, equals(prevXp));
      expect(find.text('Berhasil dibagikan ke Feeds!'), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey('share-to-feeds-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('share-to-feeds-button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Publikasikan Postingan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publikasikan Postingan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      expect(find.byType(FeedCreatePostView), findsNothing);
      // Not signed in: the post stays on the device and gives no local XP.
      expect(container.read(userProgressProvider).weeklyXp, equals(prevXp));
      expect(find.text('Berhasil dibagikan ke Feeds!'), findsOneWidget);
      expect(find.text('Dibagikan'), findsOneWidget);
      final sharedPost = container.read(feedsViewModelProvider).posts.first;
      expect(sharedPost.badge?.id, equals('borobudur-master-kuil'));
      expect(
        sharedPost.caption,
        'Baru saja menuntaskan Tantangan Borobudur dan meraih lencana Borobudur!',
      );

      await tester.tap(find.byKey(const ValueKey('share-to-feeds-button')));
      await tester.pumpAndSettle();
      expect(find.byType(FeedCreatePostView), findsNothing);
      expect(container.read(userProgressProvider).weeklyXp, equals(prevXp));

      await tester.tap(
        find.byKey(const ValueKey('claim-mission-reward-button')),
      );
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationActiveMissionViewModelProvider)
            .isFinalRewardClaimed,
        isTrue,
      );
    },
  );

  testWidgets(
    'T157: Cancel confirmation dialog flow cancels active mission and resets state',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .skipPreparingRoute();
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-active-mission'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ExplorationActiveMissionView(),
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('open-active-mission')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('active-mission-pause-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('pause-mission-dialog')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('cancel-mission-button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('cancel-mission-dialog')),
        findsOneWidget,
      );
      expect(find.text('Batalkan Misi?'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('confirm-cancel-mission-button')),
      );
      await tester.pumpAndSettle();

      final state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.isMissionActive, isFalse);
      expect(state.completedCount, equals(0));
    },
  );

  testWidgets(
    'T158: Save and exit temporarily preserves waypoint progress and briefing shows resume button',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .skipPreparingRoute();
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .advanceToNextWaypoint();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-active-mission-save'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ExplorationActiveMissionView(),
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('open-active-mission-save')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('active-mission-pause-button')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('save-exit-mission-button')));
      await tester.pumpAndSettle();

      final state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.isMissionActive, isFalse);
      expect(state.isSessionPaused, isTrue);
      expect(state.completedCount, equals(1));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationMissionBriefingView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lanjutkan Misi (1/5 Waypoint)'), findsOneWidget);
    },
  );

  testWidgets(
    'T159: demo mission gives no local XP, also across reset/cancel',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      final initialXp = container.read(userProgressProvider).currentXp;

      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .skipPreparingRoute();
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();

      final xpAfterFirst = container.read(userProgressProvider).currentXp;
      expect(xpAfterFirst, equals(initialXp));

      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .cancelMission();

      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .skipPreparingRoute();
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();

      final xpAfterRestart = container.read(userProgressProvider).currentXp;
      expect(xpAfterRestart, equals(initialXp));
    },
  );

  testWidgets(
    'T160: Completed mission sets isMissionCompleted true and displays green badge and repeat mission button',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);

      for (int i = 0; i < 5; i++) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .markCurrentWaypointVerified();
        if (i < 4) {
          container
              .read(explorationActiveMissionViewModelProvider.notifier)
              .advanceToNextWaypoint();
        }
      }
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .claimFinalMissionRewards();

      final state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.isMissionCompleted, isTrue);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationMissionBriefingView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ulangi Misi'), findsOneWidget);

      final controller = DraggableScrollableController();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ExplorationDetailSheet(
                destination: borobudur,
                isAtLocation: true,
                sheetController: controller,
                onClose: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Misi Tuntas'), findsWidgets);
      expect(find.textContaining('✓ Misi Tuntas'), findsNothing);
      expect(find.text('Ulangi Misi'), findsWidgets);
    },
  );

  test('T161: DB-ready serialization toJson and fromJson round-trip across domain models', () {
    const geo = ExplorationGeoPoint(latitude: -7.607874, longitude: 110.203751);
    final geoJson = geo.toJson();
    final geoParsed = ExplorationGeoPoint.fromJson(geoJson);
    expect(geoParsed.latitude, equals(geo.latitude));
    expect(geoParsed.longitude, equals(geo.longitude));

    final record = ExplorationCheckInRecord(
      id: 'chk-1',
      destinationId: 'dest-1',
      destinationName: 'Candi Borobudur',
      checkedInAt: DateTime.parse('2026-10-15T00:00:00Z'),
      xpEarned: 150,
      latitude: -7.607874,
      longitude: 110.203751,
    );
    final recordJson = record.toJson();
    final recordParsed = ExplorationCheckInRecord.fromJson(recordJson);
    expect(recordParsed.id, equals(record.id));
    expect(recordParsed.xpEarned, equals(record.xpEarned));

    final repo = const ExplorationRepositoryImpl();
    final dest = repo.getAllDestinations().first;
    final destJson = dest.toJson();
    final destParsed = ExplorationDestination.fromJson(destJson);
    expect(destParsed.id, equals(dest.id));
    expect(destParsed.name, equals(dest.name));

    final mission = dest.mission!;
    final missionJson = mission.toJson();
    final missionParsed = ExplorationMission.fromJson(missionJson);
    expect(missionParsed.id, equals(mission.id));
    expect(missionParsed.title, equals(mission.title));

    final waypoints = repo.getMissionWaypoints('m-borobudur');
    expect(waypoints.length, equals(5));

    final wp = waypoints.first;
    final wpJson = wp.toJson();
    final wpParsed = ExplorationWaypointTask.fromJson(wpJson);
    expect(wpParsed.id, equals(wp.id));
    expect(wpParsed.title, equals(wp.title));
    expect(wpParsed.missionId, equals('mgl-borobudur-challenge'));
  });

  testWidgets(
    'T162: 360x640 narrow mobile screen renders without RenderFlex overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .skipPreparingRoute();
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .arriveAtCurrentWaypoint();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pumpAndSettle();
      final err = tester.takeException();
      if (err is FlutterError) {
        fail(err.toStringDeep());
      }

      final wp = container
          .read(explorationActiveMissionViewModelProvider)
          .currentWaypoint;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationWaypointVerificationView(waypoint: wp),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (int i = 0; i < 5; i++) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .markCurrentWaypointVerified();
        if (i < 4) {
          container
              .read(explorationActiveMissionViewModelProvider.notifier)
              .advanceToNextWaypoint();
        }
      }

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMissionCompletedView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'T163: Bottom sheet Misi Berjalan dapat diciutkan/ditutup via gestur drag ke bawah atau tap peta, dan reopened via pil melayang',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(
            borobudur,
            playMode: ExplorationMissionPlayMode.challenge,
          );
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .skipPreparingRoute();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('active-mission-draggable-sheet')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('active-mission-drag-handle')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('collapse-mission-sheet-button')),
        findsNothing,
      );

      await tester.timedDrag(
        find.byKey(const ValueKey('active-mission-draggable-sheet')),
        const Offset(0, 450),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('active-mission-draggable-sheet')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('reopen-mission-sheet-pill')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Lihat Waypoint #1: Gerbang Utama'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('reopen-mission-sheet-pill')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('active-mission-draggable-sheet')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('reopen-mission-sheet-pill')),
        findsNothing,
      );

      await tester.tapAt(const Offset(50, 250));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('reopen-mission-sheet-pill')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T164: Kanvas peta Misi Berjalan menggunakan FlutterMap dengan tile layer dan 5 marker waypoint di koordinat Borobudur',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(
            borobudur,
            playMode: ExplorationMissionPlayMode.challenge,
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pumpAndSettle();

      final flutterMapFinder = find.byType(FlutterMap);
      expect(flutterMapFinder, findsOneWidget);

      for (int i = 1; i <= 5; i++) {
        expect(
          find.byKey(ValueKey('mission-schematic-waypoint-marker-$i')),
          findsOneWidget,
        );
      }

      final polylineFinder = find.byType(PolylineLayer);
      expect(polylineFinder, findsOneWidget);

      expect(
        find.byKey(const ValueKey('schematic-my-location-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('schematic-layers-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('active-mission-waypoint-list-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T165: Kapsul radius check-in 100 m dan kapsul jarak pada pin destinasi ter-anchor pixel-based dalam satu marker terpadu',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationNavigationView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('navigation-distance-pill')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('navigation-radius-capsule')),
        findsOneWidget,
      );
      expect(find.text('Radius check-in 100 m'), findsOneWidget);

      final distancePillCenter = tester.getCenter(
        find.byKey(const ValueKey('navigation-distance-pill')),
      );
      final radiusCapsuleCenter = tester.getCenter(
        find.byKey(const ValueKey('navigation-radius-capsule')),
      );

      expect(distancePillCenter.dx, equals(radiusCapsuleCenter.dx));
      expect(distancePillCenter.dy, greaterThan(radiusCapsuleCenter.dy));
    },
  );

  testWidgets(
    'T166: Transisi activeArrivedDestinationId saat tiba di destinasi lain mengatur HomeVariation.main dan menyembunyikan banner tiba Borobudur',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final viewModel = container.read(explorationViewModelProvider.notifier);
      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');

      viewModel.markArrivedAtDestination('candi-pawon');
      expect(
        container.read(explorationViewModelProvider).activeArrivedDestinationId,
        equals('candi-pawon'),
      );
      expect(
        container.read(homeViewModelProvider).variation,
        equals(HomeVariation.main),
      );

      viewModel.selectDestination(borobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsNothing);
      expect(find.text('Mulai Rute'), findsWidgets);
    },
  );
}
