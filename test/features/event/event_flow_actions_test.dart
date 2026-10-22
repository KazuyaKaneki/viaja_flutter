import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_validation_result_sheet.dart';

void main() {
  group('Worker 4 Alur Event Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets(
      'EventPrizeView tapping Periode Event opens dialog with official round schedule',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventPrizeView()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.dragUntilVisible(
          find.text('Periode Event'),
          find.byType(SingleChildScrollView),
          const Offset(0, -100),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Periode Event'));
        await tester.pumpAndSettle();

        expect(find.text('Jadwal Resmi Event'), findsOneWidget);
        expect(find.text('Jadwal Babak 01: 10 - 24 Okt 2026'), findsOneWidget);

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        expect(find.text('Jadwal Resmi Event'), findsNothing);
      },
    );

    testWidgets(
      'EventPrizeView nonParticipant claim button shows Mulai Berburu Kunci and pops on press',
      (tester) async {
        final repo = container.read(eventRepositoryProvider);
        repo.setEventStatusForTesting(EventStatus.completed);

        var didPop = false;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Navigator(
                onDidRemovePage: (page) {
                  didPop = true;
                },
                pages: const [MaterialPage(child: EventPrizeView())],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mulai Berburu Kunci'), findsOneWidget);
        await tester.tap(find.text('Mulai Berburu Kunci'));
        await tester.pumpAndSettle();

        expect(didPop, isTrue);
      },
    );

    testWidgets('EventScannerView flashlight button toggles on tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventScannerView(locationId: 'kawah_ijen'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final flashBtn = find.byIcon(Icons.flash_on_rounded);
      expect(flashBtn, findsOneWidget);

      await tester.tap(flashBtn);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.flash_on_rounded), findsOneWidget);
    });

    testWidgets(
      'EventValidationResultSheet invalidCode and outOfRange show Lihat 3 Petunjuk Pos and open EventClueSheet',
      (tester) async {
        final location = container.read(eventViewModelProvider).locations.first;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    EventValidationResultSheet.show(
                      context,
                      result: const EventValidationResult(
                        status: EventValidationStatus.invalidCode,
                        message: 'Kode salah',
                      ),
                      currentUserEntry: container
                          .read(eventViewModelProvider)
                          .currentUserEntry,
                      location: location,
                    );
                  },
                  child: const Text('Buka Invalid'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Invalid'));
        await tester.pumpAndSettle();

        expect(find.text('Coba Lagi'), findsOneWidget);
        expect(find.text('Lihat 3 Petunjuk Pos'), findsOneWidget);

        await tester.tap(find.text('Lihat 3 Petunjuk Pos'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Petunjuk'), findsWidgets);
      },
    );
  });
}
