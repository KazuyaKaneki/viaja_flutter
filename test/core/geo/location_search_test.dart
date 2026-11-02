import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/geo/geo_place.dart';
import 'package:viaja_app/core/geo/geo_search_history.dart';
import 'package:viaja_app/core/geo/geo_search_service.dart';
import 'package:viaja_app/core/geo/location_search_results.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/widgets/location_search_box.dart';

const _tembalang = GeoPlace(
  name: 'Tembalang',
  subtitle: 'Semarang, Jawa Tengah',
  latLng: LatLng(-7.0525, 110.4412),
  type: 'suburb',
);

final _field = find.byKey(const ValueKey('location-search-field'));

class _FakeGeoSearch extends GeoSearchService {
  final List<String> queries = [];
  final GeoSearchResult result;

  _FakeGeoSearch(this.result) : super(ApiClient(baseUrl: 'http://fake.local'));

  @override
  Future<GeoSearchResult> search(String query, {LatLng? near}) async {
    queries.add(query);
    return result;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _FakeGeoSearch service, {
  ValueChanged<GeoPlace>? onPlace,
  List<LocalSearchHit> Function(String)? local,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        geoSearchServiceProvider.overrideWithValue(service),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: LocationSearchBox(
            onPlaceSelected: onPlace ?? (_) {},
            localSearch: local,
          ),
        ),
      ),
    ),
  );
}

Future<void> _typeAndWait(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LocationSearchBox', () {
    testWidgets('waits 400 ms and needs 3 letters before asking the server', (
      tester,
    ) async {
      final service = _FakeGeoSearch(const GeoSearchResult([_tembalang]));
      await _pump(tester, service);

      await tester.enterText(_field, 'te');
      await tester.pump(const Duration(seconds: 1));
      expect(service.queries, isEmpty);
      expect(find.text('Ketik minimal 3 huruf'), findsOneWidget);

      await tester.enterText(_field, 'tem');
      await tester.pump(const Duration(milliseconds: 399));
      expect(service.queries, isEmpty);
      await tester.pump(const Duration(milliseconds: 2));
      expect(service.queries, ['tem']);
    });

    testWidgets('typing again restarts the wait, so one request is sent', (
      tester,
    ) async {
      final service = _FakeGeoSearch(const GeoSearchResult([_tembalang]));
      await _pump(tester, service);

      await tester.enterText(_field, 'tem');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(_field, 'temb');
      await tester.pump(const Duration(milliseconds: 300));
      expect(service.queries, isEmpty);
      await tester.pump(const Duration(milliseconds: 150));

      expect(service.queries, ['temb']);
    });

    testWidgets('lists registered destinations above places, with credit', (
      tester,
    ) async {
      final service = _FakeGeoSearch(const GeoSearchResult([_tembalang]));
      await _pump(
        tester,
        service,
        local: (_) => const [
          LocalSearchHit(
            id: 'd1',
            title: 'Taman Tembalang',
            subtitle: 'Semarang',
            latLng: LatLng(-7.05, 110.44),
          ),
        ],
      );

      await _typeAndWait(tester, 'tembalang');

      final local = tester.getTopLeft(
        find.byKey(const ValueKey('location-search-local-d1')),
      );
      final place = tester.getTopLeft(find.text('Tembalang').last);
      expect(local.dy, lessThan(place.dy));
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    });

    testWidgets('choosing a place reports it and saves it to the history', (
      tester,
    ) async {
      GeoPlace? chosen;
      final service = _FakeGeoSearch(const GeoSearchResult([_tembalang]));
      await _pump(tester, service, onPlace: (p) => chosen = p);

      await _typeAndWait(tester, 'tembalang');
      await tester.tap(find.text('Tembalang').last);
      await tester.pump();

      expect(chosen, _tembalang);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LocationSearchBox)),
      );
      expect(container.read(geoSearchHistoryProvider), [_tembalang]);
    });

    testWidgets('says so when the server could not search', (tester) async {
      final service = _FakeGeoSearch(const GeoSearchResult([], failed: true));
      await _pump(tester, service);

      await _typeAndWait(tester, 'tembalang');

      expect(
        find.byKey(const ValueKey('location-search-error')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('location-search-empty')), findsNothing);
    });

    testWidgets('no match shows the empty note', (tester) async {
      final service = _FakeGeoSearch(const GeoSearchResult([]));
      await _pump(tester, service);

      await _typeAndWait(tester, 'zzzzzz');

      expect(
        find.byKey(const ValueKey('location-search-empty')),
        findsOneWidget,
      );
    });
  });

  group('mergeLocationResults', () {
    test('puts destinations first and drops a place equal to one', () {
      const hit = LocalSearchHit(
        id: 'd1',
        title: 'Tembalang',
        latLng: LatLng(-7.0525, 110.4412),
      );
      const other = GeoPlace(
        name: 'Tembalang Utara',
        latLng: LatLng(-7.0, 110.4),
      );

      final merged = mergeLocationResults([hit], [_tembalang, other]);

      expect(merged.length, 2);
      expect(merged.first, isA<LocalDestinationEntry>());
      expect((merged.last as PlaceEntry).place, other);
    });
  });

  group('GeoSearchHistoryNotifier', () {
    test('keeps the 10 latest, newest first, without duplicates', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(geoSearchHistoryProvider.notifier);

      for (var i = 0; i < 12; i++) {
        await notifier.add(
          GeoPlace(name: 'Tempat $i', latLng: LatLng(-7.0 + i / 100, 110)),
        );
      }
      await notifier.add(
        const GeoPlace(name: 'Tempat 5', latLng: LatLng(-6.95, 110)),
      );

      final history = container.read(geoSearchHistoryProvider);
      expect(history.length, 10);
      expect(history.first.name, 'Tempat 5');
      expect(history.where((p) => p.name == 'Tempat 5').length, 1);
      expect(history.any((p) => p.name == 'Tempat 0'), isFalse);
    });

    test('is restored from the device and can be cleared', () async {
      final first = ProviderContainer();
      await first.read(geoSearchHistoryProvider.notifier).add(_tembalang);
      first.dispose();

      final second = ProviderContainer();
      addTearDown(second.dispose);
      second.read(geoSearchHistoryProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(second.read(geoSearchHistoryProvider), [_tembalang]);

      await second.read(geoSearchHistoryProvider.notifier).clear();
      expect(second.read(geoSearchHistoryProvider), isEmpty);
    });
  });
}
