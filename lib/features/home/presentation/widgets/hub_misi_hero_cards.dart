import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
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
    final palette = LeagueCardPalette.of(league.currentTier.kind);
    final rankDelta = league.rankDelta;
    final deltaColor = rankDelta < 0
        ? AppColors.streakOrangeText
        : rankDelta == 0
        ? AppColors.slateTextMuted
        : AppColors.successGreenText;
    final deltaBg = rankDelta < 0
        ? AppColors.streakOrangePastel
        : rankDelta == 0
        ? AppColors.slateDivider
        : AppColors.successGreenPastel;
    final deltaIcon = rankDelta < 0
        ? Icons.trending_down_rounded
        : rankDelta == 0
        ? Icons.trending_flat_rounded
        : Icons.trending_up_rounded;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Material(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: const ValueKey('hub-league-card'),
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.border),
          boxShadow: [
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
                gradient: palette.headerGradient,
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
                      border: Border.all(color: AppColors.cardWhite, width: 2),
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
                            color: palette.text,
                          ),
                        ),
                        Text(
                          'Level ${userProgress.level} Wanderer · ${userProgress.formattedXpSummary}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.slateTextMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.cardWhite,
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
                                color: AppColors.streakOrangeText,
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
                                color: palette.text,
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
                                    color: AppColors.slateTextDark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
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
                                              overflow: TextOverflow.ellipsis,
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
                                color: AppColors.slateTextMuted,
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
                            color: AppColors.rewardAmberPastel,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 14,
                                color: AppColors.rewardAmberDark,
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
                                    color: AppColors.rewardAmberText,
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
                          color: AppColors.brandBlue,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.brandBlue,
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
                          ? AppColors.successGreenText
                          : AppColors.slateTextMedium,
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
                                  color: AppColors.slateBorder,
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
                            color: AppColors.cardWhite,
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
                        color: AppColors.successGreenText,
                        label: 'Zona naik 1–$promotion',
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LadderLabel(
                  color: demotionStart <= total
                      ? AppColors.streakOrangeText
                      : AppColors.slateTextMuted,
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

  const HubWeeklyStatCards({
    super.key,
    required this.journey,
    required this.streak,
    required this.onJourneyTap,
    required this.onStreakTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _HubHeroStatCard(
                key: const ValueKey('hub-journey-card'),
                icon: Icons.hiking_rounded,
                title: 'Jarak tempuh',
                value: journey.totalKmLabel,
                caption: journey.weeklyGainLabel,
                gradient: const [AppColors.statMintPastel, AppColors.cardWhite],
                border: AppColors.successGreenPastel,
                accent: AppColors.statMintIcon,
                textColor: AppColors.statMintText,
                onTap: onJourneyTap,
                visual: _WeeklyBars(days: journey.weekDays),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HubHeroStatCard(
                key: const ValueKey('hub-streak-card'),
                icon: Icons.local_fire_department_rounded,
                title: 'Streak',
                value: '${streak.currentStreak} hari',
                caption: 'Rekor ${streak.recordStreak} hari',
                gradient: const [
                  AppColors.statPeachPastel,
                  AppColors.cardWhite,
                ],
                border: AppColors.streakOrangePastel,
                accent: AppColors.statPeachIcon,
                textColor: AppColors.statPeachText,
                onTap: onStreakTap,
                visual: _StreakWeekDots(
                  days: streak.weekDays,
                  today: streak.today,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubHeroStatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String caption;
  final List<Color> gradient;
  final Color border;
  final Color accent;
  final Color textColor;
  final VoidCallback onTap;
  final Widget visual;

  const _HubHeroStatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.caption,
    required this.gradient,
    required this.border,
    required this.accent,
    required this.textColor,
    required this.onTap,
    required this.visual,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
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
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 16, color: accent),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18, color: accent),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slateTextDark,
                ),
              ),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontSize: 10.5, color: textColor),
              ),
              const Spacer(),
              const SizedBox(height: 10),
              visual,
            ],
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
    return Semantics(
      label: 'Jarak 7 hari terakhir',
      child: SizedBox(
        height: 44,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: max <= 0
                          ? 3
                          : (values[i] / max * 28).clamp(3, 28).toDouble(),
                      decoration: BoxDecoration(
                        color: todayFlags[i]
                            ? AppColors.successGreen
                            : AppColors.successGreen.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      labels[i].isEmpty ? '' : labels[i].substring(0, 1),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: todayFlags[i]
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.statMintText,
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
    return Semantics(
      label: 'Streak minggu ini',
      child: SizedBox(
        height: 44,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < days.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _StreakDot(status: days[i].status),
                    const SizedBox(height: 3),
                    Text(
                      days[i].label.substring(0, 1),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: days[i].date == today
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.statPeachText,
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
    switch (status) {
      case StreakWeekDayStatus.done:
        return const Icon(
          Icons.local_fire_department_rounded,
          size: 18,
          color: AppColors.streakOrange,
        );
      case StreakWeekDayStatus.today:
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.streakOrange, width: 2),
          ),
          child: const Center(
            child: CircleAvatar(
              radius: 3,
              backgroundColor: AppColors.streakOrange,
            ),
          ),
        );
      case StreakWeekDayStatus.missed:
        return Container(
          width: 14,
          height: 14,
          margin: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.slateBorder,
          ),
        );
      case StreakWeekDayStatus.future:
        return Container(
          width: 14,
          height: 14,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.slateBorder, width: 1.5),
          ),
        );
    }
  }
}
