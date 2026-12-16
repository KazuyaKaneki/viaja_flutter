import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/features/streak/presentation/widgets/animated_streak_flame.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/core/widgets/dashed_border_container.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/league/domain/models/league_state.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_tier_badge.dart';
import 'package:viaja_app/features/league/presentation/widgets/league_card_palette.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';

class HubLeagueHeroCard extends StatelessWidget {
  final UserProgress userProgress;
  final LeagueState league;
  final StreakState streak;
  final String avatarPath;
  final String rankDeltaLabel;
  final VoidCallback onTap;
  final VoidCallback onStreakTap;

  const HubLeagueHeroCard({
    super.key,
    required this.userProgress,
    required this.league,
    required this.streak,
    required this.avatarPath,
    required this.rankDeltaLabel,
    required this.onTap,
    required this.onStreakTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final palette = LeagueCardPalette.of(league.currentTier.kind);
    final rankDelta = league.rankDelta;
    final deltaColor = rankDelta < 0
        ? (isDark ? const Color(0xFFFB923C) : AppColors.streakOrangeText)
        : rankDelta == 0
        ? context.textMuted
        : (isDark ? const Color(0xFF4ADE80) : AppColors.successGreenText);
    final deltaBg = rankDelta < 0
        ? (isDark
              ? AppColors.streakOrange.withValues(alpha: 0.18)
              : AppColors.streakOrangePastel)
        : rankDelta == 0
        ? context.dividerColor
        : (isDark
              ? AppColors.successGreen.withValues(alpha: 0.16)
              : AppColors.successGreenPastel);
    final deltaIcon = rankDelta < 0
        ? Icons.trending_down_rounded
        : rankDelta == 0
        ? Icons.trending_flat_rounded
        : Icons.trending_up_rounded;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Material(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: const ValueKey('hub-league-card'),
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? context.borderColor : palette.border,
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.slateTextMedium.withValues(alpha: 0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  decoration: BoxDecoration(
                    gradient: isDark
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [context.subtleBg, context.elevatedBg],
                          )
                        : palette.headerGradient,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(23),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: isDark
                                ? context.borderLight
                                : AppColors.cardWhite,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: AppPathImage(
                            path: avatarPath,
                            fallback: Image.asset(
                              AvatarPaths.neutral,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              league.currentUserStanding.participant.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? context.textPrimary
                                    : palette.text,
                              ),
                            ),
                            Text(
                              'Level ${userProgress.level} Wanderer · ${userProgress.formattedXpSummary}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: isDark
                            ? AppColors.streakOrange.withValues(alpha: 0.18)
                            : AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          key: const ValueKey('hub-streak-pill'),
                          onTap: onStreakTap,
                          borderRadius: BorderRadius.circular(999),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 16,
                                  color: AppColors.streakOrange,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${streak.currentStreak} hari streak',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFFFB923C)
                                        : AppColors.streakOrangeText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          LeagueTierBadge.fromTier(
                            league.currentTier,
                            key: const ValueKey('hub-league-badge'),
                            size: 64,
                            showGlow: false,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  league.currentTier.displayName.toUpperCase(),
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    letterSpacing: 1.4,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? context.brandColor
                                        : palette.text,
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '#${league.currentRank}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 32,
                                        height: 1.1,
                                        fontWeight: FontWeight.w800,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 5,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: deltaBg,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                deltaIcon,
                                                size: 14,
                                                color: deltaColor,
                                              ),
                                              const SizedBox(width: 3),
                                              Flexible(
                                                child: Text(
                                                  rankDeltaLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: deltaColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '#${league.currentRank} dari ${league.totalParticipants} penjelajah',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: context.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _LeagueLadder(league: league),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.rewardAmberDark.withValues(
                                        alpha: 0.18,
                                      )
                                    : AppColors.rewardAmberPastel,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.bolt_rounded,
                                    size: 14,
                                    color: isDark
                                        ? AppColors.rewardAmber
                                        : AppColors.rewardAmberDark,
                                  ),
                                  const SizedBox(width: 2),
                                  Flexible(
                                    child: Text(
                                      '${AppNumberFormatter.formatThousands(league.userWeeklyXp)} XP minggu ini',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.rewardAmber
                                            : AppColors.rewardAmberText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Lihat klasemen',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: context.brandColor,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: context.brandColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        league.promotionStatusLine,
                        key: const ValueKey('hub-league-gap'),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          height: 1.4,
                          fontWeight: league.isInPromotionZone
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: league.isInPromotionZone
                              ? (isDark
                                    ? const Color(0xFF4ADE80)
                                    : AppColors.successGreenText)
                              : context.textSecondary,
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
  }
}

class _LeagueLadder extends StatelessWidget {
  final LeagueState league;

  const _LeagueLadder({required this.league});

  @override
  Widget build(BuildContext context) {
    final total = league.totalParticipants;
    if (total <= 1) return const SizedBox.shrink();
    final promotion = league.hasPromotionZone
        ? league.promotionCutoff.clamp(0, total)
        : 0;
    final demotionStart = league.hasDemotionZone
        ? league.demotionStartRank.clamp(promotion + 1, total + 1)
        : total + 1;
    final safe = (demotionStart - 1 - promotion).clamp(0, total);
    final demotion = (total - demotionStart + 1).clamp(0, total);
    final position = (league.currentRank - 1) / (total - 1);

    return Semantics(
      label: promotion > 0
          ? 'Peringkat ${league.currentRank} dari $total, zona naik sampai peringkat $promotion'
          : 'Peringkat ${league.currentRank} dari $total',
      child: Column(
        key: const ValueKey('hub-league-ladder'),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              const markerSize = 22.0;
              final left = (width - markerSize) * position;
              return SizedBox(
                height: 30,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 11,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Row(
                          children: [
                            if (promotion > 0)
                              Expanded(
                                flex: promotion,
                                child: Container(
                                  height: 8,
                                  color: AppColors.successGreen,
                                ),
                              ),
                            if (safe > 0)
                              Expanded(
                                flex: safe,
                                child: Container(
                                  height: 8,
                                  color: context.borderColor,
                                ),
                              ),
                            if (demotion > 0)
                              Expanded(
                                flex: demotion,
                                child: Container(
                                  height: 8,
                                  color: AppColors.streakOrange,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: left,
                      top: 4,
                      child: Container(
                        width: markerSize,
                        height: markerSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.brandBlue,
                          border: Border.all(
                            color: context.cardBg,
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadowMedium,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 11,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: promotion > 0
                    ? _LadderLabel(
                        color: context.isDarkMode
                            ? const Color(0xFF4ADE80)
                            : AppColors.successGreenText,
                        label: 'Zona naik 1–$promotion',
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LadderLabel(
                  color: demotionStart <= total
                      ? (context.isDarkMode
                            ? const Color(0xFFFB923C)
                            : AppColors.streakOrangeText)
                      : context.textMuted,
                  label: demotionStart <= total
                      ? 'Zona turun $demotionStart–$total'
                      : 'Tidak ada zona turun',
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LadderLabel extends StatelessWidget {
  final Color color;
  final String label;
  final bool alignEnd;

  const _LadderLabel({
    required this.color,
    required this.label,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: alignEnd ? TextAlign.end : TextAlign.start,
      style: GoogleFonts.poppins(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}

class HubWeeklyStatCards extends StatelessWidget {
  final JourneyState journey;
  final StreakState streak;
  final VoidCallback onJourneyTap;
  final VoidCallback onStreakTap;
  final Axis axis;

  const HubWeeklyStatCards({
    super.key,
    required this.journey,
    required this.streak,
    required this.onJourneyTap,
    required this.onStreakTap,
    this.axis = Axis.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final journeyCard = _HubHeroStatCard(
      key: const ValueKey('hub-journey-card'),
      iconWidget: Icon(
        Icons.hiking_rounded,
        size: 16,
        color: isDark ? context.brandColor : AppColors.streakPrimaryBlue,
      ),
      title: 'Jarak Tempuh',
      titleColor: isDark ? context.brandColor : AppColors.coastalNavy,
      value: journey.totalKmLabel,
      valueColor: isDark ? context.textPrimary : AppColors.coastalNavy,
      caption: journey.weeklyGainLabel,
      captionColor: isDark
          ? const Color(0xFF38BDF8)
          : AppColors.coastalTealText,
      gradientColors: isDark
          ? [const Color(0xFF0E2A47), const Color(0xFF112138), context.cardBg]
          : const [
              AppColors.coastalSkyLight,
              AppColors.coastalSkySoft,
              AppColors.cardWhite,
            ],
      gradientStops: const [0.0, 0.45, 1.0],
      borderColor: isDark
          ? const Color(0xFF1E3A5F)
          : AppColors.coastalSkyStrongBorder,
      shadowColor: AppColors.streakPrimaryBlue,
      chevronColor: isDark ? context.brandColor : AppColors.streakPrimaryBlue,
      onTap: onJourneyTap,
      visual: _WeeklyBars(days: journey.weekDays),
    );
    final isZeroStreak = streak.currentStreak == 0;
    final streakCard = _HubHeroStatCard(
      key: const ValueKey('hub-streak-card'),
      iconWidget: AnimatedStreakFlame(isActive: !isZeroStreak, size: 22),
      title: 'Streak',
      titleColor: isZeroStreak
          ? context.textMuted
          : (isDark ? const Color(0xFFFB923C) : AppColors.statPeachText),
      value: '${streak.currentStreak} hari',
      valueColor: context.textPrimary,
      caption: 'Rekor ${streak.recordStreak} hari',
      captionColor: isZeroStreak
          ? context.textMuted
          : (isDark ? const Color(0xFFFDBA74) : AppColors.statPeachText),
      gradientColors: isZeroStreak
          ? (isDark
                ? [context.subtleBg, context.cardBg, context.cardBg]
                : const [
                    Color(0xFFF8FAFC),
                    Color(0xFFF1F5F9),
                    AppColors.cardWhite,
                  ])
          : (isDark
                ? [
                    const Color(0xFF2E1A0F),
                    const Color(0xFF211815),
                    context.cardBg,
                  ]
                : const [
                    AppColors.sunriseCream,
                    AppColors.streakOrangePastel,
                    AppColors.cardWhite,
                  ]),
      gradientStops: const [0.0, 0.4, 1.0],
      borderColor: isZeroStreak
          ? context.borderColor
          : (isDark ? const Color(0xFF5C2D14) : AppColors.streakFlameLight),
      shadowColor: isZeroStreak
          ? AppColors.slateTextMuted
          : AppColors.streakOrangeDark,
      chevronColor: isZeroStreak
          ? context.textMuted
          : (isDark ? const Color(0xFFFB923C) : AppColors.streakOrangeDark),
      onTap: onStreakTap,
      visual: _StreakWeekDots(days: streak.weekDays, today: streak.today),
    );

    final hPadding = ResponsiveLayout.horizontalPadding(context);

    if (axis == Axis.vertical) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 6),
        child: Column(
          children: [
            SizedBox(height: 170, child: journeyCard),
            const SizedBox(height: 12),
            SizedBox(height: 170, child: streakCard),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 6),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: journeyCard),
            const SizedBox(width: 12),
            Expanded(child: streakCard),
          ],
        ),
      ),
    );
  }
}

class _HubHeroStatCard extends StatelessWidget {
  final Widget iconWidget;
  final String title;
  final Color titleColor;
  final String value;
  final Color valueColor;
  final String caption;
  final Color captionColor;
  final List<Color> gradientColors;
  final List<double> gradientStops;
  final Color borderColor;
  final Color shadowColor;
  final Color chevronColor;
  final VoidCallback onTap;
  final Widget visual;

  const _HubHeroStatCard({
    super.key,
    required this.iconWidget,
    required this.title,
    required this.titleColor,
    required this.value,
    required this.valueColor,
    required this.caption,
    required this.captionColor,
    required this.gradientColors,
    required this.gradientStops,
    required this.borderColor,
    required this.shadowColor,
    required this.chevronColor,
    required this.onTap,
    required this.visual,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor, width: 1.5),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
                stops: gradientStops,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? context.elevatedBg
                            : AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: iconWidget,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: chevronColor,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: GoogleFonts.poppins(
                      fontSize: 21,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: captionColor,
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 8),
                visual,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyBars extends StatelessWidget {
  final List<JourneyDayDistance> days;

  const _WeeklyBars({required this.days});

  @override
  Widget build(BuildContext context) {
    final values = [for (final day in days) day.km];
    final todayFlags = [for (final day in days) day.isToday];
    final labels = [for (final day in days) day.label];
    final max = values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    final hasTodayGain = [
      for (var i = 0; i < values.length; i++)
        if (todayFlags[i] && values[i] > 0) true,
    ].isNotEmpty;

    final isDark = context.isDarkMode;
    return Semantics(
      label: 'Jarak 7 hari terakhir',
      child: Container(
        height: 52,
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 5),
        decoration: BoxDecoration(
          color: isDark ? context.subtleBg : AppColors.coastalSkySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 12,
                      height: values[i] <= 0 || max <= 0
                          ? 5.0
                          : (5.0 + (24.0 - 5.0) * (values[i] / max)).clamp(
                              5.0,
                              24.0,
                            ),
                      decoration: BoxDecoration(
                        gradient:
                            values[i] > 0 &&
                                (todayFlags[i] ||
                                    (!hasTodayGain && values[i] == max))
                            ? AppColors.hubJourneyBarGradient
                            : null,
                        color:
                            values[i] > 0 &&
                                (todayFlags[i] ||
                                    (!hasTodayGain && values[i] == max))
                            ? null
                            : values[i] > 0
                            ? (isDark
                                  ? context.brandColor.withValues(alpha: 0.45)
                                  : AppColors.coastalSkyMid)
                            : (isDark
                                  ? context.borderColor
                                  : AppColors.coastalSkyBorder),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      labels[i].isEmpty ? '' : labels[i].substring(0, 1),
                      maxLines: 1,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: todayFlags[i]
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: todayFlags[i]
                            ? (isDark
                                  ? context.textPrimary
                                  : AppColors.coastalNavy)
                            : context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StreakWeekDots extends StatelessWidget {
  final List<StreakWeekDay> days;
  final DateTime today;

  const _StreakWeekDots({required this.days, required this.today});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Semantics(
      label: 'Streak minggu ini',
      child: Container(
        height: 52,
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 5),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.streakOrange.withValues(alpha: 0.12)
              : AppColors.streakOrangePastel,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < days.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 18,
                      child: Center(child: _StreakDot(status: days[i].status)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      days[i].label.substring(0, 1),
                      maxLines: 1,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: days[i].date == today
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: days[i].date == today
                            ? (isDark
                                  ? const Color(0xFFFB923C)
                                  : AppColors.statPeachText)
                            : (isDark
                                  ? context.textMuted
                                  : AppColors.sunriseAmberDeep),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StreakDot extends StatelessWidget {
  final StreakWeekDayStatus status;

  const _StreakDot({required this.status});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    switch (status) {
      case StreakWeekDayStatus.done:
        return Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            gradient: AppColors.sunriseOrbGradient,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 11,
            color: AppColors.white,
          ),
        );
      case StreakWeekDayStatus.today:
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: isDark ? context.cardBg : AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.streakOrangeDark, width: 2),
          ),
          child: const Center(
            child: CircleAvatar(
              radius: 3,
              backgroundColor: AppColors.streakOrangeDark,
            ),
          ),
        );
      case StreakWeekDayStatus.missed:
        return Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark
                ? AppColors.streakOrange.withValues(alpha: 0.25)
                : AppColors.streakPeachBorder,
          ),
        );
      case StreakWeekDayStatus.future:
        return DashedBorderContainer(
          isCircle: true,
          width: 13,
          height: 13,
          backgroundColor: isDark ? context.cardBg : AppColors.white,
          color: AppColors.streakFlameLight,
          strokeWidth: 1.5,
          dashLength: 2.5,
          dashGap: 2,
        );
    }
  }
}
