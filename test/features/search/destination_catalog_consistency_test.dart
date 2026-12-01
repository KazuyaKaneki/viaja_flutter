import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';

void main() {
  final overlay = DestinationOverlay(
    byCatalogId: {
      DestinationCatalog.candiBorobudurId: const RemoteDestination(
        id: 5,
        name: 'Candi Borobudur',
        slug: 'candi-borobudur',
        categoryName: 'Wisata Budaya',
        city: 'Magelang',
        province: 'Jawa Tengah',
        address: 'Jl. Badrawati, Kw. Candi Borobudur',
        description: 'Destinasi dari data server.',
        latitude: -7.607874,
        longitude: 110.203751,
        xpReward: 250,
        info: DestinationInfo(
          schedule: const WeeklySchedule(
            days: {
              1: [TimeRange(390, 1020)],
              2: [TimeRange(390, 1020)],
              3: [TimeRange(390, 1020)],
              4: [TimeRange(390, 1020)],
              5: [TimeRange(390, 1020)],
              6: [TimeRange(390, 1020)],
              7: [TimeRange(390, 1020)],
            },
          ),
          prices: const [
            PriceItem(type: 'entry', label: 'Tiket masuk', amount: 50000),
          ],
          ticketPriceMin: 50000,
        ),
      ),
    },
  );

  SearchRepository serverSearchRepository() =>
      SearchRepository(overlay: overlay);

  test('Search dan Eksplorasi menampilkan fakta Candi Borobudur yang sama', () {
    final search = serverSearchRepository().findDestination(
      DestinationCatalog.candiBorobudurId,
    );
    final exploration = ExplorationRepositoryImpl(overlay: overlay)
        .getDestinationById(DestinationCatalog.candiBorobudurId);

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

  test('Rekomendasi hanya dapat dibuka jika berasal dari server', () {
    final repository = serverSearchRepository();
    final destination = repository.findDestination(
      DestinationCatalog.candiBorobudurId,
    );
    expect(destination, isNotNull);
    expect(destination!.name, 'Candi Borobudur');
    expect(destination.location, 'Magelang, Jawa Tengah');
    expect(repository.findDestination('lawang-sewu'), isNull);
  });
}
