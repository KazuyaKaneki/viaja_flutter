import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';
import 'package:viaja_app/features/home/presentation/providers/weather_provider.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/animated_weather_scene.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_weather_sky_card.dart';

WeatherSnapshot _snapshot({
  double temperature = 31,
  WeatherCondition condition = WeatherCondition.clear,
  double uv = 8,
  int rain = 10,
}) => WeatherSnapshot(
  temperature: temperature,
  condition: condition,
  uvIndex: uv,
  rainChancePercent: rain,
  windKmh: 9,
  fetchedAt: DateTime(2026, 10, 30, 12),
  sunrise: DateTime(2026, 10, 30, 5, 32),
  sunset: DateTime(2026, 10, 30, 17, 49),
);

Future<void> _pump(
  WidgetTester tester, {
  required Future<WeatherViewState> Function() state,
  DateTime? now,
}) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        weatherProvider.overrideWith((ref) => state()),
        weatherPlaceLabelProvider.overrideWithValue('Semarang'),
        homeClockProvider.overrideWithValue(
          () => now ?? DateTime(2026, 10, 30, 12),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: HomeWeatherSkyCard()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('midday sun shows the temperature, UV and sun tips', (
    tester,
  ) async {
    await _pump(tester, state: () async => WeatherReady(_snapshot()));

    expect(find.text('Semarang · Cerah'), findsOneWidget);
    expect(find.text('31°'), findsOneWidget);
    expect(find.text('Siang'), findsOneWidget);
    expect(find.text('UV 8 · Sangat tinggi'), findsOneWidget);
    expect(find.text('Tabir surya'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rainy night replaces UV with rain chance and wind', (
    tester,
  ) async {
    await _pump(
      tester,
      state: () async => WeatherReady(
        _snapshot(
          temperature: 24,
          condition: WeatherCondition.rain,
          uv: 0,
          rain: 60,
        ),
      ),
      now: DateTime(2026, 10, 30, 21),
    );

    expect(find.text('Semarang · Hujan'), findsOneWidget);
    expect(find.text('Malam'), findsOneWidget);
    expect(find.text('Hujan 60% · Angin 9 km/j'), findsOneWidget);
    expect(find.textContaining('UV'), findsNothing);
    expect(find.text('Jas hujan'), findsOneWidget);
    expect(find.byIcon(Icons.umbrella_rounded), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('evening and morning use their own labels', (tester) async {
    await _pump(
      tester,
      state: () async => WeatherReady(_snapshot(uv: 3)),
      now: DateTime(2026, 10, 30, 17),
    );
    expect(find.text('Sore'), findsOneWidget);
  });

  testWidgets('without a position the card asks to turn on location', (
    tester,
  ) async {
    await _pump(tester, state: () async => const WeatherNeedsLocation());

    expect(find.text('Aktifkan lokasi'), findsOneWidget);
    expect(find.text('Semarang · Cerah'), findsNothing);
    expect(find.text('31°'), findsNothing);
  });

  testWidgets('a failed lookup offers a retry', (tester) async {
    var lookups = 0;
    await _pump(
      tester,
      state: () async {
        lookups++;
        return const WeatherUnavailable();
      },
    );
    expect(find.text('Cuaca belum tersedia'), findsOneWidget);
    expect(lookups, 1);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(lookups, 2);
  });

  testWidgets('older data says when it was fetched', (tester) async {
    await _pump(
      tester,
      state: () async => WeatherReady(_snapshot(), isStale: true),
    );

    expect(find.textContaining('Data terakhir 12:00'), findsOneWidget);
  });

  group('AnimatedWeatherScene & AnimatedWeatherBadge', () {
    for (final entry in <(WeatherCondition, DateTime, String)>[
      (WeatherCondition.clear, DateTime(2026, 10, 30, 12), 'clear noon'),
      (WeatherCondition.clear, DateTime(2026, 10, 30, 21), 'clear night'),
      (WeatherCondition.cloudy, DateTime(2026, 10, 30, 14), 'cloudy day'),
      (WeatherCondition.rain, DateTime(2026, 10, 30, 15), 'rain day'),
      (WeatherCondition.thunderstorm, DateTime(2026, 10, 30, 19), 'thunderstorm'),
      (WeatherCondition.fog, DateTime(2026, 10, 30, 6), 'fog morning'),
    ]) {
      testWidgets('renders and animates ${entry.$3} cleanly', (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              weatherProvider.overrideWith(
                (ref) async => WeatherReady(_snapshot(condition: entry.$1)),
              ),
              weatherPlaceLabelProvider.overrideWithValue('Semarang'),
              homeClockProvider.overrideWithValue(() => entry.$2),
            ],
            child: const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: HomeWeatherSkyCard(animate: true),
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 2200));

        expect(find.byType(AnimatedWeatherScene), findsOneWidget);
        expect(find.byType(AnimatedWeatherBadge), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('loading state renders AnimatedWeatherShimmer cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            weatherProvider.overrideWith((ref) => Future<WeatherViewState>.delayed(
              const Duration(seconds: 5),
              () => const WeatherUnavailable(),
            )),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: HomeWeatherSkyCard(animate: true),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AnimatedWeatherShimmer), findsOneWidget);
      expect(find.text('Mengambil cuaca…'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Flush pending provider timer cleanly.
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('respects disableAnimations and settles immediately', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: ProviderScope(
            overrides: [
              weatherProvider.overrideWith(
                (ref) async => WeatherReady(_snapshot(condition: WeatherCondition.rain)),
              ),
              weatherPlaceLabelProvider.overrideWithValue('Semarang'),
              homeClockProvider.overrideWithValue(() => DateTime(2026, 10, 30, 12)),
            ],
            child: const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(child: HomeWeatherSkyCard()),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Semarang · Hujan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
