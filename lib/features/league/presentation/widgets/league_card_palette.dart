import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/league/domain/models/league_tier.dart';

/// Colours of a league tier for cards that follow the user's current league.
class LeagueCardPalette {
  final LinearGradient headerGradient;
  final Color border;

  /// Text on the tier gradient and tier name labels.
  final Color text;

  const LeagueCardPalette({
    required this.headerGradient,
    required this.border,
    required this.text,
  });

  static const LeagueCardPalette bronze = LeagueCardPalette(
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.leagueBronzeStart, AppColors.leagueBronzeEnd],
    ),
    border: AppColors.leagueBronzeBorder,
    text: AppColors.leagueBronzeText,
  );

  static const LeagueCardPalette silver = LeagueCardPalette(
    headerGradient: AppColors.leagueSilverGradient,
    border: AppColors.leagueSilverBorder,
    text: AppColors.leagueSilverText,
  );

  static const LeagueCardPalette gold = LeagueCardPalette(
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.leagueGoldStart, AppColors.leagueGoldEnd],
    ),
    border: AppColors.leagueGoldBorder,
    text: AppColors.leagueGoldText,
  );

  static const LeagueCardPalette emerald = LeagueCardPalette(
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.leagueEmeraldLight, AppColors.leagueEmeraldMid],
    ),
    border: AppColors.leagueEmeraldMid,
    text: AppColors.leagueEmeraldLock,
  );

  static const LeagueCardPalette diamond = LeagueCardPalette(
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.leagueDiamondLight, AppColors.leagueDiamondMid],
    ),
    border: AppColors.leagueDiamondMid,
    text: AppColors.leagueDiamondLock,
  );

  static LeagueCardPalette of(LeagueTierKind kind) => switch (kind) {
    LeagueTierKind.bronze => bronze,
    LeagueTierKind.silver => silver,
    LeagueTierKind.gold => gold,
    LeagueTierKind.emerald => emerald,
    LeagueTierKind.diamond => diamond,
  };
}
