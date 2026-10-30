import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_road_graph.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_check_in_success_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';

import 'exploration_test_harness.dart';

import 'package:viaja_app/features/exploration/presentation/providers/check_in_gateway.dart';

import '../../../helpers/fake_check_in_gateway.dart';

void main() {
  testWidgets(
    'T128: When isAtLocation && !isCheckedIn for Borobudur, compact sheet hides MISI TERSEDIA card and displays arrival check-in buttons',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);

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

      expect(find.text('MISI TERSEDIA'), findsNothing);
      expect(find.text('Kamu sudah tiba di Candi Borobudur'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('detail-sheet-checkin-now-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('detail-sheet-start-mission-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T129: Tapping Check-in Sekarang opens ExplorationCheckInSuccessSheet modal with all metrics and info',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          checkInGatewayProvider.overrideWithValue(FakeCheckInGateway()),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);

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

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-checkin-now-button')),
      );
      await tester.pumpAndSettle();

      final modalFinder = find.byKey(const ValueKey('checkin-success-sheet'));
      expect(modalFinder, findsOneWidget);
      expect(
        find.descendant(
          of: modalFinder,
          matching: find.text('Check-in Berhasil!'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: modalFinder, matching: find.text('+50 XP')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: modalFinder, matching: find.text('Stempel')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: modalFinder,
          matching: find.text('${borobudur.mission!.xpReward} XP'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: modalFinder,
          matching: find.text('Candi Borobudur · 09:12 WIB'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: modalFinder,
          matching: find.text('Misi tersedia: Tantangan Borobudur'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: modalFinder,
          matching: find.text('Tercatat di Riwayat Check-in'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T130: Tapping Nanti saja on check-in sheet closes modal and renders Check In Tercatat compact sheet',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          checkInGatewayProvider.overrideWithValue(FakeCheckInGateway()),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);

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

      await tester.tap(
        find.byKey(const ValueKey('detail-sheet-checkin-now-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('checkin-success-later-button')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('checkin-success-later-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('checkin-success-sheet')), findsNothing);
      expect(find.text('Check-in tercatat 09:12'), findsOneWidget);
      expect(find.text('+50 XP'), findsOneWidget);
      expect(
        find.text('5 waypoint · ±1j 20m · hingga +1.200 XP'),
        findsOneWidget,
      );
      expect(find.text('MISI TERSEDIA'), findsNothing);
    },
  );

  testWidgets(
    'T131: Tapping Mulai Misi opens ExplorationMissionBriefingView with all briefing elements',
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
            home: ExplorationMissionBriefingView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMissionBriefingView), findsOneWidget);
      expect(find.text('Briefing Misi'), findsOneWidget);
      expect(find.text('Tantangan Borobudur'), findsOneWidget);
      expect(find.text('Misi Waypoint'), findsOneWidget);
      expect(find.text('+1.200 XP'), findsOneWidget);
      expect(find.text('5 waypoint'), findsOneWidget);
      expect(find.text('±1j 20m'), findsOneWidget);
      expect(find.text('Sedang'), findsOneWidget);
      expect(find.text('Mode Bermain'), findsOneWidget);
      expect(find.text('Santai'), findsOneWidget);
      expect(find.text('Tantangan'), findsOneWidget);
      expect(find.text('Yang akan kamu lakukan'), findsOneWidget);
      expect(
        find.text('Datangi 5 titik waypoint di kompleks candi'),
        findsOneWidget,
      );
      expect(
        find.text('Scan QR atau ambil foto di tiap titik'),
        findsOneWidget,
      );
      expect(
        find.text('Selesaikan kuis sejarah di akhir misi'),
        findsOneWidget,
      );
      expect(find.text('Aturan & Keselamatan'), findsOneWidget);
      expect(find.text('✓ Check-in'), findsOneWidget);
      expect(find.text('✓ GPS siap'), findsOneWidget);
      expect(find.text('✓ Kamera siap'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('mission-briefing-start-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T132: Default playMode is Tantangan, and tapping Santai switches mode and dynamic subtext',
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
            home: ExplorationMissionBriefingView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Timer 02:00:00 dimulai saat kamu menekan tombol'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('mission-mode-relaxed')));
      await tester.pumpAndSettle();

      expect(
        find.text('Jelajahi dengan santai tanpa batas waktu'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T133: Tapping Mulai Misi in ExplorationMissionBriefingView calls ExplorationActiveMissionLauncher with selected mode',
    (WidgetTester tester) async {
      final activeLauncher = TestActiveMissionLauncher();
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
          explorationActiveMissionLauncherProvider.overrideWithValue(
            activeLauncher,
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
            home: ExplorationMissionBriefingView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('mission-mode-relaxed')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('mission-briefing-start-button')),
      );
      await tester.pumpAndSettle();

      expect(activeLauncher.called, isTrue);
      expect(activeLauncher.destination?.id, equals('candi-borobudur'));
      expect(
        activeLauncher.playMode,
        equals(ExplorationMissionPlayMode.relaxed),
      );
    },
  );

  testWidgets(
    'T134: ExplorationCheckInSuccessSheet, Check In Tercatat sheet, and ExplorationMissionBriefingView render on 360x640 screen without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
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

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ExplorationCheckInSuccessSheet(
                destination: borobudur,
                checkInTime: '09:12',
                onStartMission: () {},
                onLater: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationMissionBriefingView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'T135: Tapping distance pill on destination without mission triggers arrival sheet with Lanjut ke Check-in and Tetap di Rute',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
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

      final svargabumi = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'svargabumi-borobudur');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationNavigationView(destination: svargabumi),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('navigation-distance-pill')),
        findsOneWidget,
      );
      expect(find.text('Kamu sudah tiba!'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('navigation-distance-pill')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('navigation-arrived-pill')),
        findsOneWidget,
      );
      // Debug arrival puts the demo position on the destination itself.
      expect(find.text('0 m'), findsWidgets);
      expect(find.text('Kamu sudah tiba!'), findsOneWidget);
      // Every destination can be checked in, with or without a mission.
      expect(
        find.byKey(const ValueKey('navigation-continue-checkin-button')),
        findsOneWidget,
      );
      expect(find.text('Lanjut ke Check-in'), findsOneWidget);
      expect(find.text('Selesai Navigasi'), findsNothing);
      expect(find.text('Tetap di Rute'), findsOneWidget);

      await tester.tap(find.text('Tetap di Rute'));
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba!'), findsNothing);
      expect(find.text('Lanjut ke Check-in (0 m)'), findsOneWidget);

      await tester.tap(find.text('Lanjut ke Check-in (0 m)'));
      await tester.pumpAndSettle();

      expect(find.text('Kamu sudah tiba!'), findsOneWidget);
      expect(find.text('Lanjut ke Check-in'), findsOneWidget);
    },
  );

  testWidgets(
    'T136: Tapping Lanjut ke Check-in closes ExplorationNavigationView and returns to the detail sheet with check-in available',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          checkInGatewayProvider.overrideWithValue(FakeCheckInGateway()),
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final svargabumi = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'svargabumi-borobudur');

      container
          .read(explorationViewModelProvider.notifier)
          .selectDestination(svargabumi);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationMainView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('detail-sheet-route-button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('detail-sheet-route-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationNavigationView), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('navigation-distance-pill')));
      await tester.pumpAndSettle();

      expect(find.text('Lanjut ke Check-in'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('navigation-continue-checkin-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationNavigationView), findsNothing);
      expect(find.byType(ExplorationDetailSheet), findsOneWidget);
      // Debug arrival fakes the position at Svargabumi, and every destination
      // within its radius can be checked in (not only mission destinations).
      expect(find.text('Check-in Sekarang'), findsOneWidget);
      expect(
        find.text('Kamu sudah tiba di Svargabumi Borobudur'),
        findsOneWidget,
      );
      expect(find.text('Mulai Misi'), findsNothing);
      expect(
        find.byKey(const ValueKey('detail-sheet-checkin-now-button')),
        findsOneWidget,
      );
    },
  );

  test('T137: ExplorationRoadGraph findPathBfs and findPathDfs return valid paths for all 8 destinations with BFS hop count <= DFS hop count', () {
    const destinationIds = [
      'candi-borobudur',
      'candi-pawon',
      'svargabumi-borobudur',
      'bukit-dagi',
      'desa-wisata-candirejo',
      'candi-mendut',
      'punthuk-setumbu',
      'bukit-rhema',
    ];

    for (final id in destinationIds) {
      final bfs = ExplorationRoadGraph.instance.findPathBfs('user-start', id);
      final dfs = ExplorationRoadGraph.instance.findPathDfs('user-start', id);

      expect(bfs, isNotEmpty);
      expect(dfs, isNotEmpty);

      expect(bfs.first.id, equals('user-start'));
      expect(dfs.first.id, equals('user-start'));

      expect(bfs.first.latitude, equals(-7.609500));
      expect(bfs.first.longitude, equals(110.206500));
      expect(dfs.first.latitude, equals(-7.609500));
      expect(dfs.first.longitude, equals(110.206500));

      expect(bfs.last.id, equals(id));
      expect(dfs.last.id, equals(id));

      expect(bfs.length, lessThanOrEqualTo(dfs.length));
      expect(bfs.length, greaterThanOrEqualTo(4));
    }
  });

  testWidgets(
    'T138: ExplorationNavigationView renders multi-node PolylineLayer from BFS and dynamic route steps according to road names',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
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

      final pawon = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-pawon');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationNavigationView(destination: pawon),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final polylineFinder = find.byType(PolylineLayer);
      expect(polylineFinder, findsOneWidget);
      final polylineLayer = tester.widget<PolylineLayer>(polylineFinder);
      expect(
        polylineLayer.polylines.first.points.length,
        greaterThanOrEqualTo(4),
      );

      expect(find.text('Telusuri Jl. Balaputradewa'), findsOneWidget);
      expect(
        find.text('Belok menuju Jl. Brojonalan ke Candi Pawon'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T139: Pressing navigation-step-forward-button advances user marker node by node, reduces distance, and triggers arrival at last node',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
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

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: ExplorationNavigationView(destination: borobudur),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final forwardButton = find.byKey(
        const ValueKey('navigation-step-forward-button'),
      );
      expect(forwardButton, findsOneWidget);

      final initialPolylineLayer = tester.widget<PolylineLayer>(
        find.byType(PolylineLayer),
      );
      expect(initialPolylineLayer.polylines.length, equals(1));
      expect(
        initialPolylineLayer.polylines[0].color,
        equals(AppColors.brandBlue),
      );

      await tester.tap(forwardButton);
      await tester.pumpAndSettle();

      final steppedPolylineLayer = tester.widget<PolylineLayer>(
        find.byType(PolylineLayer),
      );
      expect(steppedPolylineLayer.polylines.length, equals(2));
      expect(
        steppedPolylineLayer.polylines[0].color,
        equals(AppColors.slateBorder),
      );
      expect(
        steppedPolylineLayer.polylines[1].color,
        equals(AppColors.brandBlue),
      );

      while (find.text('Kamu sudah tiba!').evaluate().isEmpty) {
        await tester.tap(forwardButton);
        await tester.pumpAndSettle();
      }

      expect(find.text('Kamu sudah tiba!'), findsOneWidget);
      expect(find.text('Lanjut ke Check-in'), findsOneWidget);
    },
  );

  test('T140: ExplorationRoadGraph fetchOsrmOrBfsPath returns valid road nodes with fallback to BFS in test environment', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final borobudur = container
        .read(explorationViewModelProvider)
        .destinations
        .firstWhere((d) => d.id == 'candi-borobudur');
    final path = await ExplorationRoadGraph.instance.fetchOsrmOrBfsPath(
      borobudur,
    );
    expect(path, isNotEmpty);
    expect(path.first.id, equals('user-start'));
    expect(path.last.id, equals('candi-borobudur'));
    expect(path.length, greaterThanOrEqualTo(4));
  });

  testWidgets(
    'T141: Inisialisasi misi Borobudur 5 waypoint, stage awal preparingRoute, skip menyiapkan rute menjadi navigating',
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
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Misi dimulai! Menyiapkan rute...'), findsOneWidget);
      expect(find.text('Menuju WP #1 · Gerbang Utama'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('skip-preparing-route-button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('skip-preparing-route-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lurus menuju gerbang'), findsOneWidget);
      expect(find.text('35 m di depan'), findsOneWidget);
      expect(find.text('35 m'), findsWidgets);
      expect(find.text('±1 mnt'), findsOneWidget);
    },
  );
}
