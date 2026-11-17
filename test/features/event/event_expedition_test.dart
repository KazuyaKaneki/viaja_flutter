import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/providers/event_location_providers.dart';
import 'package:viaja_app/features/event/presentation/utils/event_navigation.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_scan_view_model.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_expedition_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scan_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_speed_leaderboard_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/expedition/expedition_header.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_event_pin_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/scan_qr_scanner.dart';

import '../home/fakes/fake_scan_qr_scanner.dart';

void _useView(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

ProviderContainer _container({FakeScanQrScanner? scanner}) {
  return ProviderContainer(
    overrides: [
      tileLayerBuilderProvider.overrideWithValue(
        (context) => const SizedBox.shrink(),
      ),
      if (scanner != null)
        scanQrScannerBuilderProvider.overrideWithValue(scanner.build),
    ],
  );
}

void main() {
  group('Event destinations 1 to 3', () {
    for (final count in const [1, 2, 3]) {
      test('$count destination(s) drive totals and progress text', () {
        final container = _container();
        addTearDown(container.dispose);
        container
            .read(eventViewModelProvider.notifier)
            .setDestinationCount(count);
        final state = container.read(eventViewModelProvider);
        expect(state.locations.length, count);
        expect(state.totalDestinations, count);
        expect(state.userProgressText, '0/$count kunci');
        expect(
          state.leaderboard.every((e) => e.totalLocations == count),
          isTrue,
        );
        expect(container.read(eventStopsProximityProvider).length, count);
      });
    }
  });

  group('Event geofence validation', () {
    test(
      'a scan away from the event location is rejected as out of range',
      () async {
        final container = _container();
        addTearDown(container.dispose);
        final sub = container.listen(
          eventScanViewModelProvider('candi_borobudur'),
          (_, _) {},
        );
        addTearDown(sub.close);
        final viewModel = container.read(
          eventScanViewModelProvider('candi_borobudur').notifier,
        );

        final result = await viewModel.submitManualCode('BORO03');

        expect(result?.status, EventValidationStatus.outOfRange);
        expect(
          container
              .read(eventScanViewModelProvider('candi_borobudur'))
              .isOutOfRange,
          isTrue,
        );
        expect(container.read(eventViewModelProvider).userKeysCount, 0);
      },
    );

    test('a scan at the event location claims the key', () async {
      final container = _container();
      addTearDown(container.dispose);
      container
          .read(eventSimulatedPositionProvider.notifier)
          .standAt('candi_borobudur');
      final sub = container.listen(
        eventScanViewModelProvider('candi_borobudur'),
        (_, _) {},
      );
      addTearDown(sub.close);
      final stop = eventStopById(
        container.read(eventStopsProximityProvider),
        'candi_borobudur',
      )!;
      expect(stop.isInRange, isTrue);

      final result = await container
          .read(eventScanViewModelProvider('candi_borobudur').notifier)
          .submitManualCode('boro03');

      expect(result?.isSuccess, isTrue);
      final state = container.read(eventViewModelProvider);
      expect(state.userKeysCount, 1);
      final claimed = state.locations.firstWhere(
        (l) => l.id == 'candi_borobudur',
      );
      expect(claimed.status, EventKeyStatus.claimed);
      expect(claimed.claimedAt, isNotNull);
    });

    test('the default simulated user near Borobudur is out of range', () {
      final container = _container();
      addTearDown(container.dispose);
      final stops = container.read(eventStopsProximityProvider);
      expect(stops.every((s) => !s.isInRange), isTrue);
      expect(container.read(eventScannableStopProvider), isNull);
      expect(
        container.read(eventNextPendingStopProvider)?.location.id,
        'candi_borobudur',
      );
    });

    test('manual code must be 5-12 alphanumeric characters', () {
      final container = _container();
      addTearDown(container.dispose);
      final sub = container.listen(eventScanViewModelProvider(null), (_, _) {});
      addTearDown(sub.close);
      final viewModel = container.read(
        eventScanViewModelProvider(null).notifier,
      );
      expect(viewModel.validateManualCode('ABC'), isNotNull);
      expect(viewModel.validateManualCode('ABCDEFGHIJ123'), isNotNull);
      expect(viewModel.validateManualCode('CK01A'), isNull);
      expect(viewModel.validateManualCode('AB-C12'), isNotNull);
      expect(viewModel.validateManualCode('BORO03'), isNull);
    });
  });

  group('EventExpeditionView', () {
    Future<ProviderContainer> pumpView(
      WidgetTester tester, {
      Size size = const Size(390, 2600),
      ProviderContainer? container,
    }) async {
      _useView(tester, size);
      final c = container ?? _container();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(home: EventExpeditionView()),
        ),
      );
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('shows location, validity period and prize', (tester) async {
      await pumpView(tester);
      expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
      expect(find.text('Lokasi'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ExpeditionTicketCard),
          matching: find.text('3 destinasi'),
        ),
        findsOneWidget,
      );
      expect(find.text('Berlaku'), findsOneWidget);
      expect(find.text('10–24 Okt'), findsOneWidget);
      expect(find.text('Hadiah'), findsWidgets);
      expect(find.text('Jersey Real Madrid'), findsWidgets);
      expect(find.text('Rute Kode Rahasia'), findsOneWidget);
      expect(find.text('Cara Menang'), findsOneWidget);
      expect(find.text('Klasemen Waktu Tercepat'), findsOneWidget);
      for (final id in const [
        'kawah_ijen',
        'ranu_kumbolo',
        'candi_borobudur',
      ]) {
        expect(find.byKey(ValueKey('expedition-stop-$id')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('scan is locked away from the location and enabled on site', (
      tester,
    ) async {
      final container = await pumpView(tester);
      final scanButton = find.byKey(
        const ValueKey('stop-scan-candi_borobudur'),
      );
      expect(tester.widget<ElevatedButton>(scanButton).onPressed, isNull);
      expect(find.text('Navigasi ke Candi Borobudur'), findsOneWidget);

      container
          .read(eventSimulatedPositionProvider.notifier)
          .standAt('candi_borobudur');
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.widget<ElevatedButton>(scanButton).onPressed, isNotNull);
      expect(find.text('Pindai Kode di Candi Borobudur'), findsOneWidget);
    });

    testWidgets('Navigasi forwards to the event pin in Eksplorasi', (
      tester,
    ) async {
      final container = await pumpView(tester);
      await tester.ensureVisible(
        find.byKey(const ValueKey('stop-navigate-kawah_ijen')),
      );
      await tester.tap(find.byKey(const ValueKey('stop-navigate-kawah_ijen')));
      await tester.pumpAndSettle();

      expect(
        container.read(explorationFocusDestinationProvider),
        eventFocusId('kawah_ijen'),
      );
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    });

    testWidgets('one-destination events render a single location', (
      tester,
    ) async {
      final container = _container();
      container.read(eventViewModelProvider.notifier).setDestinationCount(1);
      await pumpView(tester, container: container);
      expect(
        find.descendant(
          of: find.byType(ExpeditionTicketCard),
          matching: find.text('1 destinasi'),
        ),
        findsOneWidget,
      );
      expect(find.text('Lokasi Kode Rahasia'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('expedition-stop-kawah_ijen')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('expedition-stop-candi_borobudur')),
        findsNothing,
      );
    });

    testWidgets('no overflow at 360 and 430 widths', (tester) async {
      for (final width in const [360.0, 430.0]) {
        await pumpView(tester, size: Size(width, 2600));
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('EventScanView', () {
    testWidgets('shows the out-of-range status and offers navigation', (
      tester,
    ) async {
      _useView(tester, const Size(390, 844));
      final scanner = FakeScanQrScanner();
      final container = _container(scanner: scanner);
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventScanView(locationId: 'candi_borobudur'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Scan Kode Event'), findsOneWidget);
      expect(find.text('Navigasi ke Lokasi Event'), findsOneWidget);

      scanner.config!.onDetect('BORO03');
      await tester.pumpAndSettle();
      expect(find.text('Kode terdeteksi'), findsOneWidget);
    });
  });

  group('Exploration event pins', () {
    testWidgets('focusing an event id selects its pin and shows the card', (
      tester,
    ) async {
      _useView(tester, const Size(390, 844));
      final container = _container();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                ref.watch(isExplorationNavbarHiddenProvider);
                return const Scaffold(body: ExplorationMainView());
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      container
          .read(explorationFocusDestinationProvider.notifier)
          .focus(eventFocusId('candi_borobudur'));
      await tester.pumpAndSettle();

      expect(
        container.read(explorationSelectedEventPinProvider),
        'candi_borobudur',
      );
      expect(container.read(explorationFocusDestinationProvider), isNull);
      expect(
        find.byKey(const ValueKey('exploration-event-pin-card')),
        findsOneWidget,
      );
      expect(find.text('Buka Event'), findsOneWidget);
    });
  });

  group('EventSpeedLeaderboardView', () {
    Future<ProviderContainer> pumpBoard(WidgetTester tester, Size size) async {
      _useView(tester, size);
      final container = _container();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: EventSpeedLeaderboardView()),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('renders podium, time-based rows and the sticky standing', (
      tester,
    ) async {
      await pumpBoard(tester, const Size(390, 1600));
      expect(find.text('Klasemen'), findsOneWidget);
      expect(find.textContaining('Babak'), findsNothing);
      expect(find.text('Nadira Putri'), findsWidgets);
      expect(find.byKey(const ValueKey('speed-row-Nadira Putri')), findsOneWidget);
      expect(find.text('Sudah selesai'), findsOneWidget);
      expect(find.text('Belum menemukan kode'), findsWidgets);
      expect(find.byKey(const ValueKey('speed-row-me-sticky')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('filter Sudah selesai shows the empty state at the start', (
      tester,
    ) async {
      await pumpBoard(tester, const Size(390, 1600));
      await tester.tap(find.text('Sudah selesai'));
      await tester.pumpAndSettle();
      expect(
        find.text('Belum ada penjelajah di kategori ini.'),
        findsOneWidget,
      );
    });

    for (final width in const [360.0, 430.0]) {
      testWidgets('no overflow at ${width.round()} width', (tester) async {
        await pumpBoard(tester, Size(width, 1600));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('expedition preview opens the new leaderboard', (tester) async {
      _useView(tester, const Size(390, 3200));
      final container = _container();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: EventExpeditionView()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat klasemen lengkap'));
      await tester.pumpAndSettle();
      expect(find.byType(EventSpeedLeaderboardView), findsOneWidget);
    });

    testWidgets(
      'B-022 & D21: tab Semua includes all participants even when <= 3 and shows D21 rules',
      (tester) async {
        _useView(tester, const Size(390, 1600));
        final container = ProviderContainer(
          overrides: [
            tileLayerBuilderProvider.overrideWithValue(
              (context) => const SizedBox.shrink(),
            ),
            eventViewModelProvider.overrideWith(_TwoPlayerLeaderboardVm.new),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventSpeedLeaderboardView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Belum ada penjelajah di kategori ini.'), findsNothing);
        expect(find.byKey(const ValueKey('speed-row-Peserta Satu')), findsOneWidget);
        expect(find.byKey(const ValueKey('speed-row-Kamu')), findsOneWidget);
        expect(
          find.textContaining('poin terbanyak, lalu jumlah kode terbanyak'),
          findsOneWidget,
        );
      },
    );
  });
}

class _TwoPlayerLeaderboardVm extends EventViewModel {
  @override
  EventState build() {
    final base = super.build();
    const entries = [
      EventLeaderboardEntry(
        rank: 1,
        name: 'Peserta Satu',
        initials: 'PS',
        keysCount: 1,
        locationsCompleted: 1,
        totalLocations: 3,
      ),
      EventLeaderboardEntry(
        rank: 2,
        name: 'Kamu',
        initials: 'KM',
        keysCount: 0,
        locationsCompleted: 0,
        totalLocations: 3,
        isCurrentUser: true,
      ),
    ];
    return base.copyWith(
      leaderboard: entries,
      currentUserEntry: entries.last,
    );
  }
}
