import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';

const _userLat = -7.0527;
const _userLng = 110.4354;

const _lawangSewu = RemoteDestination(
  id: 25,
  slug: 'lawang-sewu',
  name: 'Lawang Sewu',
  categoryName: 'Sejarah & Benteng',
  city: 'Semarang',
  province: 'Jawa Tengah',
  latitude: -6.9840,
  longitude: 110.4109,
);

// Not in the local catalog and without city/province, like a destination a
// contributor just proposed.
const _newServerDestination = RemoteDestination(
  id: 31,
  name: '[QA] Taman Tembalang',
  categoryName: 'Desa Wisata Adat',
  address: 'Jl. Contoh, Tembalang',
  latitude: -7.0000,
  longitude: 110.4400,
);

List<String> _nearby(ExplorationRepositoryImpl repository) {
  return repository
      .queryDestinations(
        filters: const ExplorationFilters(),
        tab: ExplorationTab.nearest,
        sortBy: ExplorationSortBy.distance,
        userLatitude: _userLat,
        userLongitude: _userLng,
      )
      .map((d) => d.name)
      .toList();
}

void main() {
  tearDown(SampleData.reset);

  for (final sampleEnabled in [false, true]) {
    test(
      'a server destination without a catalog match is listed nearby '
      '(sample data ${sampleEnabled ? 'on' : 'off'})',
      () {
        SampleData.enabled = sampleEnabled;
        final overlay = DestinationOverlay.build(const [
          _lawangSewu,
          _newServerDestination,
        ]);

        final names = _nearby(ExplorationRepositoryImpl(overlay: overlay));

        expect(names, contains('[QA] Taman Tembalang'));
      },
    );
  }
}
