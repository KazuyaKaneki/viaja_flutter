import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/home/domain/models/home_section_style.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';
import 'package:viaja_app/features/home/presentation/providers/weather_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_section_style_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_main_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_friends_postcard.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_unlock_ring_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_weather_sky_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_weather_widget.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void useView(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        tileLayerBuilderProvider.overrideWithValue(
          (context) => const SizedBox.shrink(),
        ),
        weatherProvider.overrideWith(
          (ref) async => WeatherReady(
            WeatherSnapshot(
              temperature: 31,
              condition: WeatherCondition.clear,
              uvIndex: 8,
              rainChancePercent: 10,
              windKmh: 9,
              fetchedAt: DateTime(2026, 10, 30, 12),
            ),
          ),
        ),
        weatherPlaceLabelProvider.overrideWithValue('Semarang'),
        homeClockProvider.overrideWithValue(() => DateTime(2026, 10, 30, 12)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<ProviderContainer> pumpHome(WidgetTester tester, Size size) async {
    useView(tester, size);
    final container = createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: HomeMainView())),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  for (final width in [360.0, 390.0]) {
    testWidgets(
      'playful sections render without overflow at ${width.toInt()}',
      (tester) async {
        await pumpHome(tester, Size(width, 4200));

        expect(find.byType(HomeFriendsPostcard), findsOneWidget);
        expect(find.byType(HomeUnlockRingCard), findsOneWidget);
        expect(find.byType(HomeWeatherSkyCard), findsOneWidget);
        expect(
          find.byKey(const ValueKey('home-nearby-map-playful')),
          findsOneWidget,
        );
        expect(find.text('Tinggal 2 lagi!'), findsOneWidget);
        expect(find.text('31°'), findsOneWidget);
        expect(find.text('KARTU POS'), findsOneWidget);
        expect(find.text('Candi Pawon'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('classic style restores the original sections', (tester) async {
    final container = await pumpHome(tester, const Size(390, 4200));
    container
        .read(homeSectionStyleProvider.notifier)
        .setStyle(HomeSectionStyle.classic);
    await tester.pumpAndSettle();

    expect(find.byType(HomeFriendsWidget), findsOneWidget);
    expect(find.byType(HomeWeatherWidget), findsOneWidget);
    expect(find.byType(HomeFriendsPostcard), findsNothing);
    expect(find.byKey(const ValueKey('home-nearby-map-playful')), findsNothing);
  });

  testWidgets('playful actions keep the original navigation', (tester) async {
    final container = await pumpHome(tester, const Size(390, 4200));

    await tester.tap(find.text('Buka Feeds →'));
    await tester.pump();
    expect(container.read(homeViewModelProvider).selectedNavIndex, 3);

    await tester.tap(find.text('Buka Peta →'));
    await tester.pump();
    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);

    await tester.tap(find.text('Candi Pawon'));
    await tester.pump();
    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);

    await tester.tap(find.byKey(const Key('home_unlock_ring_card')));
    await tester.pumpAndSettle();
    expect(find.byType(BadgeDetailSheet), findsOneWidget);
  });
}
