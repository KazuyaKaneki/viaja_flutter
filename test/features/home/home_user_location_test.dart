import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/home/data/repositories/home_arrival_repository.dart';
import 'package:viaja_app/features/home/data/repositories/home_recommendation_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';

import '../../helpers/fake_location_service.dart';

// Near Lawang Sewu, Semarang.
const _semarang = LatLng(-6.9845, 110.4100);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('Coarse location', () {
    test('rounds to a ~550 m grid', () {
      final rounded = roundToCoarseGrid(const LatLng(-6.98449, 110.41249));
      expect(rounded.latitude, closeTo(-6.985, 1e-9));
      expect(rounded.longitude, closeTo(110.410, 1e-9));
    });
  });

  group('MockHomeArrivalRepository', () {
    const repository = MockHomeArrivalRepository();

    test('nearestTo picks the closest catalog destination', () {
      final arrival = repository.nearestTo(_semarang);
      expect(arrival.destinationId, DestinationCatalog.lawangSewuId);
      expect(arrival.isAtDestination, isFalse);
      expect(arrival.distanceLabel, endsWith('m'));
    });

    test('labels distance and travel time', () {
      expect(MockHomeArrivalRepository.formatDistance(350), '350 m');
      expect(MockHomeArrivalRepository.formatDistance(1234), '1,2 km');
      expect(MockHomeArrivalRepository.formatDistance(61000), '61,0 km');
      expect(
        MockHomeArrivalRepository.travelLabelFor(800),
        'Jalan kaki 10 mnt',
      );
      expect(
        MockHomeArrivalRepository.travelLabelFor(10000),
        'Berkendara 20 mnt',
      );
      expect(
        MockHomeArrivalRepository.travelLabelFor(45000),
        'Berkendara 1 jam 30 mnt',
      );
    });
  });

  group('Home follows the user position', () {
    test('"Terdekat darimu" updates when GPS moves', () async {
      final service = FakeLocationService();
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);

      final initial = container.read(homeArrivalViewModelProvider);
      expect(initial.destinationId, isNot(DestinationCatalog.lawangSewuId));
      await _settle();

      service.fixes.add(
        FakeLocationService.gpsFix(
          latitude: _semarang.latitude,
          longitude: _semarang.longitude,
        ),
      );
      await _settle();

      expect(
        container.read(homeArrivalViewModelProvider).destinationId,
        DestinationCatalog.lawangSewuId,
      );
    });

    test('an arrival is not replaced by position updates', () async {
      final service = FakeLocationService();
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);
      container
          .read(homeArrivalViewModelProvider.notifier)
          .arriveAt(DestinationCatalog.candiPawon);
      await _settle();

      service.fixes.add(
        FakeLocationService.gpsFix(
          latitude: _semarang.latitude,
          longitude: _semarang.longitude,
        ),
      );
      await _settle();

      final arrival = container.read(homeArrivalViewModelProvider);
      expect(arrival.isAtDestination, isTrue);
      expect(arrival.destinationId, DestinationCatalog.candiPawonId);
    });
  });

  group('Distances from the origin', () {
    test('SearchRepository measures from the given origin', () {
      final simulated = SearchRepository().findDestination(
        DestinationCatalog.lawangSewuId,
      )!;
      final fromSemarang = SearchRepository(origin: _semarang)
          .findDestination(DestinationCatalog.lawangSewuId)!;
      expect(simulated.distanceKm, greaterThan(50));
      expect(fromSemarang.distanceKm, lessThan(2));
    });

    test('HomeRecommendationRepository measures from the given origin', () {
      expect(
        const HomeRecommendationRepository().distanceKmOf(
          DestinationCatalog.lawangSewuId,
        ),
        greaterThan(50),
      );
      expect(
        const HomeRecommendationRepository(origin: _semarang)
            .distanceKmOf(DestinationCatalog.lawangSewuId),
        lessThan(2),
      );
    });
  });
}
