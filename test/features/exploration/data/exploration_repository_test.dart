import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/repositories/exploration_repository.dart';

void main() {
  group('ExplorationRepository Tests', () {
    late ExplorationRepository repository;

    setUp(() {
      repository = const ExplorationRepositoryImpl();
    });

    test(
        'T09: ExplorationRepository returns exactly 8 destinations in Magelang all within 10km',
        () {
      final destinations = repository.getAllDestinations();

      expect(destinations.length, equals(8));
      for (final d in destinations) {
        final km = (d.distanceMeters ?? 0.0) / 1000.0;
        expect(km, lessThanOrEqualTo(10.0));
      }
    });

    test(
        'T10: ExplorationRepository sort nearest ranks Borobudur first (350 m) and Pawon second (1,6 km)',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );

      expect(results.length, equals(8));
      expect(results[0].id, equals('candi-borobudur'));
      expect(results[1].id, equals('candi-pawon'));
    });

    test(
        'T11: ExplorationRepository sort nearest ranks all 8 destinations in strict physical distance order',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );

      expect(results[0].id, equals('candi-borobudur'));
      expect(results[1].id, equals('candi-pawon'));
      expect(results[2].id, equals('svargabumi-borobudur'));
      expect(results[3].id, equals('bukit-dagi'));
      expect(results[4].id, equals('desa-wisata-candirejo'));
      expect(results[5].id, equals('candi-mendut'));
      expect(results[6].id, equals('punthuk-setumbu'));
      expect(results[7].id, equals('bukit-rhema'));

      for (var i = 0; i < results.length - 1; i++) {
        expect(results[i].distanceMeters!,
            lessThanOrEqualTo(results[i + 1].distanceMeters!));
      }
    });

    test(
        'T12: ExplorationRepository sort popular ranks Borobudur #1, Setumbu #2, Pawon #3 according to Figma',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(),
        tab: ExplorationTab.popular,
        sortBy: ExplorationSortBy.distance,
      );

      expect(results[0].id, equals('candi-borobudur'));
      expect(results[0].trendingRank, equals(1));

      expect(results[1].id, equals('punthuk-setumbu'));
      expect(results[1].trendingRank, equals(2));

      expect(results[2].id, equals('candi-pawon'));
      expect(results[2].trendingRank, equals(3));
    });

    test(
        'T13: ExplorationRepository sort by rating ranks highest rated destinations first',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.rating,
      );

      expect(results[0].id, equals('candi-borobudur'));
      expect(results[0].rating, equals(4.9));
      expect(results[1].id, equals('punthuk-setumbu'));
      expect(results[1].rating, equals(4.8));

      for (var i = 0; i < results.length - 1; i++) {
        expect(results[i].rating, greaterThanOrEqualTo(results[i + 1].rating));
      }
    });

    test(
        'T14: ExplorationRepository sort by XP ranks highest XP reward first',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.xp,
      );

      expect(results[0].xpReward, equals(350));
      for (var i = 0; i < results.length - 1; i++) {
        expect(results[i].xpReward,
            greaterThanOrEqualTo(results[i + 1].xpReward));
      }
    });

    test(
        'T15: ExplorationRepository category filter Wisata Budaya returns 5 cultural destinations',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(
          selectedCategories: {ExplorationCategory.wisataBudaya},
        ),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );

      expect(results.length, equals(5));
      for (final d in results) {
        expect(d.category, equals(ExplorationCategory.wisataBudaya));
      }
    });

    test(
        'T16: ExplorationRepository category filter Gunung & Alam returns 3 nature destinations',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(
          selectedCategories: {ExplorationCategory.gunungAlam},
        ),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );

      expect(results.length, equals(3));
      for (final d in results) {
        expect(d.category, equals(ExplorationCategory.gunungAlam));
      }
    });

    test(
        'T17: ExplorationRepository category filter Kuliner and Bahari returns empty list for G3b demo',
        () {
      final kulinerResults = repository.queryDestinations(
        filters: const ExplorationFilters(
          selectedCategories: {ExplorationCategory.kuliner},
        ),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );
      expect(kulinerResults, isEmpty);

      final bahariResults = repository.queryDestinations(
        filters: const ExplorationFilters(
          selectedCategories: {ExplorationCategory.bahari},
        ),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );
      expect(bahariResults, isEmpty);
    });

    test(
        'T18: ExplorationRepository radius filter 2km returns only Borobudur and Pawon',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(maxRadiusKm: 2.0),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );

      expect(results.length, equals(2));
      expect(results.map((d) => d.id).toList(),
          containsAll(['candi-borobudur', 'candi-pawon']));
    });

    test(
        'T19: ExplorationRepository radius filter 1km returns only Borobudur',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(maxRadiusKm: 1.0),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
      );

      expect(results.length, equals(1));
      expect(results.first.id, equals('candi-borobudur'));
    });

    test(
        'T20: ExplorationRepository opening status respects injected Clock at 10:00 (Borobudur open, Svargabumi closed)',
        () {
      final destinations = repository.getAllDestinations(
        currentTime: DateTime(2026, 10, 13, 10, 0),
      );

      final borobudur =
          destinations.firstWhere((d) => d.id == 'candi-borobudur');
      expect(borobudur.isOpen, isTrue);

      final svargabumi =
          destinations.firstWhere((d) => d.id == 'svargabumi-borobudur');
      expect(svargabumi.isOpen, isFalse);
    });

    test(
        'T21: ExplorationRepository opening status respects injected Clock at 21:00 as closed',
        () {
      final destinations = repository.getAllDestinations(
        currentTime: DateTime(2026, 10, 13, 21, 0),
      );

      for (final d in destinations) {
        expect(d.isOpen, isFalse);
      }
    });

    test(
        'T22: ExplorationRepository text search query filters by destination name case-insensitively',
        () {
      final results = repository.queryDestinations(
        filters: const ExplorationFilters(),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
        query: 'BOROBUDUR',
      );

      expect(results.length, equals(2));
      expect(results.map((d) => d.id).toList(),
          containsAll(['candi-borobudur', 'svargabumi-borobudur']));
    });
  });
}
