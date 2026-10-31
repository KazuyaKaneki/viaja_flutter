import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/geo_search_service.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_map_picker_page.dart';

const _tembalang = GeoPlace(
  name: 'Tembalang',
  subtitle: 'Semarang',
  latLng: LatLng(-7.0525, 110.4412),
);

class _FakeGeoSearch extends GeoSearchService {
  _FakeGeoSearch() : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<GeoSearchResult> search(String query, {LatLng? near}) async =>
      const GeoSearchResult([_tembalang]);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('searching a place moves the camera but does not pick a point', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          geoSearchServiceProvider.overrideWithValue(_FakeGeoSearch()),
          tileLayerBuilderProvider.overrideWithValue(
            (_) => const SizedBox.shrink(),
          ),
        ],
        child: const MaterialApp(
          home: ContributorMapPickerPage(
            title: 'Pilih titik',
            selected: null,
            startCenter: LatLng(-7.6079, 110.2038),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('location-search-field')),
      'tembalang',
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    await tester.tap(find.text('Tembalang').last);
    await tester.pumpAndSettle();

    final camera = MapCamera.of(tester.element(find.byType(MarkerLayer)));
    expect(camera.center.latitude, closeTo(-7.0525, 0.001));
    expect(camera.center.longitude, closeTo(110.4412, 0.001));
    expect(
      find.byKey(const ValueKey('contributor-map-picker-search-pin')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('contributor-map-picker-marker')),
      findsNothing,
    );
    final use = tester.widget<FilledButton>(
      find.byKey(const ValueKey('picker-use-point')),
    );
    expect(use.onPressed, isNull);
  });
}
