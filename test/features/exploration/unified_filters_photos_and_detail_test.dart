import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/destination_photo_assets.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/widgets/region_dropdown_item.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/home/data/repositories/quest_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_recommendation_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(SampleData.reset);

  group('Uniform region filters & Bebas default radius', () {
    test(
      'merges region typos, puts Semua first and Lainnya strictly last, and shows all pins under Semua Destinasi',
      () {
        final overlay = DestinationOverlay.build(const [
          RemoteDestination(
            id: 101,
            name: 'Lawang Sewu Server',
            slug: 'lawang-sewu-server',
            categoryName: 'Wisata Budaya',
            latitude: -6.984,
            longitude: 110.411,
            checkInRadiusMeters: 100,
            city: 'Semarang',
            province: 'Jawa Tengah',
            address: 'Semarang',
          ),
          RemoteDestination(
            id: 32,
            name: 'bahrul ngoding',
            slug: 'bahrul-ngoding',
            categoryName: 'Wisata Budaya',
            latitude: -7.052,
            longitude: 110.435,
            checkInRadiusMeters: 100,
            city: 'semarnag',
            province: 'jareng',
            address: 'Polines Tembalang',
          ),
          RemoteDestination(
            id: 901,
            name: 'Pulau Tanpa Kota',
            slug: 'pulau-tanpa-kota',
            categoryName: 'Bahari',
            latitude: -2.5,
            longitude: 118.0,
            checkInRadiusMeters: 100,
          ),
        ]);
        final repo = ExplorationRepositoryImpl(overlay: overlay);
        final container = ProviderContainer(
          overrides: [explorationRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        final options = container.read(explorationRegionOptionsProvider);
        expect(options.first.id, ExplorationRegions.allRegionId);
        expect(options.first.name, 'Semua Destinasi');
        expect(options.any((r) => r.id.contains('semarnag')), isFalse);
        expect(options.any((r) => r.id == 'semarang'), isTrue);
        expect(options.last.id, ExplorationRegions.otherRegionId);
        expect(options.last.name, 'Lainnya');
        expect(options.last.count, 1);

        // Selecting Semarang merges the typo destination into Semarang.
        container
            .read(explorationPickedRegionProvider.notifier)
            .selectById('semarang');
        final semarangDests = container
            .read(explorationViewModelProvider)
            .destinations;
        expect(semarangDests.any((d) => d.name == 'bahrul ngoding'), isTrue);
        expect(semarangDests.any((d) => d.name == 'Pulau Tanpa Kota'), isFalse);

        // Selecting Semua Destinasi shows every destination across all regions.
        container
            .read(explorationPickedRegionProvider.notifier)
            .selectById(ExplorationRegions.allRegionId);
        final allDests = container
            .read(explorationViewModelProvider)
            .destinations;
        expect(allDests.length, repo.getAllDestinations().length);
        expect(allDests.any((d) => d.name == 'Pulau Tanpa Kota'), isTrue);

        // Beranda uses the exact same region options with Semua Wilayah first & Lainnya last.
        final homeOptions = container.read(
          homeRecommendationRegionOptionsProvider(0),
        );
        expect(homeOptions.first.id, RegionDropdownItem.allId);
        expect(homeOptions.first.name, 'Semua Wilayah');
        expect(homeOptions.any((r) => r.id.contains('semarnag')), isFalse);
        expect(homeOptions.last.id, ExplorationRegions.otherRegionId);
      },
    );

    test(
      'Exploration defaults to Bebas (null) radius covering full selected region and supports finite toggle',
      () {
        final overlay = DestinationOverlay.build(const [
          RemoteDestination(
            id: 700,
            name: 'Bukit Selatan Magelang',
            slug: 'bukit-selatan-magelang',
            categoryName: 'Gunung & Alam',
            // ~18 km away from Borobudur, still inside Magelang
            latitude: -7.45,
            longitude: 110.21,
            checkInRadiusMeters: 100,
            city: 'Magelang',
            province: 'Jawa Tengah',
            address: 'Magelang Utara',
          ),
        ]);
        final repo = ExplorationRepositoryImpl(overlay: overlay);
        final container = ProviderContainer(
          overrides: [explorationRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        final initialState = container.read(explorationViewModelProvider);
        expect(initialState.filters.maxRadiusKm, isNull);
        expect(
          initialState.destinations.any(
            (d) => d.name == 'Bukit Selatan Magelang',
          ),
          isTrue,
        );

        final vm = container.read(explorationViewModelProvider.notifier);
        vm.applyFilters(const ExplorationFilters(maxRadiusKm: 5.0));
        expect(
          container
              .read(explorationViewModelProvider)
              .destinations
              .any((d) => d.name == 'Bukit Selatan Magelang'),
          isFalse,
        );

        vm.resetFilters();
        expect(
          container.read(explorationViewModelProvider).filters.maxRadiusKm,
          isNull,
        );
        expect(
          container
              .read(explorationViewModelProvider)
              .destinations
              .any((d) => d.name == 'Bukit Selatan Magelang'),
          isTrue,
        );
      },
    );

    test(
      'Hub Misi only lists regions with missions, puts Semua Wilayah first and Lainnya last',
      () {
        final quests = [
          const QuestItem(
            id: 'q1',
            title: 'Misi Semarang',
            subtitle: 'Lawang Sewu',
            xpReward: 150,
            currentProgress: 0,
            maxProgress: 2,
            isCompleted: false,
            durationMinutes: 20,
            waypointCount: 2,
            difficulty: MissionDifficulty.easy,
            regionId: 'semarang',
            regionName: 'Semarang, Jawa Tengah',
            city: 'Semarang',
            distanceKm: 1.0,
          ),
          const QuestItem(
            id: 'q2',
            title: 'Misi Terpencil',
            subtitle: 'Spot Tanpa Kota',
            xpReward: 200,
            currentProgress: 0,
            maxProgress: 2,
            isCompleted: false,
            durationMinutes: 25,
            waypointCount: 2,
            difficulty: MissionDifficulty.medium,
            regionId: ExplorationRegions.otherRegionId,
            regionName: 'Lainnya',
            city: 'Lainnya',
            distanceKm: 50.0,
          ),
        ];

        final regions = QuestRemoteRepository.regionsOf(quests);
        expect(regions.map((r) => r.id).toList(), [
          'semarang',
          ExplorationRegions.otherRegionId,
        ]);

        final state = HubMisiState(
          regions: regions,
          selectedRegion: regions.first,
          regionalQuests: quests,
          serverQuests: quests,
        );
        expect(state.regionOptions.first.id, RegionDropdownItem.allId);
        expect(state.regionOptions.first.name, 'Semua Wilayah');
        expect(state.regionOptions.last.id, ExplorationRegions.otherRegionId);
        expect(state.regionOptions.last.count, 1);
        expect(
          state.regionOptions.any((o) => o.id == 'manggarai-barat'),
          isFalse,
        );
      },
    );
  });

  group('Destination photo assets & fallback resolution', () {
    test(
      'every catalog and keyword destination photo file exists on disk and legacy mission paths fall back',
      () {
        for (final dest in DestinationCatalog.all) {
          final path = DestinationPhotoAssets.byCatalogId[dest.id];
          expect(path, isNotNull, reason: 'Missing photo mapping for ${dest.id}');
          expect(
            File(path!).existsSync(),
            isTrue,
            reason: 'Missing asset file on disk: $path',
          );
        }

        const expectedServerNames = [
          'Gunung Andong',
          'Candi Prambanan',
          'Gunung Rinjani',
          'Kepulauan Raja Ampat',
          'Taman Nasional Komodo',
          'Danau Toba',
          'Taman Nasional Bunaken',
          'Tana Toraja',
          'Kepulauan Wakatobi',
          'Kepulauan Derawan',
          'Pantai Tanjung Tinggi',
          'Dieng & Telaga Warna',
          'Nusa Penida',
        ];
        for (final name in expectedServerNames) {
          final resolved = DestinationPhotoAssets.resolveCover(
            remoteUrl: 'https://example.com/storage/missions/broken.jpg',
            name: name,
          );
          expect(
            resolved,
            startsWith('assets/images/destinations/'),
            reason: 'Failed fallback for $name',
          );
          expect(
            File(resolved).existsSync(),
            isTrue,
            reason: 'Missing disk asset for $name: $resolved',
          );
        }
      },
    );
  });

  group('Unified full-screen DestinationDetailView navigation', () {
    testWidgets(
      'List Mode Lihat Detail opens DestinationDetailView and shows Misi tidak tersedia when destination has no mission',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            tileLayerBuilderProvider.overrideWithValue(
              (context) => const SizedBox.shrink(),
            ),
          ],
        );
        addTearDown(container.dispose);

        container
            .read(explorationViewModelProvider.notifier)
            .setViewMode(ExplorationViewMode.list);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: ExplorationMainView()),
          ),
        );
        await tester.pumpAndSettle();

        final pawonDetailBtn = find.byKey(
          const ValueKey('list-card-detail-button-candi-pawon'),
        );
        await tester.scrollUntilVisible(
          pawonDetailBtn,
          200,
          scrollable: find
              .descendant(
                of: find.byType(ExplorationListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(pawonDetailBtn);
        await tester.pumpAndSettle();

        expect(find.byType(DestinationDetailView), findsOneWidget);
        expect(find.byType(ExplorationDetailSheet), findsNothing);
        expect(
          find.byKey(const ValueKey('destination-detail-no-mission-card')),
          findsOneWidget,
        );
        expect(find.text('Misi tidak tersedia'), findsOneWidget);
      },
    );

    testWidgets(
      'Map compact sheet Lihat detail selengkapnya opens full-screen DestinationDetailView with active mission card',
      (tester) async {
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
          find.byKey(const ValueKey('detail-sheet-expand-link')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DestinationDetailView), findsOneWidget);
        expect(find.text('MISI WAYPOINT AKTIF'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('destination-detail-no-mission-card')),
          findsNothing,
        );
      },
    );
  });
}
