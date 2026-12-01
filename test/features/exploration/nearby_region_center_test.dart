import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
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
  double lng, {
  String? city,
  String? province,
  String? address,
}) => {
  'id': id,
  'name': name,
  'latitude': lat,
  'longitude': lng,
  'city': city,
  'province': province,
  'address': address,
};

// The user stands at Polines. Two northern parks form the "Semarang"
// region, whose center lies north of the user. A destination proposed
// without a city sits 6.9 km south: its own region, with the center closer to
// the user than the Semarang one.
const _userLat = -7.0527;
const _userLng = 110.4354;

final _destinations = [
  _destination(
    25,
    'Taman Utara Satu',
    -6.9840,
    110.4109,
    city: 'Semarang',
    province: 'Jawa Tengah',
  ),
  _destination(
    26,
    'Taman Utara Dua',
    -6.9680,
    110.4280,
    city: 'Semarang',
    province: 'Jawa Tengah',
  ),
  _destination(
    31,
    'Taman Baru',
    -7.1150,
    110.4354,
    address: 'Jl. Contoh, Tembalang',
  ),
  _destination(
    32,
    'Taman Selatan Semarang',
    -7.1150,
    110.4354,
    city: 'Semarang',
    province: 'Jawa Tengah',
  ),
];

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  SampleData.enabled = false;
  final container = ProviderContainer(
    overrides: [
      locationServiceProvider.overrideWithValue(
        FakeLocationService(
          current: FakeLocationService.gpsFix(
            latitude: _userLat,
            longitude: _userLng,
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
  return container;
}

void main() {
  tearDown(SampleData.reset);

  test('a region next to the user is searched from the user, so a Semarang '
      'destination inside the 10 km radius is listed while unlocated ones require Semua Destinasi', () async {
    final container = await _container();
    container
        .read(explorationPickedRegionProvider.notifier)
        .selectById('semarang');
    container
        .read(explorationViewModelProvider.notifier)
        .applyFilters(const ExplorationFilters(maxRadiusKm: 10));

    expect(container.read(explorationSearchCenterProvider), isNull);
    final semarangNames = container
        .read(explorationViewModelProvider)
        .destinations
        .map((d) => d.name)
        .toList();

    expect(
      semarangNames,
      containsAll(['Taman Utara Satu', 'Taman Utara Dua', 'Taman Selatan Semarang']),
    );
    expect(semarangNames, isNot(contains('Taman Baru')));

    container
        .read(explorationPickedRegionProvider.notifier)
        .selectById(ExplorationRegions.allRegionId);
    final allNames = container
        .read(explorationViewModelProvider)
        .destinations
        .map((d) => d.name);
    expect(
      allNames,
      containsAll(['Taman Utara Satu', 'Taman Utara Dua', 'Taman Baru', 'Taman Selatan Semarang']),
    );
  });

  test('a region far from the user is still searched from its center', () async {
    SharedPreferences.setMockInitialValues({});
    SampleData.enabled = false;
    final container = ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(
          FakeLocationService(
            current: FakeLocationService.gpsFix(
              latitude: _userLat,
              longitude: _userLng,
              accuracy: 5,
            ),
          ),
        ),
        destinationRemoteRepositoryProvider.overrideWithValue(
          _FakeRepository([
            ..._destinations,
            _destination(
              3,
              'Candi Prambanan',
              -7.7520,
              110.4915,
              city: 'Sleman',
              province: 'DI Yogyakarta',
            ),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(destinationDirectoryProvider.notifier).refresh();
    await container.read(userLocationProvider.notifier).refreshFix();
    container.read(explorationPickedRegionProvider.notifier).selectById('sleman');

    final center = container.read(explorationSearchCenterProvider);

    expect(center, isNotNull);
    expect(center!.latitude, closeTo(-7.752, 0.001));
    final names = container
        .read(explorationViewModelProvider)
        .destinations
        .map((d) => d.name);
    expect(names, ['Candi Prambanan']);
  });
}
