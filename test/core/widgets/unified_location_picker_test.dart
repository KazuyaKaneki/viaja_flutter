import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/geo_search_service.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/region_dropdown_selector.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';

class _FakeGeoSearchService extends GeoSearchService {
  final List<GeoPlace> results;
  final List<String> queries = [];

  _FakeGeoSearchService(this.results) : super(ApiClient());

  @override
  Future<GeoSearchResult> search(String query, {LatLng? near}) async {
    queries.add(query);
    return GeoSearchResult(results);
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'RegionDropdownSelector menggabungkan wilayah tersedia dan pencarian API lokasi dalam satu menu',
    (tester) async {
      const bandung = GeoPlace(
        name: 'Bandung',
        subtitle: 'Jawa Barat, Indonesia',
        latLng: LatLng(-6.9175, 107.6191),
      );
      final fakeGeo = _FakeGeoSearchService(const [bandung]);
      GeoPlace? pickedPlace;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            geoSearchServiceProvider.overrideWithValue(fakeGeo),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: RegionDropdownSelector(
                  triggerKey: const ValueKey('test-region-trigger'),
                  keyPrefix: 'test-region',
                  items: const [
                    RegionDropdownItem(
                      id: 'semarang',
                      name: 'Semarang, Jawa Tengah',
                      count: 5,
                    ),
                  ],
                  selectedId: 'semarang',
                  selectedLabel: 'Semarang, Jawa Tengah',
                  searchDebounce: Duration.zero,
                  onSelected: (_) {},
                  onPlaceSelected: (place) => pickedPlace = place,
                ),
              ),
            ),
          ),
        ),
      );

      // Buka satu menu gabungan.
      await tester.tap(find.byKey(const ValueKey('test-region-trigger')));
      await tester.pumpAndSettle();

      expect(find.text('WILAYAH TERSEDIA'), findsOneWidget);
      expect(find.text('Semarang, Jawa Tengah'), findsWidgets);

      // Ketik nama kota di luar daftar tetap.
      await tester.enterText(
        find.byKey(const ValueKey('test-region-search')),
        'Bandung',
      );
      await tester.pumpAndSettle();

      expect(fakeGeo.queries, contains('Bandung'));
      expect(find.text('TEMPAT LAINNYA'), findsOneWidget);
      expect(find.text('Jawa Barat, Indonesia'), findsOneWidget);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);

      await tester.tap(find.text('Jawa Barat, Indonesia'));
      await tester.pumpAndSettle();

      expect(pickedPlace, equals(bandung));
    },
  );

  testWidgets(
    'FeedCreatePostView location picker menggunakan API lokasi untuk memilih daerah mana saja',
    (tester) async {
      const ubud = GeoPlace(
        name: 'Ubud',
        subtitle: 'Gianyar, Bali',
        latLng: LatLng(-8.5069, 115.2625),
      );
      final fakeGeo = _FakeGeoSearchService(const [ubud]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            geoSearchServiceProvider.overrideWithValue(fakeGeo),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const FeedCreatePostView(
              initialLocation: 'Semarang, Jawa Tengah',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Buka modal pilih lokasi.
      final locFinder = find.text('Semarang, Jawa Tengah').first;
      await tester.ensureVisible(locFinder);
      await tester.tap(locFinder);
      await tester.pumpAndSettle();

      expect(find.text('Pilih Lokasi & Spot Petualangan'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('create-post-location-search')),
        'Ubud',
      );
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(fakeGeo.queries, contains('Ubud'));
      expect(find.text('HASIL PENCARIAN LOKASI'), findsOneWidget);
      expect(find.text('Gianyar, Bali'), findsOneWidget);

      await tester.tap(find.text('Gianyar, Bali'));
      await tester.pumpAndSettle();

      expect(find.text('Ubud, Gianyar, Bali'), findsOneWidget);
    },
  );
}
