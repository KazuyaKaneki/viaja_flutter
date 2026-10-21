import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_leaderboard_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_manual_code_dialog.dart';

void main() {
  group('EventScannerView UI Tests', () {
    testWidgets(
      'renders EventScannerView layout, location card, and simulates QR scan',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: EventScannerView(locationId: 'kawah_ijen'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kawah Ijen'), findsOneWidget);
        expect(find.text('Kunci Tersedia'), findsOneWidget);
        expect(find.text('3 Clue'), findsOneWidget);
        expect(find.text('Kode Manual'), findsOneWidget);
        expect(find.text('Validasi QR Code Sekarang'), findsOneWidget);
        expect(
          find.text('Arahkan kamera ke stiker QR Code di lokasi'),
          findsOneWidget,
        );

        await tester.tap(find.text('Validasi QR Code Sekarang'));
        await tester.pumpAndSettle();

        expect(find.text('Kunci Berhasil Diperoleh!'), findsOneWidget);
        expect(find.text('Kunci 1 dari 3 diperoleh'), findsOneWidget);
        expect(find.text('Lihat Klasemen'), findsOneWidget);
        expect(find.text('Kembali ke Daftar Pos'), findsOneWidget);
      },
    );

    testWidgets(
      'opens EventManualCodeDialog and validates manual code OUTLOC',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: EventScannerView(locationId: 'kawah_ijen'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kode Manual'));
        await tester.pumpAndSettle();

        expect(find.byType(EventManualCodeDialog), findsOneWidget);
        expect(find.text('Input Kode Manual'), findsOneWidget);
        expect(find.text('Kode 6 Digit'), findsOneWidget);
        expect(find.text('0/6 Terisi'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'OUTLOC');
        await tester.pumpAndSettle();

        expect(find.text('6/6 Terisi'), findsOneWidget);

        await tester.tap(find.text('Verifikasi Kode'));
        await tester.pumpAndSettle();

        expect(find.text('Di Luar Radius Pos'), findsOneWidget);
        expect(find.text('Coba Lagi'), findsOneWidget);
      },
    );

    testWidgets(
      'renders EventScannerView on narrow 360dp width screen without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: EventScannerView(locationId: 'candi_borobudur'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Candi Borobudur'), findsOneWidget);
        expect(find.text('Validasi QR Code Sekarang'), findsOneWidget);
      },
    );

    testWidgets(
      'renders EventManualCodeDialog with keyboard insets without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: EventManualCodeDialog(locationName: 'Kawah Ijen'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Input Kode Manual'), findsOneWidget);
        expect(find.text('Verifikasi Kode'), findsOneWidget);
      },
    );

    testWidgets(
      'disables Verifikasi button when input has fewer than 6 characters and enables when complete',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: EventManualCodeDialog(locationName: 'Kawah Ijen'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final verifyButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Verifikasi Kode'),
        );
        expect(verifyButton.onPressed, isNull);

        await tester.enterText(find.byType(TextField), 'IJEN0');
        await tester.pumpAndSettle();

        expect(find.text('5/6 Terisi'), findsOneWidget);
        final buttonStillDisabled = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Verifikasi Kode'),
        );
        expect(buttonStillDisabled.onPressed, isNull);

        await tester.enterText(find.byType(TextField), 'IJEN01');
        await tester.pumpAndSettle();

        expect(find.text('6/6 Terisi'), findsOneWidget);
        final buttonNowEnabled = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Verifikasi Kode'),
        );
        expect(buttonNowEnabled.onPressed, isNotNull);
      },
    );

    testWidgets(
      'alreadyClaimed sheet displays Pos Sudah Diklaim and Kembali ke Daftar Pos closes sheet and scanner',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        container
            .read(eventViewModelProvider.notifier)
            .validateCode('kawah_ijen', 'IJEN01');

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const EventScannerView(locationId: 'kawah_ijen'),
                      ),
                    ),
                    child: const Text('Buka Scanner'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Scanner'));
        await tester.pumpAndSettle();

        expect(find.byType(EventScannerView), findsOneWidget);

        await tester.tap(find.text('Validasi QR Code Sekarang'));
        await tester.pumpAndSettle();

        expect(find.text('Pos Sudah Diklaim'), findsOneWidget);
        expect(find.text('Kembali ke Daftar Pos'), findsOneWidget);

        await tester.tap(find.text('Kembali ke Daftar Pos'));
        await tester.pumpAndSettle();

        expect(find.byType(EventScannerView), findsNothing);
        expect(find.text('Buka Scanner'), findsOneWidget);
      },
    );

    testWidgets(
      'success sheet Kembali ke Daftar Pos closes sheet and scanner returning to EventView',
      (WidgetTester tester) async {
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

        await tester.tap(find.text('Validasi QR Code Sekarang'));
        await tester.pumpAndSettle();

        expect(find.text('Lihat Klasemen'), findsOneWidget);
        expect(find.text('Kembali ke Daftar Pos'), findsOneWidget);

        await tester.tap(find.text('Kembali ke Daftar Pos'));
        await tester.pumpAndSettle();

        expect(find.byType(EventScannerView), findsNothing);
        expect(find.byType(EventView), findsOneWidget);
      },
    );

    testWidgets(
      'tapping Lihat Klasemen in success sheet replaces scanner and back returns to EventView',
      (WidgetTester tester) async {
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

        await tester.tap(find.text('Validasi QR Code Sekarang'));
        await tester.pumpAndSettle();

        expect(find.text('Lihat Klasemen'), findsOneWidget);

        await tester.tap(find.text('Lihat Klasemen'));
        await tester.pumpAndSettle();

        expect(find.byType(EventScannerView), findsNothing);
        expect(find.byType(EventLeaderboardView), findsOneWidget);
        expect(find.text('Klasemen'), findsWidgets);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(EventView), findsOneWidget);
        expect(find.byType(EventScannerView), findsNothing);
        expect(find.byType(EventLeaderboardView), findsNothing);
      },
    );
  });
}
