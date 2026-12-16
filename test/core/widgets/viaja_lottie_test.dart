import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';

void main() {
  testWidgets('all bundled Lottie JSON assets load and decode cleanly', (
    tester,
  ) async {
    for (final path in ViajaLottieAssets.all) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: '$path is empty');
      final composition = await LottieComposition.fromBytes(
        data.buffer.asUint8List(),
      );
      expect(
        composition.duration,
        greaterThan(Duration.zero),
        reason: '$path has zero duration',
      );
    }
  });

  testWidgets('ViajaLottie invokes onCompleted for one-shot playback', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ViajaLottie(
            asset: ViajaLottieAssets.successCheck,
            width: 80,
            height: 80,
            repeat: false,
            onCompleted: () => completed = true,
            fallback: const Icon(Icons.check),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Lottie), findsOneWidget);
    expect(completed, isTrue);
  });

  testWidgets('ViajaLottie renders static fallback when reduced motion is on', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: ViajaLottie(
              asset: ViajaLottieAssets.loadingPaperplane,
              width: 80,
              height: 80,
              fallback: Icon(Icons.airplanemode_active, key: Key('static-icon')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('static-icon')), findsOneWidget);
    expect(find.byType(Lottie), findsNothing);
  });

  testWidgets('ViajaLottie errorBuilder renders fallback on invalid asset', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ViajaLottie(
            asset: 'assets/animations/nonexistent.json',
            width: 80,
            height: 80,
            fallback: Icon(Icons.broken_image, key: Key('error-fallback')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('error-fallback')), findsOneWidget);
  });

  testWidgets('ViajaLottieStateView supports Light and Dark modes with action', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: ViajaLottieStateView(
            asset: ViajaLottieAssets.connectionError,
            title: 'Koneksi Terputus',
            message: 'Periksa internet Anda lalu coba lagi.',
            actionLabel: 'Coba Lagi',
            onAction: () => retried = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Koneksi Terputus'), findsOneWidget);
    await tester.tap(find.text('Coba Lagi'));
    expect(retried, isTrue);
  });
}
