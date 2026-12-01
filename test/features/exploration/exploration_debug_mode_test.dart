import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/models/waypoint_photo_result.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_debug_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/waypoint_proximity_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_waypoint_verification_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_borobudur_schematic_map.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_debug_overlay.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';

class _ServerBackedTestMissionNotifier extends ExplorationActiveMissionViewModel {
  _ServerBackedTestMissionNotifier(this._initialState);

  final ExplorationActiveMissionState _initialState;

  @override
  ExplorationActiveMissionState build() => _initialState;
}

const ExplorationWaypointTask _debugPhotoWaypoint = ExplorationWaypointTask(
  id: 'srv-wp-photo-1',
  number: 1,
  title: 'Arca Penjaga',
  subtitle: 'Area Candi',
  listDescription: '',
  xpReward: 120,
  instructionTitle: '',
  instructionSubtitle: '',
  distanceText: '20 m',
  durationText: '1 mnt',
  autoOpenHint: '',
  nearDistanceMeters: 15,
  scanRadiusMeters: 25,
  verificationType: 'photo',
  latitude: -7.607874,
  longitude: 110.203751,
  targetTitle: 'Foto Arca Penjaga',
  targetSubtitle: 'Ambil foto langsung dari depan',
  aiAnalyzingText: '',
  aiMatchedSubtitle: '',
  verifiedLocationSubtitle: 'Candi',
  isQrVerifiedBadge: false,
  nextPreviewText: '',
  nextDistanceDurationText: '',
  photoSubject: 'Arca Penjaga Candi',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test(
    'ExplorationDebugNotifier teleports, moves by meters, resets GPS, and updates waypointProximityProvider',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      await container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);

      final activeWp = container
          .read(explorationActiveMissionViewModelProvider)
          .currentWaypoint;
      final debugNotifier = container.read(explorationDebugProvider.notifier);

      // Keep proximity alive across simulated moves.
      final sub = container.listen(waypointProximityProvider, (_, _) {});
      addTearDown(sub.close);

      // 1. Teleport just outside the waypoint scan radius (but within 1.5x radius).
      debugNotifier.teleportNear(
        activeWp.latitude,
        activeWp.longitude,
        offsetMeters: activeWp.scanRadiusMeters + 2.0,
      );
      var proximity = container.read(waypointProximityProvider);
      expect(proximity.inRange, isFalse);
      expect(proximity.hasWalkedAway, isFalse);

      // 2. Move north onto the waypoint -> inside scan radius.
      debugNotifier.moveByMeters(
        northMeters: activeWp.scanRadiusMeters + 2.0,
        eastMeters: 0,
      );
      proximity = container.read(waypointProximityProvider);
      expect(proximity.inRange, isTrue);
      expect(container.read(userLocationProvider).isDemo, isTrue);

      // 3. Move far east -> walked away past 1.5 * radius.
      debugNotifier.moveByMeters(
        northMeters: 0,
        eastMeters: (activeWp.scanRadiusMeters * 2.0) + 10.0,
      );
      proximity = container.read(waypointProximityProvider);
      expect(proximity.inRange, isFalse);
      expect(proximity.hasWalkedAway, isTrue);

      // 4. Reset to real GPS clears demoFix.
      debugNotifier.resetToRealGps();
      expect(container.read(userLocationProvider).isDemo, isFalse);
    },
  );

  test(
    'ExplorationActiveMissionViewModel debug skip helpers advance XP, bonus XP, and reset progress',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      final notifier = container.read(
        explorationActiveMissionViewModelProvider.notifier,
      );
      await notifier.startMission(borobudur);
      notifier.skipPreparingRoute();

      // Skip single waypoint.
      final firstWp = container
          .read(explorationActiveMissionViewModelProvider)
          .currentWaypoint;
      notifier.debugSkipCurrentWaypoint();
      var state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.completedWaypointIds, contains(firstWp.id));
      expect(state.earnedWaypointXp, firstWp.xpReward);
      expect(state.stage, ExplorationActiveMissionStage.waypointVerified);

      // Skip photo verification returns approved debug result.
      notifier.advanceToNextWaypoint();
      final photoResult = notifier.debugSkipCurrentPhotoWaypoint();
      expect(photoResult.status, WaypointPhotoStatus.approved);
      expect(photoResult.confidence, 1.0);

      // Complete all waypoints marks mission complete with full XP.
      notifier.debugCompleteAllWaypoints();
      state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.isMissionCompleted, isTrue);
      expect(state.completedCount, state.totalWaypoints);
      expect(state.earnedWaypointXp, state.totalPossibleXp);

      // Reset brings progress back to WP #1 navigating.
      notifier.debugResetMissionProgress();
      state = container.read(explorationActiveMissionViewModelProvider);
      expect(state.completedCount, 0);
      expect(state.currentWaypointIndex, 0);
      expect(state.earnedWaypointXp, 0);
      expect(state.isMissionCompleted, isFalse);
      expect(state.stage, ExplorationActiveMissionStage.navigating);

      // Server-backed mission receives debug completion bonus XP too.
      final serverContainer = ProviderContainer(
        overrides: [
          explorationActiveMissionViewModelProvider.overrideWith(
            () => _ServerBackedTestMissionNotifier(
              ExplorationActiveMissionState(
                destination: borobudur,
                waypoints: const [_debugPhotoWaypoint],
                serverMissionId: 99,
                missionTitle: 'Misi Server Uji',
                stage: ExplorationActiveMissionStage.navigating,
              ),
            ),
          ),
        ],
      );
      addTearDown(serverContainer.dispose);
      serverContainer
          .read(explorationActiveMissionViewModelProvider.notifier)
          .debugCompleteAllWaypoints();
      final serverState = serverContainer.read(
        explorationActiveMissionViewModelProvider,
      );
      expect(serverState.isMissionCompleted, isTrue);
      expect(serverState.earnedWaypointXp, _debugPhotoWaypoint.xpReward);
      expect(
        serverState.awardedCompletionBonusXp,
        ExplorationActiveMissionState.demoCompletionBonusXp,
      );
    },
  );

  testWidgets(
    'ExplorationWaypointVerificationView hides debug skip when disabled and approves photo when debug enabled',
    (WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      await container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ExplorationWaypointVerificationView(
              waypoint: _debugPhotoWaypoint,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Hidden while debug mode is off.
      expect(
        find.byKey(const ValueKey('debug-skip-photo-button')),
        findsNothing,
      );

      // Turn debug mode on -> button appears and tapping approves without AI photo upload.
      container.read(explorationDebugProvider.notifier).setEnabled(true);
      await tester.pumpAndSettle();

      final skipBtn = find.byKey(const ValueKey('debug-skip-photo-button'));
      expect(skipBtn, findsOneWidget);
      await tester.ensureVisible(skipBtn);
      await tester.tap(skipBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('photo-result-approved')),
        findsOneWidget,
      );
      expect(find.text('Foto Cocok!'), findsOneWidget);
    },
  );

  testWidgets(
    'ExplorationActiveMissionView debug overlay teleports to WP, skips WP, and opens achievement screen',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      await container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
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

      // Open debug panel.
      await tester.tap(find.byKey(const ValueKey('exploration-debug-toggle-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('exploration-debug-panel')),
        findsOneWidget,
      );

      // Teleport onto WP #1 -> stage transitions to nearWaypoint automatically.
      final teleportBtn = find.byKey(const ValueKey('debug-teleport-active-wp'));
      await tester.ensureVisible(teleportBtn);
      await tester.tap(teleportBtn);
      await tester.pumpAndSettle();
      expect(
        container.read(explorationActiveMissionViewModelProvider).stage,
        ExplorationActiveMissionStage.nearWaypoint,
      );

      // Skip WP #1 -> stage transitions to waypointVerified.
      final skipWpBtn = find.byKey(const ValueKey('debug-skip-waypoint-button'));
      await tester.ensureVisible(skipWpBtn);
      await tester.tap(skipWpBtn);
      await tester.pumpAndSettle();
      expect(
        container.read(explorationActiveMissionViewModelProvider).stage,
        ExplorationActiveMissionStage.waypointVerified,
      );

      // Complete all -> navigates to ExplorationMissionCompletedView (XP + badge achievement).
      final completeBtn = find.byKey(
        const ValueKey('debug-complete-mission-button'),
      );
      await tester.ensureVisible(completeBtn);
      await tester.tap(completeBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMissionCompletedView), findsOneWidget);
      expect(find.text('Total XP Diperoleh'), findsOneWidget);
      expect(find.text('Lencana'), findsOneWidget);
    },
  );

  test(
    'ExplorationDetailSheet.computeCompactSnap expands for at-location state and bottom safe inset',
    () {
      final base = ExplorationDetailSheet.computeCompactSnap(
        screenHeight: 844,
        hasMission: false,
      );
      final atSpot = ExplorationDetailSheet.computeCompactSnap(
        screenHeight: 844,
        hasMission: false,
        isAtLocation: true,
      );
      final withInset = ExplorationDetailSheet.computeCompactSnap(
        screenHeight: 844,
        hasMission: false,
        isAtLocation: true,
        bottomSafeInset: 34,
      );

      expect(atSpot, greaterThan(base));
      expect(withInset, greaterThan(atSpot));
      expect(
        withInset,
        lessThanOrEqualTo(ExplorationDetailSheet.maxCompactSnapRatio),
      );
    },
  );

  testWidgets(
    'Checked-in destination without mission fits cleanly above bottom inset, hides 0 waypoint button, and launches debug sandbox mission when debug enabled',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const destinationWithoutMission = ExplorationDestination(
        id: 'srv-31',
        serverId: 31,
        name: 'Titik Kumpul Bersama King Bahrul',
        category: ExplorationCategory.wisataBudaya,
        latitude: -7.0512,
        longitude: 110.4391,
        rating: 0,
        reviewCount: 0,
        xpReward: 150,
        isOpen: true,
        openingHours: 'Buka 24 jam',
        ticketPrice: 'Gratis',
        address: 'Waduk Undip',
        description: 'Titik kumpul mahasiswa.',
      );

      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(explorationDebugProvider.notifier)
          .teleportTo(
            destinationWithoutMission.latitude,
            destinationWithoutMission.longitude,
          );
      container
          .read(checkedInDestinationsProvider.notifier)
          .checkIn(destinationWithoutMission.id, time: '02:11');

      final sheetController = DraggableScrollableController();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(390, 844),
                padding: EdgeInsets.only(bottom: 34),
                viewPadding: EdgeInsets.only(bottom: 34),
              ),
              child: Scaffold(
                body: ExplorationDetailSheet(
                  destination: destinationWithoutMission,
                  isAtLocation: true,
                  sheetController: sheetController,
                  onClose: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // When debug is OFF: no fake '0 waypoint' Mulai Misi button, info banner visible,
      // and expand link stays above the 34dp bottom gesture inset.
      expect(
        find.byKey(const ValueKey('detail-sheet-start-mission-button')),
        findsNothing,
      );
      expect(find.textContaining('0 waypoint'), findsNothing);
      expect(
        find.byKey(const ValueKey('detail-sheet-no-mission-banner')),
        findsOneWidget,
      );
      final expandLink = find.byKey(const ValueKey('detail-sheet-expand-link'));
      expect(expandLink, findsOneWidget);
      expect(tester.getBottomRight(expandLink).dy, lessThanOrEqualTo(810.0));
      expect(
        find.byKey(const ValueKey('detail-sheet-debug-sandbox-mission-button')),
        findsNothing,
      );

      // When debug is ON: user can launch the 3-waypoint debug sandbox mission and finish it.
      container.read(explorationDebugProvider.notifier).setEnabled(true);
      await tester.pumpAndSettle();

      final debugMissionBtn = find.byKey(
        const ValueKey('detail-sheet-debug-sandbox-mission-button'),
      );
      expect(debugMissionBtn, findsOneWidget);
      await tester.ensureVisible(debugMissionBtn);
      await tester.tap(debugMissionBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationActiveMissionView), findsOneWidget);
      final activeState = container.read(
        explorationActiveMissionViewModelProvider,
      );
      expect(activeState.waypoints.length, 3);
      expect(activeState.waypoints[0].verificationType, 'gps');
      expect(activeState.waypoints[1].verificationType, 'photo');
      expect(activeState.waypoints[2].verificationType, 'code');

      final completeBtn = find.byKey(
        const ValueKey('debug-complete-mission-button'),
      );
      // Open debug panel inside ActiveMissionView and finish to achievement screen.
      await tester.tap(
        find.byKey(const ValueKey('exploration-debug-toggle-button')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(completeBtn);
      await tester.tap(completeBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMissionCompletedView), findsOneWidget);
      expect(find.text('Total XP Diperoleh'), findsOneWidget);
      expect(find.text('Lencana'), findsOneWidget);
    },
  );

  testWidgets(
    'Map zoom cap stays at 18.0 and TileLayer configures maxNativeZoom per style',
    (WidgetTester tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      late TileLayer standardLayer;
      late TileLayer satelliteLayer;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  final builder = ref.watch(tileLayerBuilderProvider);
                  final widget = builder(context);
                  if (ref.watch(explorationMapStyleProvider) ==
                      ExplorationMapStyle.satellite) {
                    satelliteLayer = widget as TileLayer;
                  } else {
                    standardLayer = widget as TileLayer;
                  }
                  return ExplorationBorobudurSchematicMap(
                    waypoints: const [_debugPhotoWaypoint],
                    currentWaypointIndex: 0,
                    completedWaypointIds: const <String>{},
                    onArriveWaypoint: () {},
                    onOpenWaypointList: () {},
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(standardLayer.maxZoom, 18);
      expect(standardLayer.maxNativeZoom, 18);

      container
          .read(explorationMapStyleProvider.notifier)
          .select(ExplorationMapStyle.satellite);
      await tester.pump();
      expect(satelliteLayer.maxZoom, 18);
      expect(satelliteLayer.maxNativeZoom, 17);

      final flutterMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(flutterMap.options.maxZoom, 18.0);
    },
  );

  testWidgets(
    'Active mission sheet uses a single open snap and nearWaypoint renders passport and GPS cards visible',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      final notifier = container.read(
        explorationActiveMissionViewModelProvider.notifier,
      );
      await notifier.startMission(borobudur);
      notifier.skipPreparingRoute();
      notifier.arriveAtCurrentWaypoint();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pumpAndSettle();

      final sheet = tester.widget<DraggableScrollableSheet>(
        find.byKey(const ValueKey('active-mission-draggable-sheet')),
      );
      expect(sheet.snapSizes, isNotNull);
      expect(sheet.snapSizes!.length, 3);
      expect(sheet.snapSizes![0], 0.0);
      expect(sheet.snapSizes![1], 0.16);
      expect(sheet.snapSizes![2], sheet.maxChildSize);
      expect(sheet.snapSizes, isNot(contains(0.50)));
      expect(sheet.snapSizes, isNot(contains(0.92)));

      expect(find.text('STEMPEL PASPOR'), findsOneWidget);
      expect(find.text('AKURASI GPS'), findsOneWidget);
    },
  );

  testWidgets(
    'Waypoint verified metrics cards have equal heights and matching icons',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      final notifier = container.read(
        explorationActiveMissionViewModelProvider.notifier,
      );
      await notifier.startMission(borobudur);
      notifier.skipPreparingRoute();
      notifier.arriveAtCurrentWaypoint();
      notifier.markCurrentWaypointVerified();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bolt_rounded), findsWidgets);
      expect(find.byIcon(Icons.flag_rounded), findsOneWidget);
      expect(find.byIcon(Icons.stars_rounded), findsOneWidget);

      final rewardCard = find.ancestor(
        of: find.text('Reward waypoint'),
        matching: find.byType(Container),
      );
      final countCard = find.ancestor(
        of: find.text('Waypoint'),
        matching: find.byType(Container),
      );
      final totalCard = find.ancestor(
        of: find.text('Total misi'),
        matching: find.byType(Container),
      );
      final h1 = tester.getSize(rewardCard.first).height;
      final h2 = tester.getSize(countCard.first).height;
      final h3 = tester.getSize(totalCard.first).height;
      expect(h1, h2);
      expect(h2, h3);
    },
  );

  testWidgets(
    'ExplorationMissionCompletedView shows MissionBadgeMedallion and places bottom actions inside scroll view',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      final notifier = container.read(
        explorationActiveMissionViewModelProvider.notifier,
      );
      await notifier.startMission(borobudur);
      notifier.debugCompleteAllWaypoints();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMissionCompletedView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MissionBadgeMedallion), findsOneWidget);
      final claimButton = find.byKey(
        const ValueKey('claim-mission-reward-button'),
      );
      expect(
        find.ancestor(
          of: claimButton,
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ExplorationDetailSheet compact banner shows full image with Share/Favorite/Rating/Category and sits above debug overlay',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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
          .read(explorationViewModelProvider.notifier)
          .selectDestination(borobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      final banner = find.byKey(const ValueKey('detail-sheet-compact-banner'));
      expect(banner, findsOneWidget);
      expect(tester.getSize(banner).height, greaterThanOrEqualTo(160));
      expect(
        find.byKey(const ValueKey('detail-sheet-share-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('detail-sheet-favorite-button')),
        findsOneWidget,
      );
      expect(find.text('Cagar Budaya'), findsOneWidget);
      expect(find.textContaining('★'), findsOneWidget);

      if (ExplorationDebugConfig.isAvailable) {
        final stack = tester.widget<Stack>(
          find.ancestor(
            of: find.byType(ExplorationDetailSheet),
            matching: find.byType(Stack),
          ).first,
        );
        final overlayIndex = stack.children.indexWhere(
          (child) =>
              child is Positioned && child.child is ExplorationDebugOverlay,
        );
        final detailIndex = stack.children.indexWhere(
          (child) => child is ExplorationDetailSheet,
        );
        expect(overlayIndex, greaterThanOrEqualTo(0));
        expect(detailIndex, greaterThan(overlayIndex));
      }
    },
  );
}
