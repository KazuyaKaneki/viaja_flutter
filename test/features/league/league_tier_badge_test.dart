import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/league/data/repositories/league_repository.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/league/presentation/views/league_sheet.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_tier_badge.dart';

import 'fakes/crowded_league_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void setViewport(WidgetTester tester, double width, double height) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('LeagueTierBadge', () {
    for (final size in [46.0, 96.0]) {
      testWidgets('renders every tier in every state at ${size.toInt()}px', (
        tester,
      ) async {
        setViewport(tester, 900, 900);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final state in LeagueTierStatus.values)
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final kind in LeagueTierKind.values)
                              Padding(
                                padding: const EdgeInsets.all(6),
                                child: LeagueTierBadge(
                                  tier: kind,
                                  state: state,
                                  size: size,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        for (final kind in LeagueTierKind.values) {
          for (final state in LeagueTierStatus.values) {
            final badge = find.byKey(
              ValueKey('league-tier-${kind.name}-${state.name}'),
            );
            expect(badge, findsOneWidget);
            expect(tester.getSize(badge).width, size);
            expect(
              tester.getSize(badge).height,
              closeTo(size * LeagueTierBadge.heightRatio, 0.01),
            );
          }
          expect(
            find.byKey(ValueKey('league-tier-passed-${kind.name}')),
            findsOneWidget,
          );
          expect(
            find.byKey(ValueKey('league-tier-locked-${kind.name}')),
            findsOneWidget,
          );
        }
        expect(find.byIcon(Icons.check_rounded), findsNWidgets(5));
        expect(find.byIcon(Icons.lock_rounded), findsNWidgets(5));
      });
    }

    testWidgets('current state has no status marker and paints a glow', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: LeagueTierBadge(
                tier: LeagueTierKind.silver,
                state: LeagueTierStatus.current,
                size: 96,
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      final paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(LeagueTierBadge),
          matching: find.byType(CustomPaint),
        ),
      );
      final painter = paint.painter! as LeagueTierBadgePainter;
      expect(painter.state, LeagueTierStatus.current);
      expect(painter.showGlow, isTrue);
      expect(painter.kind, LeagueTierKind.silver);
    });

    test('each tier has its own glyph palette', () {
      final accents = LeagueTierKind.values
          .map((kind) => LeagueTierPalette.of(kind).plate)
          .toSet();
      expect(accents.length, LeagueTierKind.values.length);
    });

    testWidgets('league sheet hero shows all five badges with states', (
      tester,
    ) async {
      setViewport(tester, 390, 844);
      final container = ProviderContainer(
        overrides: [
          leagueClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 20, 0),
          ),
        ],
      );
      addTearDown(container.dispose);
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

      expect(
        find.byKey(const ValueKey('league-tier-bronze-passed')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('league-tier-silver-current')),
        findsOneWidget,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('league-tier-silver-current')))
            .width,
        96,
      );
      for (final kind in ['gold', 'emerald', 'diamond']) {
        expect(
          find.byKey(ValueKey('league-tier-$kind-locked')),
          findsOneWidget,
        );
      }
      expect(
        find.text('Zona naik ke Liga Emas · unggul 30 XP dari peringkat 8'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Hub Misi league card', () {
    Future<ProviderContainer> pumpHub(
      WidgetTester tester, {
      double width = 390,
      LeagueRepository? repository,
    }) async {
      setViewport(tester, width, 900);
      final container = ProviderContainer(
        overrides: [
          leagueClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 20, 0),
          ),
          if (repository != null)
            leagueRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: HubMisiView(showBackButton: false)),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('shows the current tier badge instead of the TIER tile', (
      tester,
    ) async {
      await pumpHub(tester);

      final badge = find.byKey(const ValueKey('hub-league-badge'));
      expect(badge, findsOneWidget);
      final widget = tester.widget<LeagueTierBadge>(badge);
      expect(widget.tier, LeagueTierKind.silver);
      expect(widget.state, LeagueTierStatus.current);
      expect(widget.showGlow, isFalse);
      expect(find.text('TIER'), findsNothing);

      await tester.tap(badge);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('league-sheet')), findsOneWidget);
    });

    testWidgets('shows XP gap to rank 7 when outside the Top 7', (
      tester,
    ) async {
      await pumpHub(tester, repository: const CrowdedLeagueRepository());

      expect(find.text('#8 dari 31 penjelajah'), findsOneWidget);
      expect(
        find.text('26 XP lagi ke peringkat 7 · reset 3 hari lagi'),
        findsOneWidget,
      );
      expect(find.textContaining('Liga Emas · reset'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('hub-league-card')));
      await tester.pumpAndSettle();
      expect(find.text('26 XP lagi ke peringkat 7'), findsOneWidget);
    });

    for (final width in [360.0, 430.0]) {
      testWidgets('league card has no overflow at ${width.toInt()}px', (
        tester,
      ) async {
        await pumpHub(tester, width: width);
        expect(tester.takeException(), isNull);
        expect(
          find.text(
            'Zona naik ke Liga Emas · unggul 30 XP dari peringkat 8 · reset 3 hari lagi',
          ),
          findsOneWidget,
        );
      });
    }
  });
}
