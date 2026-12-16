import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/league/domain/models/league_standing.dart';
import 'package:viaja_app/features/league/domain/models/league_state.dart';
import 'package:viaja_app/features/league/presentation/view_models/league_view_model.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_hero_section.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_leaderboard_card.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_participant_sheet.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_podium.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_rules_sheet.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_sheet_header.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class LeagueSheet extends ConsumerStatefulWidget {
  const LeagueSheet({super.key});

  static const double topOffset = 24;
  static const double topRadius = 28;

  static Future<void> show(BuildContext context) {
    return showViajaBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      enforceEdgePadding: false,
      constraints: ResponsiveLayout.sheetConstraints(context, maxWidth: 680),
      backgroundColor: AppColors.transparent,
      elevation: 0,
      barrierColor: AppColors.leagueSheetBarrier,
      builder: (_) => LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight - topOffset;
          return SizedBox(
            height: height < 0 ? 0 : height,
            child: const LeagueSheet(),
          );
        },
      ),
    );
  }

  @override
  ConsumerState<LeagueSheet> createState() => _LeagueSheetState();
}

class _LeagueSheetState extends ConsumerState<LeagueSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(leagueViewModelProvider.notifier).refreshTimeLeft();
    });
  }

  void _openParticipant(LeagueState state, LeagueStanding standing) {
    LeagueParticipantSheet.show(
      context,
      standing: standing,
      leagueName: state.currentTier.displayName,
      promotionCutoff: state.promotionCutoff,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leagueViewModelProvider);

    return Container(
      key: const ValueKey('league-sheet'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? context.pageBg
            : AppColors.leagueSheetBackground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(LeagueSheet.topRadius),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.leagueSheetShadow,
            blurRadius: 32,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        children: [
          LeagueSheetHeader(
            onBack: () => AppNav.maybePop(context),
            onInfo: () => LeagueRulesSheet.show(context, state),
          ),
          Expanded(
            child: ListView(
              key: const ValueKey('league-sheet-scroll'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              children: [
                LeagueHeroSection(state: state),
                const SizedBox(height: 20),
                LeaguePodium(
                  podium: state.podium,
                  onTap: (standing) => _openParticipant(state, standing),
                ),
                // With three players or fewer the podium already lists all.
                if (state.leaderboardRows.isNotEmpty)
                  LeagueLeaderboardCard(
                    rows: state.leaderboardRows,
                    promotionCutoff: state.promotionCutoff,
                    onTap: (standing) => _openParticipant(state, standing),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
