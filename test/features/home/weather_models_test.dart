import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/home/data/repositories/weather_repository.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';
import 'package:viaja_app/features/home/presentation/providers/weather_provider.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/weather_sky_style.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_card_palette.dart';

WeatherSnapshot _snapshot({
  double temperature = 28,
  WeatherCondition condition = WeatherCondition.clear,
  double uv = 4,
  int rain = 10,
  DateTime? fetchedAt,
}) => WeatherSnapshot(
  temperature: temperature,
  condition: condition,
  uvIndex: uv,
  rainChancePercent: rain,
  windKmh: 8,
  fetchedAt: fetchedAt ?? DateTime(2026, 10, 30, 12),
);

void main() {
  group('WeatherCondition.fromWmoCode', () {
    test('maps the WMO codes Open-Meteo sends', () {
      expect(WeatherCondition.fromWmoCode(0), WeatherCondition.clear);
      expect(WeatherCondition.fromWmoCode(1), WeatherCondition.clear);
      expect(WeatherCondition.fromWmoCode(2), WeatherCondition.cloudy);
      expect(WeatherCondition.fromWmoCode(3), WeatherCondition.cloudy);
      expect(WeatherCondition.fromWmoCode(45), WeatherCondition.fog);
      expect(WeatherCondition.fromWmoCode(61), WeatherCondition.rain);
      expect(WeatherCondition.fromWmoCode(81), WeatherCondition.rain);
      expect(WeatherCondition.fromWmoCode(95), WeatherCondition.thunderstorm);
      expect(WeatherCondition.fromWmoCode(99), WeatherCondition.thunderstorm);
    });
  });

  group('DayPhase.resolve', () {
    final sunrise = DateTime(2026, 10, 30, 5, 40);
    final sunset = DateTime(2026, 10, 30, 17, 50);

    DayPhase at(int hour, int minute) => DayPhase.resolve(
      DateTime(2026, 10, 30, hour, minute),
      sunrise: sunrise,
      sunset: sunset,
    );

    test('follows the sun at the position', () {
      expect(at(5, 0), DayPhase.night);
      expect(at(5, 40), DayPhase.morning);
      expect(at(9, 59), DayPhase.morning);
      expect(at(10, 0), DayPhase.noon);
      expect(at(15, 29), DayPhase.noon);
      expect(at(15, 30), DayPhase.afternoon);
      expect(at(18, 19), DayPhase.afternoon);
      expect(at(18, 20), DayPhase.night);
      expect(at(23, 0), DayPhase.night);
    });

    test('falls back to fixed hours without sun times', () {
      expect(DayPhase.resolve(DateTime(2026, 10, 30, 5, 29)), DayPhase.night);
      expect(DayPhase.resolve(DateTime(2026, 10, 30, 7)), DayPhase.morning);
      expect(DayPhase.resolve(DateTime(2026, 10, 30, 12)), DayPhase.noon);
      expect(DayPhase.resolve(DateTime(2026, 10, 30, 17)), DayPhase.afternoon);
      expect(DayPhase.resolve(DateTime(2026, 10, 30, 18, 30)), DayPhase.night);
    });
  });

  group('WeatherSnapshot.fromOpenMeteo', () {
    test('reads current and daily values', () {
      final snapshot = WeatherSnapshot.fromOpenMeteo({
        'current': {
          'temperature_2m': 30.6,
          'weather_code': 61,
          'wind_speed_10m': 12.4,
          'uv_index': 7.2,
        },
        'daily': {
          'sunrise': ['2026-10-30T05:32'],
          'sunset': ['2026-10-30T17:49'],
          'precipitation_probability_max': [70],
        },
      }, fetchedAt: DateTime(2026, 10, 30, 9));

      expect(snapshot.roundedTemperature, 31);
      expect(snapshot.condition, WeatherCondition.rain);
      expect(snapshot.roundedUv, 7);
      expect(snapshot.windKmh, 12.4);
      expect(snapshot.rainChancePercent, 70);
      expect(snapshot.sunrise, DateTime(2026, 10, 30, 5, 32));
      expect(snapshot.sunset, DateTime(2026, 10, 30, 17, 49));
    });

    test('rejects a response without a current block', () {
      expect(
        () => WeatherSnapshot.fromOpenMeteo({}, fetchedAt: DateTime(2026)),
        throwsFormatException,
      );
    });
  });

  test('the request rounds the position to two decimals', () {
    final uri = WeatherRepository().requestUri(
      const LatLng(-7.60951, 110.2065),
    );

    expect(uri.host, 'api.open-meteo.com');
    expect(uri.queryParameters['latitude'], '-7.61');
    expect(uri.queryParameters['longitude'], '110.21');
    expect(uri.queryParameters['timezone'], 'auto');
  });

  group('WeatherSkyStyle', () {
    test('every part of the day has its own sky', () {
      final gradients = {
        for (final phase in DayPhase.values)
          WeatherSkyStyle.of(phase, WeatherCondition.clear).gradient.first,
      };

      expect(gradients.length, DayPhase.values.length);
    });

    test('the same hour looks different with a different sky', () {
      final clear = WeatherSkyStyle.of(DayPhase.noon, WeatherCondition.clear);
      final storm = WeatherSkyStyle.of(
        DayPhase.noon,
        WeatherCondition.thunderstorm,
      );

      expect(storm.gradient.first, isNot(clear.gradient.first));
      expect(storm.icon, Icons.thunderstorm_rounded);
      expect(storm.showRain, isTrue);
      expect(clear.showRain, isFalse);
    });

    test('a clear night shows the moon and stars', () {
      final style = WeatherSkyStyle.of(DayPhase.night, WeatherCondition.clear);

      expect(style.icon, Icons.nightlight_round);
      expect(style.showStars, isTrue);
    });
  });

  group('WeatherAdvice', () {
    test('rain asks for a raincoat', () {
      final tips = WeatherAdvice.tips(
        _snapshot(condition: WeatherCondition.rain),
        DayPhase.noon,
      );

      expect(tips.map((t) => t.label), contains('Jas hujan'));
      expect(tips.length, lessThanOrEqualTo(WeatherAdvice.maxTips));
    });

    test('high UV in daylight asks for sunscreen and a hat', () {
      final tips = WeatherAdvice.tips(_snapshot(uv: 9), DayPhase.noon);

      expect(tips.map((t) => t.label), containsAll(['Tabir surya', 'Topi']));
    });

    test('night asks for a torch and never for sunscreen', () {
      final tips = WeatherAdvice.tips(_snapshot(uv: 0), DayPhase.night);

      expect(tips.map((t) => t.label), contains('Senter'));
      expect(tips.map((t) => t.label), isNot(contains('Tabir surya')));
    });

    test('there is always at least one tip, never a duplicate', () {
      final tips = WeatherAdvice.tips(
        _snapshot(uv: 0, temperature: 26),
        DayPhase.noon,
      );

      expect(tips, isNotEmpty);
      expect(tips.map((t) => t.label).toSet().length, tips.length);
    });
  });

  group('WeatherCache', () {
    const here = LatLng(-7.61, 110.21);

    test('reuses a snapshot near the same spot within 30 minutes', () {
      final cache = WeatherCache()..put(here, _snapshot());

      expect(
        cache.freshFor(
          const LatLng(-7.62, 110.21),
          DateTime(2026, 10, 30, 12, 20),
        ),
        isNotNull,
      );
    });

    test('drops a snapshot that is old or far away', () {
      final cache = WeatherCache()..put(here, _snapshot());

      expect(cache.freshFor(here, DateTime(2026, 10, 30, 12, 31)), isNull);
      expect(
        cache.freshFor(
          const LatLng(-7.2, 110.4),
          DateTime(2026, 10, 30, 12, 5),
        ),
        isNull,
      );
      expect(cache.latest, isNotNull);
    });
  });

  group('LeagueCardPalette', () {
    test('each league has its own header colours', () {
      final firstColours = {
        for (final kind in LeagueTierKind.values)
          LeagueCardPalette.of(kind).headerGradient.colors.first,
      };

      expect(firstColours.length, LeagueTierKind.values.length);
    });

    test('the borders differ per league as well', () {
      final borders = {
        for (final kind in LeagueTierKind.values)
          LeagueCardPalette.of(kind).border,
      };

      expect(borders.length, LeagueTierKind.values.length);
    });
  });
}
