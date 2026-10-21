import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_main_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_discover_widgets.dart';

void main() {
  void useTallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pumpEntry(
    WidgetTester tester, {
    bool isFromHome = false,
  }) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: SearchEntryView(isFromHome: isFromHome)),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  group('SearchViewModel discover sections', () {
    test('trending ranks destinations by review volume and rating', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(searchViewModelProvider.notifier);

      final trending = viewModel.trendingDestinations;
      expect(trending, hasLength(3));
      expect(trending.first.id, DestinationCatalog.candiBorobudurId);
      expect(
        trending.first.trendingScore,
        greaterThanOrEqualTo(trending.last.trendingScore),
      );
      expect(viewModel.popularDestinations, hasLength(4));
    });

    test('discover category narrows trending and popular lists', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(searchViewModelProvider.notifier);

      viewModel.setDiscoverCategory('Bahari & Pantai');

      expect(
        viewModel.trendingDestinations.map((item) => item.id),
        [DestinationCatalog.pantaiPinkId],
      );
      expect(
        viewModel.popularDestinations
            .every((item) => item.adventureCategory == 'Bahari & Pantai'),
        isTrue,
      );

      viewModel.setDiscoverCategory(null);
      expect(viewModel.trendingDestinations, hasLength(3));
    });

    test('opening all destinations carries the discover category', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(searchViewModelProvider.notifier);

      viewModel.setQuery('Borobudur');
      viewModel.setDiscoverCategory('Wisata Budaya');
      viewModel.openAllDiscoverDestinations();

      final state = container.read(searchViewModelProvider);
      expect(state.category, 'Wisata Budaya');
      expect(state.query, isEmpty);
      expect(state.sort, DestinationSort.popular);
      expect(
        viewModel.filteredDestinations
            .every((item) => item.adventureCategory == 'Wisata Budaya'),
        isTrue,
      );
    });
  });

  group('SearchFilters distance', () {
    test('default filters do not limit distance', () {
      const filters = SearchFilters();
      expect(filters.maxDistanceKm, SearchFilters.distanceLimitMaxKm);
      expect(filters.hasDistanceLimit, isFalse);
      expect(filters.distanceLabel, 'Semua jarak');
      expect(
        const SearchFilters.figmaDefaults().hasDistanceLimit,
        isFalse,
      );
    });

    test('max distance covers the farthest destination', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final destinations = container.read(searchViewModelProvider).destinations;
      final farthest = destinations
          .map((item) => item.distanceKm)
          .reduce((a, b) => a > b ? a : b);
      expect(farthest, lessThan(SearchFilters.distanceLimitMaxKm));
    });

    test('applying default filters keeps far destinations', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(searchViewModelProvider.notifier);

      viewModel.resetFilterDraft();
      viewModel.applyFilterDraft();

      final ids = viewModel.filteredDestinations.map((item) => item.id);
      expect(ids, contains(DestinationCatalog.pantaiPinkId));
      expect(ids, contains(DestinationCatalog.kawahIjenId));
      expect(
        ids.length,
        container.read(searchViewModelProvider).destinations.length,
      );
    });

    test('a distance limit excludes destinations beyond it', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(searchViewModelProvider.notifier);

      viewModel.resetFilterDraft();
      viewModel.setFilterDistance(500);
      final draft = container.read(searchViewModelProvider).filterDraft!;
      expect(draft.distanceLabel, '≤ 500 km');
      viewModel.applyFilterDraft();

      final results = viewModel.filteredDestinations;
      expect(results.every((item) => item.distanceKm <= 500), isTrue);
      expect(
        results.map((item) => item.id),
        isNot(contains(DestinationCatalog.pantaiPinkId)),
      );
      expect(
        results.map((item) => item.id),
        contains(DestinationCatalog.kawahIjenId),
      );
    });
  });

  group('SearchEntryView', () {
    testWidgets('renders feeds-style sections', (tester) async {
      useTallSurface(tester);
      await pumpEntry(tester);

      expect(find.text('Pencarian Wisata'), findsOneWidget);
      expect(find.text('Pencarian Terakhir'), findsOneWidget);
      expect(find.text('Kategori'), findsOneWidget);
      expect(find.text('Sedang Tren'), findsOneWidget);
      expect(find.text('Destinasi Populer'), findsOneWidget);
      expect(find.byType(SearchHistoryTile), findsNWidgets(4));
      expect(find.byType(TrendingDestinationTile), findsNWidgets(3));
      expect(find.byType(PopularDestinationCard), findsNWidgets(4));
      expect(find.text('Riwayat Pencarian'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('removes one history item and clears all', (tester) async {
      useTallSurface(tester);
      final container = await pumpEntry(tester);

      expect(find.text('Kawah Ijen, Banyuwangi'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('search-history-remove-Kawah Ijen, Banyuwangi')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kawah Ijen, Banyuwangi'), findsNothing);
      expect(find.byType(SearchHistoryTile), findsNWidgets(3));
      expect(
        container.read(searchViewModelProvider).searchHistory,
        isNot(contains('Kawah Ijen, Banyuwangi')),
      );

      await tester.tap(find.text('Hapus Semua'));
      await tester.pumpAndSettle();

      expect(find.byType(SearchHistoryTile), findsNothing);
      expect(find.text('Hapus Semua'), findsNothing);
      expect(find.text('Belum ada riwayat pencarian.'), findsOneWidget);
    });

    testWidgets('category chip filters trending and popular lists',
        (tester) async {
      useTallSurface(tester);
      await pumpEntry(tester);

      expect(find.text('Candi Borobudur'), findsWidgets);

      await tester.tap(find.widgetWithText(SearchCategoryPill, 'Bahari & Pantai'));
      await tester.pumpAndSettle();

      expect(find.text('Candi Borobudur'), findsNothing);
      expect(find.text('Pantai Pink & Pulau Komodo'), findsNWidgets(2));
      expect(find.byType(TrendingDestinationTile), findsOneWidget);
      expect(find.byType(PopularDestinationCard), findsOneWidget);

      await tester.tap(find.widgetWithText(SearchCategoryPill, 'Semua'));
      await tester.pumpAndSettle();

      expect(find.byType(TrendingDestinationTile), findsNWidgets(3));
    });

    testWidgets('popular card opens destination detail', (tester) async {
      useTallSurface(tester);
      await pumpEntry(tester);

      final card = find.byType(PopularDestinationCard).first;
      await tester.ensureVisible(card);
      await tester.tap(find.descendant(
        of: card,
        matching: find.text('Jelajahi destinasi >'),
      ));
      await tester.pumpAndSettle();

      final detail = tester.widget<DestinationDetailView>(
        find.byType(DestinationDetailView),
      );
      expect(detail.destinationId, DestinationCatalog.candiBorobudurId);
    });

    testWidgets('trending tile opens destination detail', (tester) async {
      useTallSurface(tester);
      await pumpEntry(tester);

      await tester.tap(find.byType(TrendingDestinationTile).at(1));
      await tester.pumpAndSettle();

      final detail = tester.widget<DestinationDetailView>(
        find.byType(DestinationDetailView),
      );
      expect(detail.destinationId, DestinationCatalog.kawahIjenId);
    });

    testWidgets('Lihat Semua opens results with selected category',
        (tester) async {
      useTallSurface(tester);
      final container = await pumpEntry(tester, isFromHome: true);

      await tester.tap(find.widgetWithText(SearchCategoryPill, 'Wisata Budaya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat Semua'));
      await tester.pumpAndSettle();

      expect(find.byType(SearchMainView), findsOneWidget);
      expect(container.read(searchViewModelProvider).category, 'Wisata Budaya');
    });

    testWidgets('history tap submits search and opens results',
        (tester) async {
      useTallSurface(tester);
      final container = await pumpEntry(tester, isFromHome: true);

      await tester.tap(find.text('Pantai Pink, Komodo NTT'));
      await tester.pumpAndSettle();

      expect(find.byType(SearchMainView), findsOneWidget);
      final state = container.read(searchViewModelProvider);
      expect(state.query, 'Pantai Pink, Komodo NTT');
      expect(state.searchHistory.first, 'Pantai Pink, Komodo NTT');
    });

    testWidgets('renders on 360dp width without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpEntry(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
