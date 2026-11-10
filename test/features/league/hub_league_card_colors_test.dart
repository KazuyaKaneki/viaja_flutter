import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/hub_misi_hero_cards.dart';
import 'package:viaja_app/features/league/domain/models/league_state.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/league/presentation/view_models/league_view_model.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_card_palette.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

const _names = {
  LeagueTierKind.bronze: 'Perunggu',
  LeagueTierKind.silver: 'Perak',
  LeagueTierKind.gold: 'Emas',
  LeagueTierKind.emerald: 'Zamrud',
  LeagueTierKind.diamond: 'Berlian',
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// The default league with [current] as the user's tier.
  LeagueState leagueIn(LeagueState base, LeagueTierKind current) {
    final order = LeagueTierKind.values;
    return LeagueState(
      tiers: [
        for (final kind in order)
          LeagueTier(
            kind: kind,
            name: _names[kind]!,
            status: kind == current
                ? LeagueTierStatus.current
                : kind.index < current.index
                ? LeagueTierStatus.passed
                : LeagueTierStatus.locked,
          ),
      ],
      standings: base.standings,
      promotionCutoff: base.promotionCutoff,
      demotionCount: base.demotionCount,
      previousRank: base.previousRank,
      promotionTargetXp: base.promotionTargetXp,
      leaderboardLimit: base.leaderboardLimit,
      timeLeft: base.timeLeft,
    );
  }

  for (final kind in LeagueTierKind.values) {
    testWidgets('the league card header follows the ${kind.name} league', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          leagueClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 20),
          ),
        ],
      );
      addTearDown(container.dispose);
      final base = container.read(leagueViewModelProvider);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HubLeagueHeroCard(
                userProgress: container.read(userProgressProvider),
                league: leagueIn(base, kind),
                streak: container.read(streakViewModelProvider),
                avatarPath: 'assets/images/avatar_default.png',
                rankDeltaLabel: 'naik',
                onTap: () {},
                onStreakTap: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final palette = LeagueCardPalette.of(kind);
      final headers = tester
          .widgetList<Container>(find.byType(Container))
          .where((box) {
            final decoration = box.decoration;
            return decoration is BoxDecoration &&
                decoration.gradient == palette.headerGradient;
          });
      expect(headers, hasLength(1));
      expect(find.text('LIGA ${_names[kind]!.toUpperCase()}'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
