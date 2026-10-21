import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/views/streak_view.dart';

void main() {
  final fixedNow = DateTime(2026, 10, 10, 12, 40);

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [streakClockProvider.overrideWithValue(() => fixedNow)],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<ProviderContainer> pumpLauncher(
    WidgetTester tester, {
    Size size = const Size(390, 2600),
  }) async {
    useViewport(tester, size);
    final container = createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const StreakView()),
                  ),
                  child: const Text('Buka Streak'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka Streak'));
    await tester.pumpAndSettle();
    return container;
  }

  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('renders key sections without overflow at ${width.toInt()}px', (
      tester,
    ) async {
      await pumpLauncher(tester, size: Size(width, 2600));

      expect(tester.takeException(), isNull);
      expect(find.text('Streak'), findsOneWidget);
      expect(find.text('Jaga apimu tetap menyala'), findsOneWidget);
      expect(find.text('Rekor 12 hari'), findsOneWidget);
      expect(find.text('hari streak!'), findsOneWidget);
      expect(find.text('Aktif sejak 5 Okt 2026'), findsOneWidget);
      expect(find.text('Minggu Ini'), findsOneWidget);
      expect(find.text('5 dari 7 hari'), findsOneWidget);
      expect(find.text('Sisa 11j 20m'), findsOneWidget);
      expect(find.text('Hari aktif bulan ini'), findsOneWidget);
      expect(find.text('Pelindung digunakan'), findsOneWidget);
      expect(find.text('Oktober 2026'), findsOneWidget);
      expect(find.text('Target 7 hari'), findsOneWidget);
      expect(find.text('Target Streak'), findsOneWidget);
      expect(find.text('Hari 5 dari 7'), findsOneWidget);
      expect(find.text('Lencana Api Kecil'), findsOneWidget);
      expect(find.text('Lencana Api Abadi'), findsOneWidget);
      expect(find.text('2 hari lagi untuk hadiah +100 XP'), findsOneWidget);
      expect(find.text('Selesaikan Misi Harian'), findsOneWidget);
      expect(find.text('Cari destinasi terdekat'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('streak-calendar-target-flag')),
        findsOneWidget,
      );
      expect(find.text('Klub Streak'), findsNothing);
    });
  }

  testWidgets('fits a short 360px phone screen without overflow', (
    tester,
  ) async {
    await pumpLauncher(tester, size: const Size(360, 740));
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Target Streak'), findsOneWidget);
  });

  testWidgets('month navigation changes the calendar month label', (
    tester,
  ) async {
    await pumpLauncher(tester);
    final label = find.byKey(const ValueKey('streak-calendar-month'));
    expect(tester.widget<Text>(label).data, 'Oktober 2026');

    await tester.tap(find.byKey(const ValueKey('streak-calendar-next')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(label).data, 'November 2026');
    expect(
      find.byKey(const ValueKey('streak-calendar-target-flag')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('streak-calendar-prev')));
    await tester.tap(find.byKey(const ValueKey('streak-calendar-prev')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(label).data, 'September 2026');
    expect(tester.takeException(), isNull);
  });

  testWidgets('share copies streak text and shows a snackbar', (tester) async {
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
    await tester.tap(find.byKey(const ValueKey('streak-share-button')));
    await tester.pumpAndSettle();

    expect(copied, 'Aku sudah menjaga streak 5 hari di Viaja! 🔥');
    expect(
      find.text('Teks streak disalin. Bagikan ke temanmu!'),
      findsOneWidget,
    );
  });

  testWidgets('Selesaikan Misi Harian switches to Hub Misi tab and pops', (
    tester,
  ) async {
    final container = await pumpLauncher(tester);

    await tester.tap(
      find.byKey(const ValueKey('streak-complete-mission-button')),
    );
    await tester.pumpAndSettle();

    expect(container.read(homeViewModelProvider).selectedNavIndex, 2);
    expect(find.byType(StreakView), findsNothing);
    expect(find.text('Buka Streak'), findsOneWidget);
  });

  testWidgets('Cari destinasi terdekat switches to Exploration tab and pops', (
    tester,
  ) async {
    final container = await pumpLauncher(tester);

    await tester.tap(
      find.byKey(const ValueKey('streak-find-destination-button')),
    );
    await tester.pumpAndSettle();

    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    expect(find.byType(StreakView), findsNothing);
  });

  testWidgets('back button closes the streak screen', (tester) async {
    await pumpLauncher(tester);
    await tester.tap(find.byKey(const ValueKey('streak-back-button')));
    await tester.pumpAndSettle();
    expect(find.byType(StreakView), findsNothing);
  });

  testWidgets('Home streak card reads streak data and opens StreakView', (
    tester,
  ) async {
    useViewport(tester, const Size(390, 2600));
    final container = createContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: HomeStreakWidget())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5 Hari Streak'), findsOneWidget);
    expect(find.text('+20 XP hari ini'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-streak-card')));
    await tester.pumpAndSettle();

    expect(find.byType(StreakView), findsOneWidget);
    expect(find.text('Jaga apimu tetap menyala'), findsOneWidget);
  });
}
