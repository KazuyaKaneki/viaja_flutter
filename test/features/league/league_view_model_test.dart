import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/league/data/repositories/league_repository.dart';
import 'package:viaja_app/features/league/domain/utils/league_week_calculator.dart';
import 'package:viaja_app/features/league/presentation/providers/league_clock_provider.dart';
import 'package:viaja_app/features/league/presentation/view_models/league_view_model.dart';

import 'fakes/crowded_league_repository.dart';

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

  test('initial standings place user at rank 7 of 30 in Liga Perak', () {
    final container = buildContainer();
    final state = container.read(leagueViewModelProvider);

    expect(state.totalParticipants, 30);
    expect(state.currentTier.displayName, 'Liga Perak');
    expect(state.nextTier?.displayName, 'Liga Emas');
    expect(state.currentRank, 7);
    expect(state.rankDelta, 2);
    expect(state.promotionCutoff, 7);
    expect(state.isInPromotionZone, isTrue);
    expect(state.demotionStartRank, 26);
    expect(state.podium.map((s) => s.participant.name).toList(), [
      'Nadira Putri',
      'Dimas Arga',
      'Maya Anindya',
    ]);
    expect(state.leaderboardRows.map((s) => s.rank).toList(), [
      4,
      5,
      6,
      7,
      8,
      9,
      10,
    ]);
    expect(state.currentUserStanding.participant.name, 'ArkansasPP');
    expect(state.currentUserStanding.participant.levelLabel, 'Lv 14 Wanderer');
    expect(state.xpToNextLeague, 320);
    expect(state.formattedTimeLeft, '3 hari 4 jam');
  });

  test('earning weekly XP re-sorts standings live', () {
    final container = buildContainer();
    container.read(userProgressProvider.notifier).addXp(100);

    final state = container.read(leagueViewModelProvider);
    expect(state.currentRank, 5);
    expect(state.rankDelta, 4);
    expect(state.leaderboardRows[1].isCurrentUser, isTrue);
    expect(state.leaderboardRows[3].participant.name, 'Raka Mahendra');
    expect(state.xpToNextLeague, 220);

    container.read(userProgressProvider.notifier).addXp(600);
    final top = container.read(leagueViewModelProvider);
    expect(top.currentRank, 1);
    expect(top.podium.first.isCurrentUser, isTrue);
    expect(top.isPromotionTargetReached, isTrue);
  });

  test('ties keep rivals ahead of the current user', () {
    final container = buildContainer();
    container.read(userProgressProvider.notifier).addXp(25);
    expect(container.read(leagueViewModelProvider).currentRank, 7);
  });

  group('gap to promotion rank 7', () {
    test('inside the Top 7 shows the promotion zone and lead over rank 8', () {
      final container = buildContainer();
      final state = container.read(leagueViewModelProvider);

      expect(state.isInPromotionZone, isTrue);
      expect(state.xpGapToPromotion, 0);
      expect(state.promotionLeadXp, 30);
      expect(
        state.promotionGapLabel,
        'Zona naik ke Liga Emas · unggul 30 XP dari peringkat 8',
      );
      expect(
        state.promotionStatusLine,
        'Zona naik ke Liga Emas · unggul 30 XP dari peringkat 8 · reset 3 hari lagi',
      );
      expect(state.promotionZoneProgressRatio, 1);
    });

    test('lead updates when weekly XP grows', () {
      final container = buildContainer();
      container.read(userProgressProvider.notifier).addXp(25);
      final state = container.read(leagueViewModelProvider);
      expect(state.currentRank, 7);
      expect(state.promotionLeadXp, 55);
    });

    test('outside the Top 7 shows XP needed to pass rank 7', () {
      final container = ProviderContainer(
        overrides: [
          leagueClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 20, 0),
          ),
          leagueRepositoryProvider.overrideWithValue(
            const CrowdedLeagueRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final state = container.read(leagueViewModelProvider);

      expect(state.currentRank, 8);
      expect(state.isInPromotionZone, isFalse);
      expect(state.promotionThresholdXp, 905);
      expect(state.xpGapToPromotion, 26);
      expect(state.promotionLeadXp, isNull);
      expect(state.promotionGapLabel, '26 XP lagi ke peringkat 7');
      expect(
        state.promotionStatusLine,
        '26 XP lagi ke peringkat 7 · reset 3 hari lagi',
      );
      expect(state.promotionZoneProgressRatio, closeTo(880 / 906, 1e-9));

      container.read(userProgressProvider.notifier).addXp(26);
      final promoted = container.read(leagueViewModelProvider);
      expect(promoted.currentRank, 7);
      expect(promoted.isInPromotionZone, isTrue);
      expect(promoted.promotionLeadXp, 1);
    });

    test('tie with rank 7 still needs one more XP', () {
      final container = ProviderContainer(
        overrides: [
          leagueClockProvider.overrideWithValue(
            () => DateTime(2026, 10, 22, 20, 0),
          ),
          leagueRepositoryProvider.overrideWithValue(
            const CrowdedLeagueRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(userProgressProvider.notifier).addXp(25);
      final state = container.read(leagueViewModelProvider);
      expect(state.currentRank, 8);
      expect(state.promotionGapLabel, '1 XP lagi ke peringkat 7');
    });
  });

  group('LeagueWeekCalculator', () {
    test('counts down to next Monday 00:00', () {
      expect(
        LeagueWeekCalculator.nextReset(DateTime(2026, 10, 21, 9, 30)),
        DateTime(2026, 10, 26),
      );
      expect(
        LeagueWeekCalculator.nextReset(DateTime(2026, 10, 26, 0, 0)),
        DateTime(2026, 11, 2),
      );
      expect(
        LeagueWeekCalculator.nextReset(DateTime(2026, 11, 1, 23, 0)),
        DateTime(2026, 11, 2),
      );
    });

    test('formats remaining time in Indonesian', () {
      expect(
        LeagueWeekCalculator.formatTimeLeft(
          const Duration(days: 3, hours: 4, minutes: 20),
        ),
        '3 hari 4 jam',
      );
      expect(
        LeagueWeekCalculator.formatTimeLeft(
          const Duration(hours: 5, minutes: 12),
        ),
        '5 jam 12 menit',
      );
      expect(
        LeagueWeekCalculator.formatTimeLeft(const Duration(minutes: 9)),
        '9 menit',
      );
      expect(
        LeagueWeekCalculator.formatResetShort(
          const Duration(days: 3, hours: 4),
        ),
        '3 hari lagi',
      );
    });
  });
}
