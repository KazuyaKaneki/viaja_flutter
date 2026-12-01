import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/data/mappers/exploration_catalog_mapper.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission_play_mode.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_waypoint_verification_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_map.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_waypoint_list_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/waypoint_photo_picker_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_active_mission_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/waypoint_photo_result.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

void main() {
  testWidgets(
    'T142: Render header aktif (tombol pause, judul misi Borobudur, avatar), bar progres 5 segmen, pil live, timer, dan XP',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          tileLayerBuilderProvider.overrideWithValue(
            (context) => const SizedBox.shrink(),
          ),
          missionClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 23, 9),
          ),
        ],
      );
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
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

      expect(
        find.byKey(const ValueKey('active-mission-pause-button')),
        findsOneWidget,
      );
      expect(find.text('Misi Borobudur'), findsOneWidget);
      expect(find.text('Mode Tantangan'), findsOneWidget);
      expect(find.text('AP'), findsOneWidget);

      expect(find.text('● LIVE'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('active-mission-timer-trigger')),
        findsOneWidget,
      );
      expect(find.text('02:00:00'), findsOneWidget);
      expect(find.text('5 waypoint'), findsOneWidget);
      expect(find.text('0/5 Waypoint'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    },
  );

  testWidgets(
    'T143: Render canvas peta skematik Borobudur, marker 5 waypoint, label orientasi kardinal, kontrol peta, dan skala 50 m',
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

      expect(find.byType(ExplorationMissionMap), findsOneWidget);
      expect(find.text('WP #1'), findsOneWidget);
      expect(find.text('WP #2'), findsOneWidget);
      expect(find.text('WP #3'), findsOneWidget);
      expect(find.text('WP #4'), findsOneWidget);
      expect(find.text('WP #5'), findsOneWidget);

      expect(
        find.byKey(const ValueKey('active-mission-waypoint-list-button')),
        findsOneWidget,
      );
      expect(find.text('● GPS ±3 m'), findsOneWidget);
      expect(find.text('50 m'), findsOneWidget);
    },
  );

  testWidgets(
    'T144: Tap marker aktif atau kapsul jarak memicu geofence aktif (stage = nearWaypoint), render kartu target identifikasi dan stempel paspor',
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

      expect(
        find.byKey(const ValueKey('active-waypoint-distance-pill')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('active-waypoint-distance-pill')),
      );
      await tester.pumpAndSettle();

      expect(find.text('● 8 Meter'), findsOneWidget);
      expect(find.text('Dalam jangkauan scan (radius 10 m)'), findsOneWidget);
      expect(
        find.text('Pastikan plakat terbaca jelas di dalam bingkai.'),
        findsOneWidget,
      );
      expect(find.text('TARGET IDENTIFIKASI'), findsOneWidget);
      expect(find.text('Plakat Selamat Datang No. 1'), findsOneWidget);
      expect(
        find.text('Cari plakat batu di sisi kiri gerbang'),
        findsOneWidget,
      );
      expect(find.text('STEMPEL PASPOR'), findsOneWidget);
      expect(find.text('1/5 stempel'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('scan-qr-plakat-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T145: Tap tombol Scan QR Plakat menyelesaikan waypoint saat ini (misi demo tanpa XP lokal) dan memajukan navigasi ke WP #2',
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

      await tester.tap(
        find.byKey(const ValueKey('active-waypoint-distance-pill')),
      );
      await tester.pumpAndSettle();

      final prevXp = container.read(userProgressProvider).currentXp;
      await tester.tap(find.byKey(const ValueKey('scan-qr-plakat-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationWaypointVerificationView), findsOneWidget);
      await verifyWithPlaqueCode(tester);

      expect(find.byType(ExplorationWaypointVerificationView), findsNothing);
      expect(find.text('Waypoint #1 Terverifikasi!'), findsOneWidget);
      expect(container.read(userProgressProvider).currentXp, equals(prevXp));

      await tester.tap(find.byKey(const ValueKey('next-waypoint-button')));
      await tester.pumpAndSettle();

      expect(find.text('Belok kiri di Selasar Barat'), findsOneWidget);
      expect(find.text('150 m'), findsWidgets);
      expect(find.text('±2 mnt'), findsOneWidget);
    },
  );

  testWidgets(
    'T146: Tap tombol daftar waypoint membuka sheet ExplorationWaypointListSheet menampilkan ringkasan 5 waypoint dengan status selesai, aktif, terkunci',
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

      await tester.tap(
        find.byKey(const ValueKey('active-mission-waypoint-list-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Daftar Waypoint'), findsOneWidget);
      expect(find.text('5 Checkpoint Candi Borobudur'), findsOneWidget);
      expect(find.text('0 Selesai'), findsOneWidget);
      expect(find.text('1 Aktif'), findsOneWidget);
      expect(find.text('4 Terkunci'), findsOneWidget);

      expect(find.text('WP #1 · Gerbang Utama'), findsOneWidget);
      expect(find.text('WP #2 · Relief Barat'), findsOneWidget);
      expect(find.text('WP #3 · Relief Karmawibhangga'), findsOneWidget);
      expect(find.text('WP #4 · Stupa Utama'), findsOneWidget);
      expect(find.text('WP #5 · Taman Aksobya'), findsOneWidget);

      expect(
        find.byKey(const ValueKey('navigate-to-active-waypoint-button')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('navigate-to-active-waypoint-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationWaypointListSheet), findsNothing);
    },
  );

  testWidgets(
    'T147: Tap tombol jeda di header membuka dialog jeda misi (Jeda Misi?), serta tombol batalkan misi membuka dialog batal misi dengan peringatan reset progres',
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

      await tester.tap(
        find.byKey(const ValueKey('active-mission-pause-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jeda Misi?'), findsOneWidget);
      expect(
        find.text('Waktu dan progres waypoint kamu akan tersimpan sementara.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('resume-mission-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('save-exit-mission-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('cancel-mission-button')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('cancel-mission-button')));
      await tester.pumpAndSettle();

      expect(find.text('Batalkan Misi?'), findsOneWidget);
      expect(
        find.text(
          'Progres 0/5 waypoint akan direset. XP waypoint yang sudah kamu raih (0 XP) tetap aman.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Bonus penyelesaian dan Mode Tantangan tidak bisa didapat jika misi dibatalkan.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('confirm-cancel-mission-button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('back-to-mission-button')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('back-to-mission-button')));
      await tester.pumpAndSettle();

      expect(find.text('Batalkan Misi?'), findsNothing);
    },
  );

  testWidgets(
    'T148: Tap trigger waktu habis menampilkan dialog waktu habis (Waktu Habis) dengan opsi lanjutkan tanpa timer atau keluar misi',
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

      await tester.tap(
        find.byKey(const ValueKey('active-mission-timer-trigger')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Waktu Habis'), findsOneWidget);
      expect(
        find.text(
          'Waktu mode tantangan telah berakhir saat kamu berada di Waypoint #1.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Kamu masih bisa menyelesaikan waypoint tersisa dalam mode santai tanpa batas waktu.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('continue-without-timer-button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('exit-mission-button')), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('continue-without-timer-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Waktu Habis'), findsNothing);
      expect(
        find.byKey(const ValueKey('active-mission-timer-trigger')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'T149: Waypoint kode menampilkan verifikasi plakat tanpa hasil AI palsu',
    (WidgetTester tester) async {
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
        ProviderScope(
          child: MaterialApp(
            home: ExplorationWaypointVerificationView(waypoint: waypoint),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Verifikasi Waypoint'), findsOneWidget);
      expect(find.text('WP #1 · Gerbang Utama'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('plaque-code-open-button')),
        findsOneWidget,
      );
      expect(find.textContaining('Akurasi'), findsNothing);
      expect(find.textContaining('AI Vision'), findsNothing);
    },
  );

  testWidgets(
    'T150: Waypoint foto: ambil foto, kirim, dan baru lanjut setelah foto diterima',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          waypointPhotoPickerProvider.overrideWithValue(
            () async => PickedWaypointPhoto(
              bytes: Uint8List.fromList(_onePixelPng),
              fileName: 'gapura.png',
            ),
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
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const ExplorationWaypointVerificationView(
                              waypoint: _photoWaypoint,
                            ),
                      ),
                    ),
                    child: const Text('buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();

      expect(find.text('Verifikasi Foto'), findsOneWidget);
      expect(
        find.text('Gapura Basecamp Pendakian Gunung Andong'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('photo-privacy-note')), findsOneWidget);
      expect(find.byKey(const ValueKey('photo-send-button')), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey('photo-take-button')),
      );
      await tester.tap(find.byKey(const ValueKey('photo-take-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('photo-preview')), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('photo-send-button')),
      );
      await tester.tap(find.byKey(const ValueKey('photo-send-button')));
      await tester.pumpAndSettle();

      // The demo mission (no server) accepts the photo.
      expect(
        find.byKey(const ValueKey('photo-result-approved')),
        findsOneWidget,
      );
      expect(find.text('Foto Cocok!'), findsOneWidget);
      expect(
        container.read(explorationActiveMissionViewModelProvider).stage,
        ExplorationActiveMissionStage.waypointVerified,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('photo-continue-button')),
      );
      await tester.tap(find.byKey(const ValueKey('photo-continue-button')));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationWaypointVerificationView), findsNothing);
    },
  );

  testWidgets(
    'T151: Foto yang ditolak AI menampilkan alasan, sisa percobaan, dan kode plakat bila server mengizinkan',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          waypointPhotoPickerProvider.overrideWithValue(
            () async => PickedWaypointPhoto(
              bytes: Uint8List.fromList(_onePixelPng),
              fileName: 'salah.png',
            ),
          ),
          explorationActiveMissionViewModelProvider.overrideWith(
            _RejectingMissionViewModel.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ExplorationWaypointVerificationView(waypoint: _photoWaypoint),
          ),
        ),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('photo-take-button')),
      );
      await tester.tap(find.byKey(const ValueKey('photo-take-button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('photo-send-button')),
      );
      await tester.tap(find.byKey(const ValueKey('photo-send-button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('photo-result-rejected')),
        findsOneWidget,
      );
      expect(
        find.text('Gapura tidak terlihat, foto dari depan.'),
        findsOneWidget,
      );
      expect(find.text('Sisa percobaan jam ini: 2'), findsOneWidget);
      expect(find.byKey(const ValueKey('photo-retake-button')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('photo-code-fallback-button')),
        findsOneWidget,
      );
      expect(find.text('Foto Cocok!'), findsNothing);
    },
  );

  testWidgets(
    'T152: Verifikasi via tombol Lihat Hasil menambah XP waypoint, menampilkan sheet Waypoint Terverifikasi dengan 3 metriks dan kartu pratinjau langkah berikutnya',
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

      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .arriveAtCurrentWaypoint();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('scan-qr-plakat-button')));
      await tester.pumpAndSettle();

      await verifyWithPlaqueCode(tester);

      expect(find.text('Waypoint #1 Terverifikasi!'), findsOneWidget);
      expect(find.text('Kode terverifikasi'), findsOneWidget);
      expect(find.text('2,1k+'), findsNothing);
      expect(find.text('Gerbang Utama · Candi Borobudur'), findsOneWidget);
      expect(find.text('+150 XP'), findsWidgets);
      expect(find.text('1/5'), findsOneWidget);
      expect(find.text('150 XP'), findsWidgets);
      expect(find.text('Berikutnya: WP #2 Relief Barat'), findsOneWidget);
      expect(find.text('150 m · ±2 mnt'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('next-waypoint-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T153: Subtitle header aktif menjadi Jejak Nusantara Babak 02 saat waypointVerified, dan tap Lanjut ke Waypoint #2 memajukan ke navigating WP #2',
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

      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();
      await tester.pumpAndSettle();

      expect(find.text('Jejak Nusantara · Babak 02'), findsOneWidget);
      expect(find.text('Lanjut ke Waypoint #2 →'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('next-waypoint-button')));
      await tester.pumpAndSettle();

      expect(find.text('Mode Tantangan'), findsOneWidget);
      expect(find.text('Belok kiri di Selasar Barat'), findsOneWidget);
    },
  );

  testWidgets(
    'T154: Verifikasi WP #5 merender sheet selesai dengan label Total waypoint, kartu pratinjau piala emas, dan tombol Selesaikan Misi',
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

      for (int i = 0; i < 4; i++) {
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .markCurrentWaypointVerified();
        container
            .read(explorationActiveMissionViewModelProvider.notifier)
            .advanceToNextWaypoint();
      }

      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .markCurrentWaypointVerified();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ExplorationActiveMissionView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Waypoint #5 Terverifikasi!'), findsOneWidget);
      expect(find.text('Taman Aksobya · Candi Borobudur'), findsOneWidget);
      expect(find.text('Total waypoint'), findsOneWidget);
      expect(find.text('Semua waypoint selesai!'), findsOneWidget);
      expect(find.text('Selesaikan misi untuk klaim hadiah'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('finish-mission-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'T155: Layar ExplorationMissionCompletedView menampilkan medali emas, judul tuntas, rincian reward amber, lencana misi, dan statistik',
    (WidgetTester tester) async {
      // Started 09:00, last waypoint verified 09:19:30: 01:40:30 left.
      var now = DateTime(2026, 10, 23, 9);
      final container = ProviderContainer(
        overrides: [missionClockProvider.overrideWithValue(() => now)],
      );
      addTearDown(container.dispose);

      final borobudur = const ExplorationRepositoryImpl()
          .getAllDestinations()
          .first;
      container
          .read(explorationActiveMissionViewModelProvider.notifier)
          .startMission(
            borobudur,
            playMode: ExplorationMissionPlayMode.challenge,
          );
      now = DateTime(2026, 10, 23, 9, 19, 30);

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

      expect(find.text('Misi Selesai'), findsOneWidget);
      expect(find.text('Tantangan Borobudur Tuntas!'), findsOneWidget);
      expect(find.text('Misi Selesai · 5/5 Waypoint'), findsOneWidget);
      expect(find.text('+1.000 XP'), findsOneWidget);
      expect(find.text('5 Waypoint Terverifikasi'), findsOneWidget);
      expect(find.text('+800 XP'), findsOneWidget);
      expect(find.text('Bonus Penyelesaian'), findsOneWidget);
      expect(find.text('+200 XP'), findsWidgets);
      expect(find.text('Bonus Mode Tantangan'), findsNothing);
      expect(find.text('Lencana'), findsOneWidget);
      expect(find.text('Borobudur · 5/5'), findsOneWidget);
      // Same rarity as the Borobudur mission card.
      expect(find.text('Epic'), findsOneWidget);
      expect(find.text('Legendary'), findsNothing);
      expect(find.text('01:40:30'), findsOneWidget);
      expect(find.text('5/5'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('claim-mission-reward-button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('back-to-home-button')), findsOneWidget);
    },
  );

  testWidgets('the completed screen follows the finished mission', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        explorationRepositoryProvider.overrideWithValue(_IjenRepository()),
      ],
    );
    addTearDown(container.dispose);

    final ijen = container
        .read(explorationRepositoryProvider)
        .getAllDestinations()
        .firstWhere((d) => d.mission?.id == 'ijen-blue-fire');
    final notifier = container.read(
      explorationActiveMissionViewModelProvider.notifier,
    );
    notifier.startMission(ijen);
    final total = container
        .read(explorationActiveMissionViewModelProvider)
        .totalWaypoints;
    expect(total, 2);
    for (var i = 0; i < total; i++) {
      notifier.markCurrentWaypointVerified();
      if (i < total - 1) notifier.advanceToNextWaypoint();
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ExplorationMissionCompletedView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('${ijen.mission!.title} Tuntas!'), findsOneWidget);
    expect(find.textContaining('di kawasan ${ijen.name}.'), findsOneWidget);
    expect(find.text('Kawah Ijen · $total/$total'), findsOneWidget);
    expect(find.text('Epic'), findsOneWidget);
    expect(find.textContaining('Borobudur'), findsNothing);
  });

  test('a mission without its own waypoints neither shows nor starts', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final ijen = container
        .read(explorationRepositoryProvider)
        .getAllDestinations()
        .firstWhere((d) => d.mission?.id == 'ijen-blue-fire');

    expect(container.read(destinationMissionProvider(ijen)), isNull);
    container
        .read(explorationActiveMissionViewModelProvider.notifier)
        .startMission(ijen);
    expect(
      container.read(explorationActiveMissionViewModelProvider).destination,
      isNull,
    );
  });

  testWidgets(
    'B-024: denied camera permission shows explanation and Buka Pengaturan button',
    (WidgetTester tester) async {
      var openedSettings = false;
      final container = ProviderContainer(
        overrides: [
          waypointPhotoPickerProvider.overrideWithValue(
            () async => throw PlatformException(code: 'camera_access_denied'),
          ),
          waypointAppSettingsOpenerProvider.overrideWithValue(() async {
            openedSettings = true;
            return true;
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ExplorationWaypointVerificationView(waypoint: _photoWaypoint),
          ),
        ),
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('photo-take-button')),
      );
      await tester.tap(find.byKey(const ValueKey('photo-take-button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('camera-permission-error')),
        findsOneWidget,
      );
      expect(find.textContaining('Izin kamera ditolak'), findsOneWidget);
      final settingsBtn = find.byKey(
        const ValueKey('camera-open-settings-button'),
      );
      expect(settingsBtn, findsOneWidget);

      await tester.ensureVisible(settingsBtn);
      await tester.tap(settingsBtn);
      await tester.pumpAndSettle();

      expect(openedSettings, isTrue);
    },
  );
}

/// Ijen with two waypoints of its own, so the mission does not need the
/// server (the catalog alone has none).
class _IjenRepository extends ExplorationRepositoryImpl {
  _IjenRepository()
    : super(
        catalogExtras: [
          ExplorationCatalogMapper.fromCatalog(
            DestinationCatalog.kawahIjen,
            null,
          ),
        ],
      );

  static const _waypoints = [
    ExplorationWaypointTask(
      id: 'ijen-1',
      missionId: 'ijen-blue-fire',
      number: 1,
      title: 'Pos Paltuding',
      subtitle: 'Gerbang pendakian Kawah Ijen',
      listDescription: 'Titik awal pendakian',
      xpReward: 100,
      instructionTitle: 'Menuju Pos Paltuding',
      instructionSubtitle: 'Loket pendakian',
      distanceText: '0 m',
      durationText: '1 mnt',
      autoOpenHint: 'Pindai plakat di loket',
      nearDistanceMeters: 30,
      latitude: -8.0583,
      longitude: 114.2425,
      targetTitle: 'Plakat Paltuding',
      targetSubtitle: 'Di samping loket',
      aiAnalyzingText: 'Memeriksa plakat',
      aiMatchedSubtitle: 'Plakat terverifikasi',
      verifiedLocationSubtitle: 'Kawah Ijen',
      isQrVerifiedBadge: true,
      nextPreviewText: '',
      nextDistanceDurationText: '',
    ),
    ExplorationWaypointTask(
      id: 'ijen-2',
      missionId: 'ijen-blue-fire',
      number: 2,
      title: 'Bibir Kawah',
      subtitle: 'Titik pandang api biru',
      listDescription: 'Puncak jalur',
      xpReward: 150,
      instructionTitle: 'Menuju bibir kawah',
      instructionSubtitle: '3 km menanjak',
      distanceText: '3 km',
      durationText: '90 mnt',
      autoOpenHint: 'Pindai plakat di pagar pandang',
      nearDistanceMeters: 30,
      latitude: -8.0583,
      longitude: 114.2425,
      targetTitle: 'Plakat Bibir Kawah',
      targetSubtitle: 'Pagar titik pandang',
      aiAnalyzingText: 'Memeriksa plakat',
      aiMatchedSubtitle: 'Plakat terverifikasi',
      verifiedLocationSubtitle: 'Kawah Ijen',
      isQrVerifiedBadge: true,
      nextPreviewText: '',
      nextDistanceDurationText: '',
      isLastWaypoint: true,
    ),
  ];

  @override
  List<ExplorationWaypointTask> getMissionWaypoints(String missionId) {
    if (missionId == 'ijen-blue-fire') return _waypoints;
    return super.getMissionWaypoints(missionId);
  }
}

/// Opens the plaque code dialog of the verification screen and enters a
/// code; the demo mission accepts any code.
Future<void> verifyWithPlaqueCode(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('plaque-code-open-button')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('plaque-code-input-field')),
    'BORO-01',
  );
  await tester.tap(find.byKey(const ValueKey('plaque-code-verify-button')));
  await tester.pumpAndSettle();
}

const ExplorationWaypointTask _photoWaypoint = ExplorationWaypointTask(
  id: 'srv-wp-1',
  number: 1,
  title: 'Basecamp Sawit',
  subtitle: 'Basecamp',
  listDescription: '',
  xpReward: 75,
  instructionTitle: '',
  instructionSubtitle: '',
  distanceText: '',
  durationText: '',
  autoOpenHint: '',
  nearDistanceMeters: 50,
  verificationType: 'photo',
  targetTitle: '',
  targetSubtitle: '',
  aiAnalyzingText: '',
  aiMatchedSubtitle: '',
  verifiedLocationSubtitle: '',
  isQrVerifiedBadge: false,
  nextPreviewText: '',
  nextDistanceDurationText: '',
  photoSubject: 'Gapura Basecamp Pendakian Gunung Andong',
);

const List<int> _onePixelPng = [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, //
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0, //
  0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00, //
  0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];

class _RejectingMissionViewModel extends ExplorationActiveMissionViewModel {
  @override
  Future<WaypointPhotoResult> verifyCurrentWaypointPhoto({
    required List<int> photoBytes,
    required String fileName,
  }) async {
    return const WaypointPhotoResult(
      status: WaypointPhotoStatus.rejected,
      message: 'Gapura tidak terlihat, foto dari depan.',
      confidence: 0.3,
      attemptsLeft: 2,
      canUseCode: true,
    );
  }
}
