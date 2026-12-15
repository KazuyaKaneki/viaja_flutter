import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';

void main() {
  group('AppMotion tokens', () {
    test('durations stay under 300ms for UI responsiveness and use custom curves', () {
      expect(AppMotion.pressDuration.inMilliseconds, inInclusiveRange(100, 160));
      expect(AppMotion.tabDuration.inMilliseconds, lessThanOrEqualTo(200));
      expect(AppMotion.pageDuration.inMilliseconds, lessThan(300));
      expect(AppMotion.pressScale, 0.97);
      expect(AppMotion.easeOut, const Cubic(0.23, 1.0, 0.32, 1.0));
      expect(AppMotion.easeInOut, const Cubic(0.77, 0.0, 0.175, 1.0));
      expect(AppMotion.easeDrawer, const Cubic(0.32, 0.72, 0.0, 1.0));
    });
  });

  group('ViajaPageTransitionsBuilder', () {
    testWidgets('uses slide, scale and fade transitions normally', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: ViajaPageTransitionsBuilder(),
                TargetPlatform.windows: ViajaPageTransitionsBuilder(),
              },
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(body: Text('Next Screen')),
                    ),
                  );
                },
                child: const Text('Go'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SlideTransition), findsWidgets);
      expect(find.byType(ScaleTransition), findsWidgets);
      expect(find.byType(FadeTransition), findsWidgets);

      await tester.pumpAndSettle();
      expect(find.text('Next Screen'), findsOneWidget);
    });

    testWidgets('uses fade-only transition when disableAnimations is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: ThemeData(
              useMaterial3: true,
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android: ViajaPageTransitionsBuilder(),
                  TargetPlatform.windows: ViajaPageTransitionsBuilder(),
                },
              ),
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const Scaffold(body: Text('Quiet Screen')),
                      ),
                    );
                  },
                  child: const Text('Go'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      expect(
        find.descendant(
          of: find.byType(MaterialApp),
          matching: find.byType(SlideTransition),
        ),
        findsNothing,
      );
      expect(find.byType(FadeTransition), findsWidgets);
    });

    testWidgets('fullscreenDialog rises vertically with drawer curve', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: ViajaPageTransitionsBuilder(),
                TargetPlatform.windows: ViajaPageTransitionsBuilder(),
              },
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      fullscreenDialog: true,
                      builder: (_) => const Scaffold(body: Text('Modal Page')),
                    ),
                  );
                },
                child: const Text('Open Modal'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Modal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      final slides = tester.widgetList<SlideTransition>(
        find.byType(SlideTransition),
      );
      final hasVerticalSlide = slides.any(
        (s) => s.position.value.dy > 0 && s.position.value.dx == 0,
      );
      expect(hasVerticalSlide, isTrue);

      await tester.pumpAndSettle();
      expect(find.text('Modal Page'), findsOneWidget);
    });
  });

  group('AppPressable', () {
    testWidgets('scales down to 0.97 on pointer down, resets on up, and taps', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppPressable(
                child: InkWell(
                  onTap: () => taps++,
                  child: const SizedBox(
                    width: 120,
                    height: 48,
                    child: Center(child: Text('Tekan')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tekan')),
      );
      await tester.pump();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        AppMotion.pressScale,
      );

      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1.0,
      );
      expect(taps, 1);
    });

    testWidgets('cancels press state when dragged past 8px', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppPressable(
                child: InkWell(
                  onTap: () {},
                  child: const SizedBox(
                    width: 120,
                    height: 48,
                    child: Center(child: Text('Geser')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final start = tester.getCenter(find.text('Geser'));
      final gesture = await tester.startGesture(start);
      await tester.pump();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        AppMotion.pressScale,
      );

      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1.0,
      );
      await gesture.up();
    });

    testWidgets('keeps scale 1.0 when disableAnimations is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: AppPressable(
                  child: InkWell(
                    onTap: () {},
                    child: const SizedBox(
                      width: 120,
                      height: 48,
                      child: Center(child: Text('Diam')),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Diam')),
      );
      await tester.pump();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1.0,
      );
      await gesture.up();
    });
  });

  group('AppTheme button press physics', () {
    testWidgets('Material buttons use viajaButtonPressBuilder from AppTheme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Column(
              children: [
                ElevatedButton(onPressed: () {}, child: const Text('Elevated')),
                FilledButton(onPressed: () {}, child: const Text('Filled')),
                OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                TextButton(onPressed: () {}, child: const Text('Text')),
                IconButton(onPressed: () {}, icon: const Icon(Icons.star)),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(AnimatedScale), findsNWidgets(5));

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Filled')),
      );
      await tester.pump();

      final scales = tester
          .widgetList<AnimatedScale>(find.byType(AnimatedScale))
          .map((w) => w.scale)
          .toList();
      expect(scales.where((s) => s == AppMotion.pressScale).length, 1);

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
