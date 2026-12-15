import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/discard_changes_guard.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildGuardedApp({
    required bool Function() hasChanges,
    String title = 'Buang isian?',
    String message = 'Isian yang belum dikirim akan hilang.',
  }) {
    return MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DiscardChangesGuard(
                      hasChanges: hasChanges,
                      title: title,
                      message: message,
                      child: Scaffold(
                        appBar: AppBar(
                          leading: BackButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        body: Builder(
                          builder: (innerContext) => Center(
                            child: TextButton(
                              onPressed: () =>
                                  Navigator.of(innerContext).maybePop(),
                              child: const Text('Batal'),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
              child: const Text('Buka Form'),
            ),
          ),
        ),
      ),
    );
  }

  group('DiscardChangesGuard', () {
    testWidgets('pops immediately without showing modal when hasChanges is false', (
      tester,
    ) async {
      await tester.pumpWidget(buildGuardedApp(hasChanges: () => false));
      await tester.tap(find.text('Buka Form'));
      await tester.pumpAndSettle();

      expect(find.text('Batal'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('discard-changes-sheet')), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Buka Form'), findsOneWidget);
    });

    testWidgets(
      'shows white modal bottom sheet (never AlertDialog) when hasChanges is true',
      (tester) async {
        await tester.pumpWidget(
          buildGuardedApp(
            hasChanges: () => true,
            title: 'Buang perubahan?',
            message: 'Perubahan yang belum disimpan akan hilang.',
          ),
        );
        await tester.tap(find.text('Buka Form'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(
          find.byKey(const ValueKey('discard-changes-sheet')),
          findsOneWidget,
        );
        expect(find.text('Buang perubahan?'), findsOneWidget);
        expect(
          find.text('Perubahan yang belum disimpan akan hilang.'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('discard-changes-continue')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('discard-changes-confirm')),
          findsOneWidget,
        );
        expect(find.text('Lanjut Mengisi'), findsOneWidget);
        expect(find.text('Buang'), findsOneWidget);

        final bottomSheet = tester.widget<BottomSheet>(
          find.byType(BottomSheet),
        );
        expect(bottomSheet.backgroundColor, AppColors.cardWhite);
      },
    );

    testWidgets('tapping Lanjut Mengisi closes modal and keeps form open', (
      tester,
    ) async {
      await tester.pumpWidget(buildGuardedApp(hasChanges: () => true));
      await tester.tap(find.text('Buka Form'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('discard-changes-continue')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('discard-changes-sheet')), findsNothing);
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Buka Form'), findsNothing);
    });

    testWidgets('tapping Buang closes modal and pops form page', (tester) async {
      await tester.pumpWidget(buildGuardedApp(hasChanges: () => true));
      await tester.tap(find.text('Buka Form'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('discard-changes-confirm')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('discard-changes-sheet')), findsNothing);
      expect(find.text('Buka Form'), findsOneWidget);
    });
  });
}
