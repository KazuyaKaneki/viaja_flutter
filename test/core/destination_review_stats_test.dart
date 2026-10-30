import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/home/data/repositories/home_recommendation_repository.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';

const _borobudur = DestinationCatalog.candiBorobudurId;

final _catalog = DestinationCatalog.byId(_borobudur)!;

DestinationOverlay _overlay({double? rating, int? count}) => DestinationOverlay(
  byCatalogId: {
    _borobudur: RemoteDestination(
      id: 5,
      name: 'Candi Borobudur',
      latitude: _catalog.latitude,
      longitude: _catalog.longitude,
      rating: rating,
      reviewCount: count,
    ),
  },
  extras: const [
    RemoteDestination(
      id: 40,
      name: 'Curug Server',
      latitude: -7.2,
      longitude: 110.1,
      rating: 4.5,
      reviewCount: 2,
    ),
  ],
);

void main() {
  test('server list rows carry the review rating and count', () {
    final remote = RemoteDestination.fromJson({
      'id': 5,
      'name': 'Candi Borobudur',
      'reviews_count': 3,
      'reviews_avg_rating': '4.3333',
    });
    expect(remote.reviewCount, 3);
    expect(remote.rating, closeTo(4.333, 0.001));

    final old = RemoteDestination.fromJson({'id': 5, 'name': 'Candi'});
    expect(old.hasReviewStats, isFalse);
  });

  test(
    'the overlay replaces catalog numbers only when the server sent them',
    () {
      final withStats = _overlay(rating: 4.2, count: 7).apply(_catalog);
      expect(withStats.rating, 4.2);
      expect(withStats.reviewCount, 7);

      final noReviews = _overlay(count: 0).apply(_catalog);
      expect(noReviews.rating, 0);
      expect(noReviews.reviewCount, 0);

      final oldServer = _overlay().apply(_catalog);
      expect(oldServer.rating, _catalog.rating);
      expect(oldServer.reviewCount, _catalog.reviewCount);
    },
  );

  test('Cari list cards use the server numbers', () {
    final repository = SearchRepository(
      overlay: _overlay(rating: 4.2, count: 7),
    );
    final destinations = repository.getDestinations();

    final borobudur = destinations.firstWhere((d) => d.id == _borobudur);
    expect(borobudur.rating, 4.2);
    expect(borobudur.reviewCount, 7);
    final serverOnly = destinations.firstWhere((d) => d.id == 'srv-40');
    expect(serverOnly.reviewCount, 2);
  });

  test('Eksplorasi list cards use the server numbers', () {
    final repository = ExplorationRepositoryImpl(
      overlay: _overlay(rating: 4.2, count: 7),
    );
    final destinations = repository.getAllDestinations();

    final borobudur = destinations.firstWhere((d) => d.id == _borobudur);
    expect(borobudur.rating, 4.2);
    expect(borobudur.reviewCount, 7);
    final serverOnly = destinations.firstWhere((d) => d.id == 'srv-40');
    expect(serverOnly.rating, 4.5);
    expect(serverOnly.reviewCount, 2);
  });

  test('Home recommendation cards use the server numbers', () {
    final repository = HomeRecommendationRepository(
      overlay: _overlay(rating: 4.2, count: 7),
    );
    final item = repository.withServerRating(
      HomeRecommendationRepository.itemFromCatalog(_catalog),
    );

    expect(item.rating, 4.2);
    expect(repository.reviewCountOf(_borobudur), 7);
  });
}
