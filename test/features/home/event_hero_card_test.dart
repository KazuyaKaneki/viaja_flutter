import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/data/repositories/home_arrival_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/presentation/views/event_expedition_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';
import 'package:viaja_app/features/home/presentation/view_models/event_hero_variant_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_parts.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_check_in_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';

import 'fakes/fake_scan_qr_scanner.dart';

/// Without GPS the card shows the destination nearest to the simulated spot.
final _nearest = const MockHomeArrivalRepository().getCurrentArrival();

String _plakatFor(String destinationName) {
  return MockScanQrRepository.plakatDestinationNames.entries
      .firstWhere((entry) => entry.value == destinationName)
      .key;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void useView(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pumpCard(
    WidgetTester tester, {
    required EventHeroPlacement placement,
    required EventHeroVariant variant,
    Size size = const Size(390, 900),
  }) async {
    useView(tester, size);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: EventHeroCard(placement: placement, variant: variant),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  test('default variants are ticket for Home and Hub Misi', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final state = container.read(eventHeroVariantProvider);
    expect(state.home, EventHeroVariant.ticket);
    expect(state.hubMisi, EventHeroVariant.ticket);

    container
        .read(eventHeroVariantProvider.notifier)
        .setVariant(EventHeroPlacement.home, EventHeroVariant.postcard);
    expect(
      container
          .read(eventHeroVariantProvider)
          .variantFor(EventHeroPlacement.home),
      EventHeroVariant.postcard,
    );
    expect(
      container.read(eventHeroVariantProvider).hubMisi,
      EventHeroVariant.ticket,
    );
  });

  for (final placement in EventHeroPlacement.values) {
    for (final variant in EventHeroVariant.values) {
      testWidgets(
        '${variant.name} on ${placement.name} renders content and opens the event screen',
        (tester) async {
          final container = await pumpCard(
            tester,
            placement: placement,
            variant: variant,
          );
          final eventState = container.read(eventViewModelProvider);

          expect(
            find.byKey(ValueKey('event-hero-${variant.name}')),
            findsOneWidget,
          );
          expect(find.text('EVENT AKTIF'), findsOneWidget);
          expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
          expect(
            find.text(
              variant == EventHeroVariant.ticket
                  ? 'Jejak Nusantara'
                  : 'Jejak Nusantara · Babak 01',
            ),
            findsOneWidget,
          );
          if (variant == EventHeroVariant.ticket) {
            expect(find.textContaining('Babak'), findsNothing);
            expect(find.text('Epic'), findsOneWidget);
          }
          expect(find.text('+1.200 XP'), findsOneWidget);
          expect(find.text(eventState.remainingTimeFormatted), findsOneWidget);
          expect(find.text('0/3 kunci'), findsOneWidget);
          expect(find.text('0%'), findsOneWidget);
          expect(find.text('#18'), findsOneWidget);
          expect(find.byType(EventHeroPhoto), findsWidgets);
          expect(
            find.text('Lencana Cahaya Timur · Epic'),
            placement == EventHeroPlacement.hubMisi &&
                    variant != EventHeroVariant.ticket
                ? findsOneWidget
                : findsNothing,
          );

          await tester.tap(find.text('Lanjutkan Event'));
          await tester.pumpAndSettle();
          expect(find.byType(EventExpeditionView), findsOneWidget);
        },
      );
    }
  }

  for (final variant in EventHeroVariant.values) {
    testWidgets('${variant.name} reflects key progress and completed state', (
      tester,
    ) async {
      final container = await pumpCard(
        tester,
        placement: EventHeroPlacement.home,
        variant: variant,
      );

      container
          .read(eventViewModelProvider.notifier)
          .applyScenario(EventDemoScenario.duaKunci);
      await tester.pumpAndSettle();
      expect(find.text('2/3 kunci'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);

      container
          .read(eventViewModelProvider.notifier)
          .applyScenario(EventDemoScenario.selesaiPemenang);
      await tester.pumpAndSettle();
      expect(find.text('EVENT SELESAI'), findsOneWidget);
      expect(find.text('Berakhir'), findsOneWidget);
      expect(find.text('Lihat Hasil'), findsOneWidget);
      expect(find.text('EVENT AKTIF'), findsNothing);
    });
  }

  testWidgets('photo falls back to a tinted placeholder when the asset fails', (
    tester,
  ) async {
    useView(tester, const Size(390, 400));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EventHeroPhoto(
            asset: 'assets/images/missing_event_cover.jpg',
            width: 120,
            height: 120,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EventHeroPhotoFallback), findsOneWidget);
  });

  for (final width in [360.0, 430.0]) {
    for (final placement in EventHeroPlacement.values) {
      for (final variant in EventHeroVariant.values) {
        testWidgets(
          '${variant.name} on ${placement.name} has no overflow at ${width.toInt()}px',
          (tester) async {
            final container = await pumpCard(
              tester,
              placement: placement,
              variant: variant,
              size: Size(width, 900),
            );
            expect(tester.takeException(), isNull);

            container
                .read(eventViewModelProvider.notifier)
                .applyScenario(EventDemoScenario.selesaiPemegangKunci);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets(
      'Home top section with event hero and check-in card has no overflow at ${width.toInt()}px',
      (tester) async {
        useView(tester, Size(width, 1200));
        final container = ProviderContainer();
        addTearDown(container.dispose);
        container
            .read(homeArrivalViewModelProvider.notifier)
            .setAtDestination(true);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      HomeHeaderWidget(),
                      HomeEventBannerWidget(),
                      HomeCheckInCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(HomeCheckInCard), findsOneWidget);

        container.read(homeArrivalViewModelProvider.notifier).markCheckedIn();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text('Sudah check-in · +${_nearest.xpReward} XP'),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('Hub Misi uses the ticket event hero by default', (tester) async {
    useView(tester, const Size(390, 2400));
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: HubMisiView(showBackButton: false)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('event-hero-ticket')), findsOneWidget);
    expect(find.text('Lanjutkan Event'), findsOneWidget);
  });

  testWidgets(
    'check-in card sits below the event hero on Home main and completes after scanning',
    (tester) async {
      useView(tester, const Size(390, 2600));
      final scanner = FakeScanQrScanner();
      final container = ProviderContainer(
        overrides: scanQrTestOverrides(scanner),
      );
      addTearDown(container.dispose);
      container
          .read(homeArrivalViewModelProvider.notifier)
          .setAtDestination(true);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: HomeMainView())),
        ),
      );
      await tester.pumpAndSettle();

      final heroFinder = find.byKey(const ValueKey('event-hero-ticket'));
      final checkInFinder = find.byKey(const ValueKey('home-check-in-card'));
      expect(heroFinder, findsOneWidget);
      expect(checkInFinder, findsOneWidget);
      expect(
        find.text('Kamu sudah tiba di ${_nearest.destinationName}'),
        findsOneWidget,
      );
      expect(find.text('+${_nearest.xpReward} XP'), findsOneWidget);
      expect(find.text('Streak jadi 6 hari'), findsOneWidget);
      expect(
        tester.getTopLeft(checkInFinder).dy,
        greaterThan(tester.getBottomLeft(heroFinder).dy),
      );
      expect(
        tester.getSize(checkInFinder).height,
        lessThan(tester.getSize(heroFinder).height),
      );

      final startXp = container.read(userProgressProvider).weeklyXp;
      await tester.tap(find.text('Check-in'));
      await tester.pumpAndSettle();
      expect(find.byType(ScanQrView), findsOneWidget);

      // The plakat of the card's own destination.
      scanner.emit(_plakatFor(_nearest.destinationName));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();

      expect(find.byType(ScanQrView), findsNothing);
      expect(container.read(homeArrivalViewModelProvider).isCheckedIn, isTrue);
      // FakeCheckInGateway awards 50 XP.
      expect(container.read(userProgressProvider).weeklyXp, startXp + 50);
      expect(find.byKey(const ValueKey('home-check-in-done')), findsOneWidget);
      expect(
        find.text('Sudah check-in · +${_nearest.xpReward} XP'),
        findsOneWidget,
      );
      expect(find.text('Check-in'), findsNothing);
    },
  );

  testWidgets(
    'leaving the scanner without checking in keeps the card pending',
    (tester) async {
      useView(tester, const Size(390, 2600));
      final container = ProviderContainer(
        overrides: scanQrTestOverrides(FakeScanQrScanner()),
      );
      addTearDown(container.dispose);
      container
          .read(homeArrivalViewModelProvider.notifier)
          .setAtDestination(true);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: HomeMainView())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Check-in'));
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();

      expect(container.read(homeArrivalViewModelProvider).isCheckedIn, isFalse);
      expect(find.byKey(const ValueKey('home-check-in-card')), findsOneWidget);
    },
  );

  testWidgets('navigating card replaces check-in when not at destination', (
    tester,
  ) async {
    useView(tester, const Size(390, 2600));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(homeArrivalViewModelProvider.notifier)
        .setAtDestination(false);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: HomeMainView())),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Kamu sudah tiba di ${_nearest.destinationName}'),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('event-hero-ticket')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-navigating-card')), findsOneWidget);
    expect(
      find.text(
        '${_nearest.destinationName} hanya ${_nearest.distanceLabel} darimu',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('home-navigating-button')));
    await tester.pump();
    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
  });

  testWidgets('demo hero switcher changes the Home event card variant', (
    tester,
  ) async {
    useView(tester, const Size(390, 844));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MainNavigationScaffold()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('event-hero-ticket')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.style_rounded));
    await tester.pumpAndSettle();
    expect(find.text('KARTU EVENT · HOME'), findsOneWidget);
    await tester.tap(find.text('Kartu Pos'));
    await tester.pumpAndSettle();

    expect(
      container.read(eventHeroVariantProvider).home,
      EventHeroVariant.postcard,
    );
    expect(find.byKey(const ValueKey('event-hero-postcard')), findsOneWidget);
    expect(find.byKey(const ValueKey('event-hero-ticket')), findsNothing);

    await tester.tap(find.byIcon(Icons.style_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sampul Foto'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('event-hero-poster')), findsOneWidget);
    expect(
      container.read(eventHeroVariantProvider).hubMisi,
      EventHeroVariant.ticket,
    );
  });
}
