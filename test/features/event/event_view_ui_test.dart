import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/presentation/views/event_expedition_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';

void main() {
  group('EventView UI Tests', () {
    testWidgets(
      'renders EventView Carousel mode by default and toggles to List mode',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('JEJAK NUSANTARA · BABAK 01'), findsOneWidget);
        expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
        expect(find.text('GESER UNTUK JELAJAH'), findsOneWidget);
        expect(find.text('SCAN CODE'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Klasemen'), findsOneWidget);
        expect(find.text('Peringkat 18'), findsOneWidget);
        expect(find.text('0 Kunci · 0/3 Titik Babak 01'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.view_carousel_rounded));
        await tester.pumpAndSettle();

        expect(find.text('GESER UNTUK JELAJAH'), findsOneWidget);
      },
    );

    testWidgets('opens EventClueSheet when Clue button is tapped', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: EventView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('3 Clue'), findsWidgets);

      await tester.tap(find.text('3 Clue').first);
      await tester.pumpAndSettle();

      expect(find.text('PETUNJUK KODE RAHASIA'), findsOneWidget);
      expect(find.text('Titik Acuan Landmark'), findsOneWidget);
      expect(find.text('Posisi QR Fisik'), findsOneWidget);
      expect(find.text('Waktu Terbaik'), findsOneWidget);
    });

    testWidgets(
      'renders EventView on narrow 360dp width screen without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Berburu Cahaya Timur'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Klasemen'), findsOneWidget);
      },
    );

    testWidgets(
      'openEventView navigates from HomeEventBannerWidget to EventView',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => HomeEventBannerWidget(
                    onAction: () => openEventView(context),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lanjutkan Event'), findsOneWidget);

        await tester.tap(find.text('Lanjutkan Event'));
        await tester.pumpAndSettle();

        expect(find.byType(EventExpeditionView), findsOneWidget);
        expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
        expect(find.text('Rute Kode Rahasia'), findsOneWidget);
      },
    );

    testWidgets('tapping SCAN on EventView opens EventScannerView', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: EventView())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('SCAN CODE'));
      await tester.pumpAndSettle();

      expect(find.byType(EventScannerView), findsOneWidget);
      expect(find.text('Validasi QR Code Sekarang'), findsOneWidget);
      expect(find.text('Kode Manual'), findsOneWidget);
    });
  });
}
