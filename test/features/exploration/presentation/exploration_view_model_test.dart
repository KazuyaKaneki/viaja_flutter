import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_clock_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

void main() {
  group('ExplorationViewModel & Providers Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          currentTimeProvider.overrideWithValue(
            () => DateTime(2026, 10, 13, 10, 0),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('T23: ExplorationFavoritesNotifier toggles destination favorite and persists in memory', () {
      final notifier = container.read(explorationFavoritesProvider.notifier);
      expect(container.read(explorationFavoritesProvider), isEmpty);

      notifier.toggle('candi-borobudur');
      expect(
        container.read(explorationFavoritesProvider),
        contains('candi-borobudur'),
      );

      notifier.toggle('candi-pawon');
      expect(container.read(explorationFavoritesProvider).length, equals(2));

      notifier.toggle('candi-borobudur');
      expect(
        container.read(explorationFavoritesProvider),
        isNot(contains('candi-borobudur')),
      );
      expect(
        container.read(explorationFavoritesProvider),
        contains('candi-pawon'),
      );

      notifier.clear();
      expect(container.read(explorationFavoritesProvider), isEmpty);
    });

    test('T24: ExplorationViewModel initial state has 8 destinations, no active filter, and map view mode', () {
      final state = container.read(explorationViewModelProvider);

      expect(state.destinations.length, equals(8));
      expect(state.selectedDestination, isNull);
      expect(state.tab, equals(ExplorationTab.nearest));
      expect(state.sortBy, equals(ExplorationSortBy.distance));
      expect(state.viewMode, equals(ExplorationViewMode.map));
      expect(state.activeFilterCount, equals(0));
      expect(state.hasActiveFilters, isFalse);
      expect(state.canExpandRadius, isTrue);
      expect(state.isGpsEnabled, isTrue);
      expect(state.isCompactSheetOpen, isFalse);
    });

    test('T25: ExplorationViewModel selectDestination sets selected destination and opens compact preview state', () {
      final vm = container.read(explorationViewModelProvider.notifier);
      final dest = container
          .read(explorationViewModelProvider)
          .destinations
          .first;

      vm.selectDestination(dest);
      final state = container.read(explorationViewModelProvider);

      expect(state.selectedDestination, equals(dest));
      expect(state.isCompactSheetOpen, isTrue);
    });

    test(
      'T26: ExplorationViewModel clearSelectedDestination resets selection',
      () {
        final vm = container.read(explorationViewModelProvider.notifier);
        final dest = container
            .read(explorationViewModelProvider)
            .destinations
            .first;

        vm.selectDestination(dest);
        expect(
          container.read(explorationViewModelProvider).selectedDestination,
          isNotNull,
        );

        vm.clearSelectedDestination();
        final state = container.read(explorationViewModelProvider);
        expect(state.selectedDestination, isNull);
        expect(state.isCompactSheetOpen, isFalse);
      },
    );

    test(
      'T27: ExplorationViewModel setTab switches between nearest and popular',
      () {
        final vm = container.read(explorationViewModelProvider.notifier);

        vm.setTab(ExplorationTab.popular);
        var state = container.read(explorationViewModelProvider);
        expect(state.tab, equals(ExplorationTab.popular));
        expect(state.destinations.first.id, equals('candi-borobudur'));
        expect(state.destinations[1].id, equals('punthuk-setumbu'));
        expect(state.destinations[2].id, equals('candi-pawon'));

        vm.setTab(ExplorationTab.nearest);
        state = container.read(explorationViewModelProvider);
        expect(state.tab, equals(ExplorationTab.nearest));
        expect(state.destinations.first.id, equals('candi-borobudur'));
        expect(state.destinations[1].id, equals('candi-pawon'));
      },
    );

    test('T28: ExplorationViewModel setSortBy switches sorting between distance, rating, and XP', () {
      final vm = container.read(explorationViewModelProvider.notifier);

      vm.setSortBy(ExplorationSortBy.rating);
      var state = container.read(explorationViewModelProvider);
      expect(state.sortBy, equals(ExplorationSortBy.rating));
      expect(state.destinations.first.rating, equals(4.9));

      vm.setSortBy(ExplorationSortBy.xp);
      state = container.read(explorationViewModelProvider);
      expect(state.sortBy, equals(ExplorationSortBy.xp));
      expect(state.destinations.first.xpReward, equals(350));
    });

    test(
      'T29: ExplorationViewModel setViewMode switches between map and list',
      () {
        final vm = container.read(explorationViewModelProvider.notifier);

        vm.setViewMode(ExplorationViewMode.list);
        expect(
          container.read(explorationViewModelProvider).viewMode,
          equals(ExplorationViewMode.list),
        );

        vm.setViewMode(ExplorationViewMode.map);
        expect(
          container.read(explorationViewModelProvider).viewMode,
          equals(ExplorationViewMode.map),
        );
      },
    );

    test('T30: ExplorationViewModel sub-filter filters by favorite, visited, and hidden gems', () {
      final favNotifier = container.read(explorationFavoritesProvider.notifier);
      favNotifier.toggle('candi-borobudur');

      final vm = container.read(explorationViewModelProvider.notifier);

      vm.toggleSubFilter(ExplorationSubFilter.favorite);
      var state = container.read(explorationViewModelProvider);
      expect(state.destinations.length, equals(1));
      expect(state.destinations.first.id, equals('candi-borobudur'));

      vm.toggleSubFilter(ExplorationSubFilter.favorite);
      expect(
        container.read(explorationViewModelProvider).destinations.length,
        equals(8),
      );

      vm.toggleSubFilter(ExplorationSubFilter.hiddenGems);
      state = container.read(explorationViewModelProvider);
      expect(state.destinations.length, equals(2));
      for (final d in state.destinations) {
        expect(d.isHiddenGem, isTrue);
      }
    });

    test('T31: ExplorationViewModel resetFilters and expandRadius clamp to 20km and manage expand flag', () {
      final vm = container.read(explorationViewModelProvider.notifier);

      vm.applyFilters(
        const ExplorationFilters(
          selectedCategories: {ExplorationCategory.wisataBudaya},
          maxRadiusKm: 2.0,
        ),
      );
      var state = container.read(explorationViewModelProvider);
      expect(state.activeFilterCount, equals(2));
      expect(state.destinations.length, equals(2));
      expect(state.canExpandRadius, isTrue);

      vm.expandRadius();
      state = container.read(explorationViewModelProvider);
      expect(state.filters.maxRadiusKm, equals(20.0));
      expect(state.canExpandRadius, isFalse);
      expect(state.destinations.length, equals(5));

      vm.resetFilters();
      state = container.read(explorationViewModelProvider);
      expect(state.filters.maxRadiusKm, equals(10.0));
      expect(state.activeFilterCount, equals(0));
      expect(state.canExpandRadius, isTrue);
      expect(state.destinations.length, equals(8));
    });

    test('T32: ExplorationViewModel delegates GPS to homeViewModelProvider and tests isAtLocationProvider', () {
      final homeVm = container.read(homeViewModelProvider.notifier);
      final vm = container.read(explorationViewModelProvider.notifier);

      expect(container.read(explorationViewModelProvider).isGpsEnabled, isTrue);

      homeVm.setVariation(HomeVariation.missingPermission);
      expect(
        container.read(explorationViewModelProvider).isGpsEnabled,
        isFalse,
      );

      vm.enableGps();
      expect(container.read(homeViewModelProvider).isGpsEnabled, isTrue);
      expect(container.read(explorationViewModelProvider).isGpsEnabled, isTrue);

      expect(container.read(isAtLocationProvider), isFalse);

      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);
      expect(container.read(isAtLocationProvider), isTrue);

      container.read(homeArrivalViewModelProvider.notifier).leaveDestination();
      expect(container.read(isAtLocationProvider), isFalse);
    });

    test('T58: UI state remains intact after favoriting a destination in Popular tab (tab, sortBy, searchQuery, filters, subFilters, selectedDestination, viewMode)', () {
      final vm = container.read(explorationViewModelProvider.notifier);
      final favNotifier = container.read(explorationFavoritesProvider.notifier);

      vm.setTab(ExplorationTab.popular);
      vm.setSortBy(ExplorationSortBy.rating);
      vm.setSearchQuery('Candi');
      const customFilters = ExplorationFilters(
        selectedCategories: {ExplorationCategory.wisataBudaya},
        maxRadiusKm: 15.0,
        minRating: 4.5,
      );
      vm.applyFilters(customFilters);
      vm.toggleSubFilter(ExplorationSubFilter.visited);
      vm.setViewMode(ExplorationViewMode.list);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');
      vm.selectDestination(borobudur);

      favNotifier.toggle('candi-borobudur');

      final state = container.read(explorationViewModelProvider);
      expect(state.tab, equals(ExplorationTab.popular));
      expect(state.sortBy, equals(ExplorationSortBy.rating));
      expect(state.searchQuery, equals('Candi'));
      expect(state.filters, equals(customFilters));
      expect(state.subFilters, equals({ExplorationSubFilter.visited}));
      expect(state.selectedDestination?.id, equals('candi-borobudur'));
      expect(state.viewMode, equals(ExplorationViewMode.list));
    });

    test('T59: UI state remains intact after Home state changes (variation and XP) while isGpsEnabled tracks Home', () {
      final vm = container.read(explorationViewModelProvider.notifier);
      final homeVm = container.read(homeViewModelProvider.notifier);
      final userProgress = container.read(userProgressProvider.notifier);

      vm.setTab(ExplorationTab.popular);
      vm.setSortBy(ExplorationSortBy.xp);
      vm.setSearchQuery('Borobudur');
      const customFilters = ExplorationFilters(
        selectedCategories: {ExplorationCategory.wisataBudaya},
      );
      vm.applyFilters(customFilters);
      vm.toggleSubFilter(ExplorationSubFilter.visited);
      vm.setViewMode(ExplorationViewMode.list);

      final borobudur = container
          .read(explorationViewModelProvider)
          .destinations
          .firstWhere((d) => d.id == 'candi-borobudur');
      vm.selectDestination(borobudur);

      homeVm.setVariation(HomeVariation.missingPermission);
      var state = container.read(explorationViewModelProvider);
      expect(state.isGpsEnabled, isFalse);
      expect(state.tab, equals(ExplorationTab.popular));
      expect(state.sortBy, equals(ExplorationSortBy.xp));
      expect(state.searchQuery, equals('Borobudur'));
      expect(state.filters, equals(customFilters));
      expect(state.subFilters, equals({ExplorationSubFilter.visited}));
      expect(state.selectedDestination?.id, equals('candi-borobudur'));
      expect(state.viewMode, equals(ExplorationViewMode.list));

      homeVm.setVariation(HomeVariation.main);
      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiBorobudur);
      userProgress.addXp(500);
      state = container.read(explorationViewModelProvider);
      expect(state.isGpsEnabled, isTrue);
      expect(container.read(isAtLocationProvider), isTrue);
      expect(container.read(userProgressProvider).currentXp, equals(1700));
      expect(state.tab, equals(ExplorationTab.popular));
      expect(state.sortBy, equals(ExplorationSortBy.xp));
      expect(state.searchQuery, equals('Borobudur'));
      expect(state.filters, equals(customFilters));
      expect(state.subFilters, equals({ExplorationSubFilter.visited}));
      expect(state.selectedDestination?.id, equals('candi-borobudur'));
      expect(state.viewMode, equals(ExplorationViewMode.list));
    });

    test('T72: isDetailSheetOpenProvider derives from selectedDestination != null and walkingMinutes computes dynamically from distanceMeters', () {
      final vm = container.read(explorationViewModelProvider.notifier);
      final destinations = container
          .read(explorationViewModelProvider)
          .destinations;
      final borobudur = destinations.firstWhere(
        (d) => d.id == 'candi-borobudur',
      );
      final pawon = destinations.firstWhere((d) => d.id == 'candi-pawon');

      expect(borobudur.walkingMinutes, equals(5));
      expect(pawon.walkingMinutes, equals(20));
      expect(container.read(isDetailSheetOpenProvider), isFalse);

      vm.selectDestination(borobudur);
      expect(container.read(isDetailSheetOpenProvider), isTrue);

      vm.selectDestination(pawon);
      expect(container.read(isDetailSheetOpenProvider), isTrue);
      expect(
        container.read(explorationViewModelProvider).selectedDestination?.id,
        equals('candi-pawon'),
      );

      vm.clearSelectedDestination();
      expect(container.read(isDetailSheetOpenProvider), isFalse);
    });
  });
}
