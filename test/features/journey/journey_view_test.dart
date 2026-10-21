import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/journey/presentation/views/journey_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pumpLauncher(
    WidgetTester tester, {
    Size size = const Size(390, 2800),
    void Function(ProviderContainer container)? before,
  }) async {
    useViewport(tester, size);
    final container = ProviderContainer(
      overrides: [
        journeyClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 21, 9, 0),
        ),
      ],
    );
    addTearDown(container.dispose);
    before?.call(container);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const JourneyView(),
                    ),
                  ),
                  child: const Text('Buka Jarak'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka Jarak'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tapVisit(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey('journey-visit-$key'));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final width in [360.0, 430.0]) {
    testWidgets('renders all sections without overflow at ${width.toInt()}px', (
      tester,
    ) async {
      await pumpLauncher(tester, size: Size(width, 2800));

      expect(tester.takeException(), isNull);
      expect(find.text('Jarak Tempuh'), findsOneWidget);
      expect(find.text('Jejak perjalananmu'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('journey-route-illustration')),
        findsOneWidget,
      );
      expect(find.text('1.428'), findsNWidgets(2));
      expect(find.text('+12,5 km minggu ini'), findsOneWidget);
      expect(find.text('≈ 1,8× Jakarta–Surabaya'), findsOneWidget);
      expect(find.text('Destinasi dikunjungi'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('Provinsi dijelajahi'), findsOneWidget);
      expect(find.text('Check-in tercatat'), findsOneWidget);
      expect(find.text('57'), findsOneWidget);
      expect(find.text('Misi diselesaikan'), findsOneWidget);
      expect(find.text('24'), findsOneWidget);
      expect(find.text('7 Hari Terakhir'), findsOneWidget);
      expect(find.text('12,5 km'), findsOneWidget);
      expect(find.text('48,6 km'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('journey-bar-Rab-today')),
        findsOneWidget,
      );
      expect(find.text('Destinasi yang Dikunjungi'), findsOneWidget);
      expect(find.text('8 tempat'), findsOneWidget);
      expect(find.text('Candi Borobudur'), findsOneWidget);
      expect(find.text('Gunung Bromo'), findsOneWidget);
      expect(find.text('Target Jarak'), findsOneWidget);
      expect(find.text('1.428 / 2.000 km'), findsOneWidget);
      expect(
        find.text('572 km lagi untuk Lencana Lintas Pulau'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('journey-milestone-2000-current')),
        findsOneWidget,
      );
      expect(find.text('Jelajahi Destinasi Baru'), findsOneWidget);
    });
  }

  for (final width in [360.0, 430.0]) {
    testWidgets('scrolls a short ${width.toInt()}px phone without overflow', (
      tester,
    ) async {
      await pumpLauncher(tester, size: Size(width, 740));
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('Target Jarak'),
        300,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('journey-scroll')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Target Jarak'), findsOneWidget);
      expect(find.text('Jelajahi Destinasi Baru'), findsOneWidget);
    });
  }

  testWidgets('tapping a searchable visit opens DestinationDetailView', (
    tester,
  ) async {
    await pumpLauncher(tester);
    await tapVisit(tester, DestinationCatalog.candiBorobudurId);

    final detail = tester.widget<DestinationDetailView>(
      find.byType(DestinationDetailView),
    );
    expect(detail.destinationId, DestinationCatalog.candiBorobudurId);
  });

  testWidgets('tapping an exploration-only check-in focuses it on the map', (
    tester,
  ) async {
    final container = await pumpLauncher(
      tester,
      before: (container) => container
          .read(checkedInDestinationsProvider.notifier)
          .checkIn(DestinationCatalog.candiPawonId),
    );
    expect(find.text('Candi Pawon'), findsOneWidget);

    await tapVisit(tester, DestinationCatalog.candiPawonId);

    expect(
      container.read(explorationFocusDestinationProvider),
      DestinationCatalog.candiPawonId,
    );
    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    expect(find.byType(JourneyView), findsNothing);
    expect(find.byType(DestinationDetailView), findsNothing);
  });

  testWidgets('tapping an uncatalogued visit opens the Exploration tab', (
    tester,
  ) async {
    final container = await pumpLauncher(tester);
    await tapVisit(tester, 'gunung-bromo');

    expect(container.read(explorationFocusDestinationProvider), isNull);
    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    expect(find.byType(JourneyView), findsNothing);
  });

  testWidgets('Jelajahi Destinasi Baru switches to Exploration and pops', (
    tester,
  ) async {
    final container = await pumpLauncher(tester);
    await tester.tap(find.byKey(const ValueKey('journey-explore-button')));
    await tester.pumpAndSettle();

    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    expect(find.byType(JourneyView), findsNothing);
    expect(find.text('Buka Jarak'), findsOneWidget);
  });

  testWidgets('share copies journey text and shows a snackbar', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pumpLauncher(tester);
    await tester.tap(find.byKey(const ValueKey('journey-share-button')));
    await tester.pumpAndSettle();

    expect(
      copied,
      'Aku sudah menempuh 1.428 km dan menjelajahi 42 destinasi bersama Viaja! 🧭',
    );
    expect(
      find.text('Teks perjalanan disalin. Bagikan ke temanmu!'),
      findsOneWidget,
    );
  });
}
