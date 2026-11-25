import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/auth/presentation/views/forgot_password_view.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_bottom_sheet.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_sheet_drag_region.dart';
import 'package:viaja_app/features/home/presentation/widgets/foto_dialog.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('ClippedSheetSurface & AppTheme.bottomSheetTheme', () {
    testWidgets(
      'AppTheme.lightTheme menetapkan clipBehavior Clip.antiAlias',
      (tester) async {
        late BottomSheetThemeData resolvedTheme;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (context) {
                resolvedTheme = Theme.of(context).bottomSheetTheme;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(resolvedTheme.clipBehavior, Clip.antiAlias);
      },
    );

    testWidgets(
      'ClippedSheetSurface menerapkan Clip.antiAlias tanpa menghapus boxShadow',
      (tester) async {
        const shadow = BoxShadow(
          color: Color(0x33000000),
          blurRadius: 12,
          offset: Offset(0, -4),
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ClippedSheetSurface(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [shadow],
                child: SizedBox(height: 100),
              ),
            ),
          ),
        );

        final container = tester.widget<Container>(
          find.descendant(
            of: find.byType(ClippedSheetSurface),
            matching: find.byType(Container),
          ),
        );
        expect(container.clipBehavior, Clip.antiAlias);
        final decoration = container.decoration! as BoxDecoration;
        expect(
          decoration.borderRadius,
          const BorderRadius.vertical(top: Radius.circular(32)),
        );
        expect(decoration.boxShadow, contains(shadow));
      },
    );
  });

  group('Layar Auth memakai ClippedSheetSurface & zona atas tetap', () {
    Future<void> verifyAuthScrollSheet({
      required WidgetTester tester,
      required Widget view,
      required Finder sampleTextFinder,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              viewInsets: EdgeInsets.only(bottom: 320),
            ),
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: view,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sheetFinder = find.byType(ClippedSheetSurface);
      expect(sheetFinder, findsOneWidget);

      final container = tester.widget<Container>(
        find
            .descendant(
              of: sheetFinder,
              matching: find.byType(Container),
            )
            .first,
      );
      expect(container.clipBehavior, Clip.antiAlias);

      final scrollFinder = find.descendant(
        of: sheetFinder,
        matching: find.byType(SingleChildScrollView),
      );
      expect(scrollFinder, findsOneWidget);

      final sheetTop = tester.getTopLeft(sheetFinder).dy;
      final scrollTop = tester.getTopLeft(scrollFinder).dy;
      expect(scrollTop - sheetTop, greaterThanOrEqualTo(24.0));

      // Scroll ke atas saat keyboard aktif dan pastikan viewport scroll tetap
      // berada di bawah zona aman 24px.
      await tester.drag(scrollFinder, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(scrollFinder).dy, equals(scrollTop));
      expect(sampleTextFinder, findsOneWidget);
    }

    testWidgets('LoginView memotong konten sheet & menjaga zona atas 24px', (
      tester,
    ) async {
      await verifyAuthScrollSheet(
        tester: tester,
        view: const LoginView(),
        sampleTextFinder: find.text(
          'Petualangan Anda berikutnya hanya sejauh satu kali masuk.',
        ),
      );
    });

    testWidgets('RegisterView memotong konten sheet & menjaga zona atas 24px', (
      tester,
    ) async {
      await verifyAuthScrollSheet(
        tester: tester,
        view: const RegisterView(),
        sampleTextFinder: find.text(
          'Bergabunglah dengan Viaja dan mulailah petualangan Anda.',
        ),
      );
    });

    testWidgets(
      'ForgotPasswordView memotong konten sheet & menjaga zona atas 24px',
      (tester) async {
        await verifyAuthScrollSheet(
          tester: tester,
          view: const ForgotPasswordView(),
          sampleTextFinder: find.text(
            'Masukan email anda untuk intruksi pemulihan akun.',
          ),
        );
      },
    );

    testWidgets('VerifyEmailView memakai ClippedSheetSurface', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const VerifyEmailView(email: 'penjelajah@viaja.id'),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(ClippedSheetSurface), findsOneWidget);
    });
  });

  group('DraggableScrollableSheet & Modal Sheet Transparan', () {
    testWidgets(
      'ExplorationBottomSheet memakai ClippedSheetSurface dan drag handle tetap di luar CustomScrollView',
      (tester) async {
        final destinations = List<ExplorationDestination>.generate(
          6,
          (i) => ExplorationDestination(
            id: 'dest-$i',
            name: 'Destinasi $i',
            category: ExplorationCategory.gunungAlam,
            latitude: -7.0 + i * 0.01,
            longitude: 110.4 + i * 0.01,
            rating: 4.8,
            reviewCount: 12,
            xpReward: 50,
            isOpen: true,
            openingHours: '08:00 - 17:00',
            ticketPrice: 'Gratis',
            address: 'Semarang',
            description: 'Deskripsi destinasi $i',
            distanceMeters: 1200.0 + i * 100,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: Stack(
                  children: [
                    ExplorationBottomSheet(
                      destinations: destinations,
                      initialChildSize: 0.55,
                      minChildSize: 0.2,
                      maxChildSize: 0.85,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ClippedSheetSurface), findsOneWidget);
        final handleFinder = find.byKey(
          const ValueKey('exploration-bottom-sheet-drag-handle'),
        );
        final dragRegionFinder = find.byKey(
          const ValueKey('exploration-bottom-sheet-drag-region'),
        );
        final scrollViewFinder = find.byType(CustomScrollView);

        expect(handleFinder, findsOneWidget);
        expect(dragRegionFinder, findsOneWidget);
        expect(
          find.descendant(of: dragRegionFinder, matching: handleFinder),
          findsOneWidget,
        );
        expect(
          find.descendant(of: scrollViewFinder, matching: handleFinder),
          findsNothing,
        );
        expect(
          find.byType(ExplorationSheetDragRegion),
          findsOneWidget,
        );
      },
    );

    testWidgets('FotoDialog memakai ClippedSheetSurface dengan Clip.antiAlias', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => FotoDialog.show(context),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      final surfaceFinder = find.byType(ClippedSheetSurface);
      expect(surfaceFinder, findsOneWidget);
      final container = tester.widget<Container>(
        find
            .descendant(of: surfaceFinder, matching: find.byType(Container))
            .first,
      );
      expect(container.clipBehavior, Clip.antiAlias);
    });
  });
}
