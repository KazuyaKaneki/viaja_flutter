import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';

abstract class HomeArrivalRepository {
  HomeArrival getCurrentArrival();

  HomeArrival arrivalAt(CatalogDestination destination);
}

class MockHomeArrivalRepository implements HomeArrivalRepository {
  const MockHomeArrivalRepository();

  @override
  HomeArrival getCurrentArrival() {
    const destination = DestinationCatalog.lawangSewu;
    return HomeArrival(
      destinationId: destination.id,
      destinationName: destination.name,
      photoAsset: destination.imagePath,
      xpReward: scanQrXpReward,
      isAtDestination: false,
    );
  }

  @override
  HomeArrival arrivalAt(CatalogDestination destination) {
    return HomeArrival(
      destinationId: destination.id,
      destinationName: destination.name,
      photoAsset: destination.imagePath,
      xpReward: scanQrXpReward,
      openUntilLabel: 'Buka sampai ${destination.openingHours.split('–').last}',
    );
  }
}

final homeArrivalRepositoryProvider = Provider<HomeArrivalRepository>((ref) {
  return const MockHomeArrivalRepository();
});
