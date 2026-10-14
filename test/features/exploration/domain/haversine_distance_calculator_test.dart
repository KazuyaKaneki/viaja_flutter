import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';

void main() {
  group('HaversineDistanceCalculator Tests', () {
    const userLat = -7.609500;
    const userLon = 110.206500;

    test(
        'T06: HaversineDistanceCalculator calculates distances within ±0.01 km for all 8 destinations',
        () {
      final borobudurKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.607874,
        110.203751,
      );
      expect((borobudurKm - 0.353).abs(), lessThan(0.01));

      final pawonKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.603400,
        110.219600,
      );
      expect((pawonKm - 1.595).abs(), lessThan(0.01));

      final svargabumiKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.591000,
        110.202500,
      );
      expect((svargabumiKm - 2.104).abs(), lessThan(0.01));

      final dagiKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.588000,
        110.199800,
      );
      expect((dagiKm - 2.502).abs(), lessThan(0.01));

      final candirejoKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.618000,
        110.233300,
      );
      expect((candirejoKm - 3.101).abs(), lessThan(0.01));

      final mendutKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.604500,
        110.237800,
      );
      expect((mendutKm - 3.494).abs(), lessThan(0.01));

      final setumbuKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.606200,
        110.172200,
      );
      expect((setumbuKm - 3.798).abs(), lessThan(0.01));

      final rhemaKm = HaversineDistanceCalculator.calculateDistanceKm(
        userLat,
        userLon,
        -7.606000,
        110.165800,
      );
      expect((rhemaKm - 4.503).abs(), lessThan(0.01));
    });

    test(
        'T07: HaversineDistanceCalculator formats distance under 1km to nearest 10m (Borobudur 350 m)',
        () {
      final borobudurMeters =
          HaversineDistanceCalculator.calculateDistanceMeters(
        userLat,
        userLon,
        -7.607874,
        110.203751,
      );
      expect(borobudurMeters, closeTo(353.0, 5.0));
      expect(
        HaversineDistanceCalculator.formatDistance(borobudurMeters),
        equals('350 m'),
      );
    });

    test(
        'T08: HaversineDistanceCalculator formats distance over 1km with comma decimal (Pawon 1,6 km, Mendut 3,5 km, Setumbu 3,8 km)',
        () {
      final pawonMeters = HaversineDistanceCalculator.calculateDistanceMeters(
        userLat,
        userLon,
        -7.603400,
        110.219600,
      );
      expect(
        HaversineDistanceCalculator.formatDistance(pawonMeters),
        equals('1,6 km'),
      );

      final mendutMeters = HaversineDistanceCalculator.calculateDistanceMeters(
        userLat,
        userLon,
        -7.604500,
        110.237800,
      );
      expect(
        HaversineDistanceCalculator.formatDistance(mendutMeters),
        equals('3,5 km'),
      );

      final setumbuMeters = HaversineDistanceCalculator.calculateDistanceMeters(
        userLat,
        userLon,
        -7.606200,
        110.172200,
      );
      expect(
        HaversineDistanceCalculator.formatDistance(setumbuMeters),
        equals('3,8 km'),
      );
    });
  });
}
