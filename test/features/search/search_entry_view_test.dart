import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_filter_modal.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_list_view.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_discover_widgets.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void useTallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  ProviderContainer createContainer({bool withHistory = true}) {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(container.dispose);
    if (withHistory) {
      // History starts empty; record searches like a user would.
      final viewModel = container.read(searchViewModelProvider.notifier);
      for (final query in const [
        'Ranu Kumbolo & Semeru',
        'Pantai Pink, Komodo NTT',
        'Kawah Ijen, Banyuwangi',
        'Candi Borobudur, Magelang',
      ]) {
        viewModel.recordSearch(query);
      }
    }
    return container;
  }

  Future<ProviderContainer> pumpEntry(WidgetTester tester) async {
    final container = createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SearchEntryView()),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  group('SearchViewModel discover sections', () {
    test('a new user has no search history', () {
      final container = createContainer(withHistory: false);
      expect(container.read(searchViewModelProvider).searchHistory, isEmpty);
    });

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

    test('destinationsMatching splits terms and understands NTT', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(searchViewModelProvider.notifier);

      expect(
        viewModel
            .destinationsMatching('Pantai Pink, Komodo NTT')
            .map((d) => d.id),
        [DestinationCatalog.pantaiPinkId],
      );
      expect(viewModel.destinationsMatching('   '), isEmpty);
    });

    test('recordSearch moves a query to the top of history once', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewModel = container.read(searchViewModelProvider.notifier);

      viewModel.recordSearch('kawah ijen, banyuwangi');
      final history = container.read(searchViewModelProvider).searchHistory;
      expect(history.first, 'kawah ijen, banyuwangi');
      expect(
        history.where((item) => item.toLowerCase() == 'kawah ijen, banyuwangi'),
        hasLength(1),
      );
    });
  });

  group('Exploration query matching', () {
    test('matches every term against name, address and category', () {
      final container = createContainer();
      final viewModel = container.read(explorationViewModelProvider.notifier);

      viewModel.setSearchQuery('Candi Borobudur, Magelang');
      final ids = container
          .read(explorationViewModelProvider)
          .destinations
          .map((d) => d.id);
      expect(ids, [DestinationCatalog.candiBorobudurId]);

      viewModel.setSearchQuery('Pantai Pink');
      expect(
        container.read(explorationViewModelProvider).destinations,
        isEmpty,
      );
    });
  });

  group('SearchEntryView', () {
    testWidgets('renders history, trend and popular without Kategori', (
      tester,
    ) async {
      useTallSurface(tester);
      await pumpEntry(tester);

      expect(find.text('Pencarian Wisata'), findsOneWidget);
      expect(find.text('Pencarian Terakhir'), findsOneWidget);
      expect(find.text('Kategori'), findsNothing);
      expect(find.text('Sedang Tren'), findsOneWidget);
      expect(find.text('Destinasi Populer'), findsOneWidget);
      expect(find.byType(SearchHistoryTile), findsNWidgets(4));
      expect(find.byType(TrendingDestinationTile), findsNWidgets(3));
      expect(find.byType(PopularDestinationCard), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    });

    testWidgets('removes one history item and clears all', (tester) async {
      useTallSurface(tester);
      final container = await pumpEntry(tester);

      expect(find.text('Kawah Ijen, Banyuwangi'), findsOneWidget);
      await tester.tap(
        find.byKey(
          const ValueKey('search-history-remove-Kawah Ijen, Banyuwangi'),
        ),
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
      expect(find.text('Belum ada riwayat pencarian.'), findsOneWidget);
    });

    testWidgets('popular card opens destination detail', (tester) async {
      useTallSurface(tester);
      await pumpEntry(tester);

      final card = find.byType(PopularDestinationCard).first;
      await tester.ensureVisible(card);
      await tester.tap(
        find.descendant(of: card, matching: find.text('Jelajahi destinasi >')),
      );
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

    testWidgets('history tap sends the query to the exploration list', (
      tester,
    ) async {
      useTallSurface(tester);
      final container = await pumpEntry(tester);

      await tester.tap(find.text('Pantai Pink, Komodo NTT'));
      await tester.pumpAndSettle();

      final exploration = container.read(explorationViewModelProvider);
      expect(exploration.searchQuery, 'Pantai Pink, Komodo NTT');
      expect(exploration.viewMode, ExplorationViewMode.list);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
      expect(
        container.read(searchViewModelProvider).searchHistory.first,
        'Pantai Pink, Komodo NTT',
      );
    });

    testWidgets('Lihat Semua opens the popular exploration list', (
      tester,
    ) async {
      useTallSurface(tester);
      final container = await pumpEntry(tester);
      container
          .read(explorationViewModelProvider.notifier)
          .setSearchQuery('Candi');

      await tester.tap(find.text('Lihat Semua'));
      await tester.pumpAndSettle();

      final exploration = container.read(explorationViewModelProvider);
      expect(exploration.tab, ExplorationTab.popular);
      expect(exploration.searchQuery, isEmpty);
      expect(exploration.viewMode, ExplorationViewMode.list);
    });

    testWidgets('filter button uses the exploration filter', (tester) async {
      useTallSurface(tester);
      final container = await pumpEntry(tester);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationFilterModal), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('filter-modal-apply-button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationFilterModal), findsNothing);
      expect(
        container.read(explorationViewModelProvider).viewMode,
        ExplorationViewMode.list,
      );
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

  group('Unified search flow', () {
    Future<ProviderContainer> pumpApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = createContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: MainNavigationScaffold()),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('Home search lands on the exploration list with results', (
      tester,
    ) async {
      final container = await pumpApp(tester);

      await tester.tap(find.byType(AppSearchBar).first);
      await tester.pumpAndSettle();
      expect(find.byType(SearchEntryView), findsOneWidget);

      await tester.tap(find.text('Candi Borobudur, Magelang'));
      await tester.pumpAndSettle();

      expect(find.byType(SearchEntryView), findsNothing);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
      expect(find.byType(ExplorationListView), findsOneWidget);
      expect(find.text('Hasil "Candi Borobudur, Magelang"'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('exploration-header-search-clear')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('exploration-header-search-clear')),
      );
      await tester.pumpAndSettle();
      expect(container.read(explorationViewModelProvider).searchQuery, isEmpty);
      expect(find.text('Destinasi di sekitar'), findsOneWidget);
    });

    testWidgets('exploration search bar reuses the shared search screen', (
      tester,
    ) async {
      final container = await pumpApp(tester);
      container.read(homeViewModelProvider.notifier).setNavIndex(1);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('exploration-header-search')));
      await tester.pumpAndSettle();
      expect(find.byType(SearchEntryView), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Pantai Pink');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.byType(SearchEntryView), findsNothing);
      expect(
        find.byKey(const ValueKey('exploration-search-no-nearby')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(
          const ValueKey('other-region-${DestinationCatalog.pantaiPinkId}'),
        ),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ExplorationListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(
        find.byKey(
          const ValueKey('other-region-${DestinationCatalog.pantaiPinkId}'),
        ),
      );
      await tester.pumpAndSettle();
      final detail = tester.widget<DestinationDetailView>(
        find.byType(DestinationDetailView),
      );
      expect(detail.destinationId, DestinationCatalog.pantaiPinkId);
    });

    testWidgets('a search with GPS off still lists other regions', (
      tester,
    ) async {
      final container = await pumpApp(tester);
      container
          .read(homeViewModelProvider.notifier)
          .setVariation(HomeVariation.missingPermission);
      container.read(homeViewModelProvider.notifier).setNavIndex(1);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('exploration-header-search')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Pantai Pink');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(container.read(homeViewModelProvider).isGpsEnabled, isFalse);
      expect(find.text('Lokasi Dinonaktifkan'), findsNothing);
      expect(find.text('Hasil "Pantai Pink"'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('exploration-other-region-results')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey('other-region-${DestinationCatalog.pantaiPinkId}'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Home filter applies to the exploration list', (tester) async {
      final container = await pumpApp(tester);

      await tester.tap(find.byIcon(Icons.tune_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(ExplorationFilterModal), findsOneWidget);
      expect(find.byType(SearchEntryView), findsNothing);

      await tester.tap(find.byKey(const ValueKey('filter-modal-apply-button')));
      await tester.pumpAndSettle();

      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
      expect(find.byType(ExplorationListView), findsOneWidget);
    });
  });
}
