import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/league/presentation/views/league_sheet.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ProviderContainer buildContainer() {
    final container = ProviderContainer(
      overrides: [
        leagueClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 22, 20, 0),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  void setViewport(WidgetTester tester, double width, double height) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpHubMisi(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HubMisiView(showBackButton: false)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openLeagueSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('hub-league-card')));
    await tester.pumpAndSettle();
  }

  testWidgets('Hub Misi league card reads league data and opens the sheet', (
    tester,
  ) async {
    setViewport(tester, 390, 844);
    final container = buildContainer();
    await pumpHubMisi(tester, container);

    expect(find.text('LIGA PERAK'), findsOneWidget);
    expect(find.text('#7 dari 30 penjelajah'), findsOneWidget);
    expect(find.text('naik 2 peringkat'), findsOneWidget);
    expect(
      find.text(
        'Zona naik ke Liga Emas · unggul 30 XP dari peringkat 8 · reset 3 hari lagi',
      ),
      findsOneWidget,
    );

    await openLeagueSheet(tester);

    expect(find.byKey(const ValueKey('league-sheet')), findsOneWidget);
    expect(find.text('Liga'), findsOneWidget);
    expect(find.text('Minggu ini'), findsOneWidget);
    expect(find.text('Liga Perak'), findsOneWidget);
    expect(find.text('Peringkat #7 dari 30'), findsOneWidget);
    expect(find.text('3 hari 4 jam'), findsOneWidget);
    expect(find.text('Nadira Putri'), findsOneWidget);
    expect(find.text('Dimas Arga'), findsOneWidget);
    expect(find.text('Maya Anindya'), findsOneWidget);
    expect(find.text('Kamu · ArkansasPP'), findsOneWidget);
    expect(find.text('Lv 14 Wanderer'), findsOneWidget);
    expect(find.text('Batas naik · Top 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back button closes the league sheet', (tester) async {
    setViewport(tester, 390, 844);
    final container = buildContainer();
    await pumpHubMisi(tester, container);
    await openLeagueSheet(tester);

    await tester.tap(find.byKey(const ValueKey('league-sheet-back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('league-sheet')), findsNothing);
  });

  testWidgets('adding weekly XP re-sorts the user rank in sheet and card', (
    tester,
  ) async {
    setViewport(tester, 390, 844);
    final container = buildContainer();
    await pumpHubMisi(tester, container);
    await openLeagueSheet(tester);

    Text rankOf(String id) => tester.widget<Text>(
          find.byKey(ValueKey('league-row-rank-$id')),
        );

    expect(rankOf('current-user').data, '7');
    expect(rankOf('salsa-kirana').data, '5');

    container.read(userProgressProvider.notifier).addXp(100);
    await tester.pumpAndSettle();

    expect(rankOf('current-user').data, '5');
    expect(rankOf('salsa-kirana').data, '6');
    expect(rankOf('raka-mahendra').data, '7');
    expect(find.text('Peringkat #5 dari 30'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('league-sheet-back')));
    await tester.pumpAndSettle();

    expect(find.text('#5 dari 30 penjelajah'), findsOneWidget);
    expect(find.text('naik 4 peringkat'), findsOneWidget);
    expect(find.text('980 XP minggu ini'), findsOneWidget);
  });

  testWidgets('info button opens league rules', (tester) async {
    setViewport(tester, 390, 844);
    final container = buildContainer();
    await pumpHubMisi(tester, container);
    await openLeagueSheet(tester);

    await tester.tap(find.byKey(const ValueKey('league-sheet-info')));
    await tester.pumpAndSettle();

    expect(find.text('Aturan Liga'), findsOneWidget);
    expect(find.text('Top 7 naik liga'), findsOneWidget);
    expect(find.text('5 terbawah turun liga'), findsOneWidget);
    expect(find.text('Reset setiap Senin 00:00'), findsOneWidget);
    expect(find.textContaining('misi, check-in'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('league-rules-close')));
    await tester.pumpAndSettle();
    expect(find.text('Aturan Liga'), findsNothing);
    expect(find.byKey(const ValueKey('league-sheet')), findsOneWidget);
  });

  testWidgets('tapping a standings row opens the participant summary', (
    tester,
  ) async {
    setViewport(tester, 390, 844);
    final container = buildContainer();
    await pumpHubMisi(tester, container);
    await openLeagueSheet(tester);

    await tester.tap(find.byKey(const ValueKey('league-row-bayu-pranata')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('league-participant-sheet')),
      findsOneWidget,
    );
    expect(find.text('Peringkat #4'), findsOneWidget);
    expect(find.text('1.040 XP minggu ini'), findsOneWidget);
  });

  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('league sheet renders without overflow at ${width.toInt()}px', (
      tester,
    ) async {
      setViewport(tester, width, 800);
      final container = buildContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => LeagueSheet.show(context),
                    child: const Text('buka'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('league-sheet')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.drag(
        find.byKey(const ValueKey('league-sheet-scroll')),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      expect(find.text('Citra Lestari'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
