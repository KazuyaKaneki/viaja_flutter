import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_waypoint_verification_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Worker 3 - Test 1: Tap Lihat di Profil mengklaim reward, mengubah navIndex ke 4, dan popUntil isFirst',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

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
            .skipPreparingRoute();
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
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  key: const ValueKey('open-completed-view'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ExplorationMissionCompletedView(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('open-completed-view')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('view-profile-button')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('view-profile-button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('view-profile-button')));
      await tester.pumpAndSettle();

      expect(
        container
            .read(explorationActiveMissionViewModelProvider)
            .isFinalRewardClaimed,
        isTrue,
      );
      expect(container.read(homeViewModelProvider).selectedNavIndex, equals(4));
      expect(find.byKey(const ValueKey('open-completed-view')), findsOneWidget);
    },
  );

  testWidgets(
    'Worker 3 - Test 2: Input manual kode plakat memunculkan dialog, memvalidasi input, dan memverifikasi waypoint',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      const borobudur = ExplorationDestination(
        id: 'srv-2',
        serverId: 2,
        name: 'Candi Borobudur',
        category: 'Wisata Budaya',
        latitude: -7.607874,
        longitude: 110.203751,
        rating: 0,
        reviewCount: 0,
        xpReward: 150,
        isOpen: true,
        openingHours: '07:00 - 17:00',
        ticketPrice: 'Gratis',
        address: 'Magelang, Jawa Tengah',
        description: '',
      );
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(borobudur);
      const waypoint = ExplorationWaypointTask(
        id: 'wp-1',
        number: 1,
        title: 'Gerbang Utama',
        subtitle: 'Gerbang Selatan',
        listDescription: 'Checkpoint awal misi',
        xpReward: 150,
        instructionTitle: 'Lurus menuju gerbang',
        instructionSubtitle: '35 m di depan',
        distanceText: '35 m',
        durationText: '±1 mnt',
        autoOpenHint: 'Pemindai QR terbuka otomatis saat kamu sampai di titik',
        nearDistanceMeters: 8,
        distanceMeters: 35,
        estimatedMinutes: 1,
        scanRadiusMeters: 10,
        verificationType: 'qr_or_photo',
        latitude: -7.607874,
        longitude: 110.205500,
        targetTitle: 'Plakat Selamat Datang No. 1',
        targetSubtitle: 'Cari plakat batu di sisi kiri gerbang',
        isLastWaypoint: false,
        aiAnalyzingText: 'Menganalisis plakat...',
        aiMatchedSubtitle: 'Plakat terverifikasi',
        verifiedLocationSubtitle: 'Gerbang Utama',
        isQrVerifiedBadge: true,
        nextPreviewText: 'Berikutnya: WP #2',
        nextDistanceDurationText: '150 m',
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ExplorationWaypointVerificationView(waypoint: waypoint),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('plaque-code-open-button')));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Masukkan Kode Plakat'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('plaque-code-input-field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('plaque-code-verify-button')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('plaque-code-verify-button')));
      await tester.pumpAndSettle();
      expect(find.text('Kode plakat tidak boleh kosong'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('plaque-code-input-field')),
        'ABC',
      );
      await tester.tap(find.byKey(const ValueKey('plaque-code-verify-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Format kode minimal 4 karakter'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('plaque-code-input-field')),
        'BORO-01',
      );
      await tester.tap(find.byKey(const ValueKey('plaque-code-verify-button')));
      await tester.pumpAndSettle();

      expect(
        container.read(explorationActiveMissionViewModelProvider).stage,
        equals(ExplorationActiveMissionStage.waypointVerified),
      );
    },
  );

  testWidgets(
    'Worker 3 - Test 3: Tombol Layers membuka modal sheet opsi tampilan peta dan tombol Menu Navigasi membuka modal sheet langkah belokan',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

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
        find.byKey(const ValueKey('navigation-layers-button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('navigation-layers-button')));
      await tester.pumpAndSettle();

      expect(find.text('Pilihan Tampilan Peta'), findsOneWidget);
      expect(find.text('Peta Standar'), findsOneWidget);
      expect(find.text('Rute Pejalan Kaki'), findsOneWidget);
      expect(find.text('Mode Kontras Tinggi'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('map-layer-Rute Pejalan Kaki')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pilihan Tampilan Peta'), findsNothing);

      expect(
        find.byKey(const ValueKey('navigation-menu-button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('navigation-menu-button')));
      await tester.pumpAndSettle();

      expect(find.text('Rincian Langkah Rute'), findsOneWidget);
      expect(find.text('Langkah Saat Ini'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('close-route-steps-sheet-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Rincian Langkah Rute'), findsNothing);
    },
  );
}
