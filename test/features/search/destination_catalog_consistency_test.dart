import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';

void main() {
  test('Search dan Eksplorasi menampilkan fakta Candi Borobudur yang sama', () {
    final search = SearchRepository().findDestination(
      DestinationCatalog.candiBorobudurId,
    );
    final exploration = const ExplorationRepositoryImpl().getDestinationById(
      DestinationCatalog.candiBorobudurId,
    );

    expect(search, isNotNull);
    expect(exploration, isNotNull);
    expect(search!.name, exploration!.name);
    expect(search.location, exploration.address);
    expect(search.rating, exploration.rating);
    expect(search.reviewCount, exploration.reviewCount);
    expect(search.xpReward, exploration.xpReward);
    expect(search.openingHours, exploration.openingHours);
    expect(search.ticketPrice, exploration.ticketPrice);
    expect(search.imagePath, exploration.assetPath);
    expect(search.missionTitle, exploration.mission!.title);
    expect(search.missionXp, exploration.mission!.xpReward);
    expect(search.missionWaypointCount, exploration.mission!.waypointCount);
    expect(
      search.distanceKm * 1000,
      closeTo(exploration.distanceMeters!, 0.001),
    );
  });

  test('Semua destinasi eksplorasi memiliki foto', () {
    final destinations = const ExplorationRepositoryImpl().getAllDestinations();
    for (final destination in destinations) {
      expect(destination.assetPath, isNotNull, reason: destination.id);
    }
  });

  test('Setiap rekomendasi Beranda dapat dibuka di detail pencarian', () {
    final repository = SearchRepository();
    final items = HomeRecommendationsWidget.catalogItems([
      ...DestinationCatalog.nearbyRecommendationIds,
      ...DestinationCatalog.nationalRecommendationIds,
    ]);
    for (final item in items) {
      final destination = repository.findDestination(item.id);
      expect(destination, isNotNull, reason: item.id);
      expect(destination!.name, item.title);
      expect(destination.rating, item.rating);
      expect(destination.xpReward, item.xpReward);
      expect(destination.imagePath, item.imagePath);
    }
  });
}
