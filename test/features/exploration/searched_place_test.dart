import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_region_provider.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';

import '../../helpers/fake_location_service.dart';

class _FakeRepository extends DestinationRemoteRepository {
  final List<Map<String, dynamic>> raw;

  _FakeRepository(this.raw) : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<List<Map<String, dynamic>>> fetchAllRaw() async => raw;
}

Map<String, dynamic> _destination(
  int id,
  String name,
  double lat,
  double lng,
  String city,
) => {
  'id': id,
  'name': name,
  'latitude': lat,
  'longitude': lng,
  'city': city,
  'province': 'Jawa Tengah',
};

// The user is in Magelang with two destinations there; Taman Tembalang lies
// in Semarang, about 90 km away.
final _destinations = [
  _destination(1, 'Candi Borobudur', -7.6079, 110.2038, 'Magelang'),
  _destination(2, 'Candi Mendut', -7.6047, 110.2294, 'Magelang'),
  _destination(3, 'Taman Tembalang', -7.0560, 110.4400, 'Semarang'),
  _destination(4, 'Kampus Tembalang', -7.0500, 110.4430, 'Semarang'),
];

const _tembalang = GeoPlace(
  name: 'Tembalang',
  subtitle: 'Semarang, Jawa Tengah',
  latLng: LatLng(-7.0525, 110.4412),
);
const _jayapura = GeoPlace(name: 'Jayapura', latLng: LatLng(-2.53, 140.7));

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  SampleData.enabled = false;
  final container = ProviderContainer(
    overrides: [
      locationServiceProvider.overrideWithValue(
        FakeLocationService(
          current: FakeLocationService.gpsFix(
            latitude: -7.6079,
            longitude: 110.2038,
            accuracy: 5,
          ),
        ),
      ),
      destinationRemoteRepositoryProvider.overrideWithValue(
        _FakeRepository(_destinations),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(destinationDirectoryProvider.notifier).refresh();
  await container.read(userLocationProvider.notifier).refreshFix();
  container.read(explorationViewModelProvider);
  return container;
}

void main() {
  tearDown(SampleData.reset);

  test('a searched place becomes the active region and search center', () async {
    final container = await _container();

    container
        .read(explorationSearchedPlaceProvider.notifier)
        .select(_tembalang);

    expect(container.read(explorationSearchCenterProvider), _tembalang.latLng);
    final region = container.read(explorationSelectedRegionProvider);
    expect(region.shortName, 'Tembalang');
    expect(region.name, 'Tembalang, Semarang, Jawa Tengah');
    expect(container.read(isExplorationRegionCoveredProvider), isTrue);
  });

  test('lists the destinations around the place, measured from it', () async {
    final container = await _container();

    container
        .read(explorationSearchedPlaceProvider.notifier)
        .select(_tembalang);
    final destinations = container
        .read(explorationViewModelProvider)
        .destinations;

    expect(destinations.map((d) => d.name), [
      'Kampus Tembalang',
      'Taman Tembalang',
    ]);
    expect(destinations.first.distanceMeters, lessThan(1000));
    expect(
      destinations.first.distanceMeters,
      lessThan(destinations.last.distanceMeters!),
    );
  });

  test('a place with no destination within 50 km is not covered', () async {
    final container = await _container();

    container
        .read(explorationSearchedPlaceProvider.notifier)
        .select(_jayapura);

    expect(container.read(isExplorationRegionCoveredProvider), isFalse);
    expect(container.read(explorationViewModelProvider).destinations, isEmpty);
  });

  test('clearing the place or picking a region returns to the region', () async {
    final container = await _container();
    final place = container.read(explorationSearchedPlaceProvider.notifier);

    place.select(_tembalang);
    place.clear();
    expect(container.read(explorationSelectedRegionProvider).id, 'magelang');

    place.select(_tembalang);
    container
        .read(explorationPickedRegionProvider.notifier)
        .selectById('semarang');
    expect(container.read(explorationSearchedPlaceProvider), isNull);
    expect(container.read(explorationSelectedRegionProvider).id, 'semarang');
  });
}
