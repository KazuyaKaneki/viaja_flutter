import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/mission_badge_medallion.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';
import 'package:viaja_app/features/mission_history/presentation/utils/mission_history_formatters.dart';
import 'package:viaja_app/features/mission_history/presentation/widgets/mission_history_parts.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

Future<void> showMissionHistoryDetail(
  BuildContext context, {
  required CompletedMission mission,
  required VoidCallback onShowOnMap,
  VoidCallback? onOpenBadge,
}) {
  return showViajaBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: ResponsiveLayout.sheetConstraints(context),
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) => MissionHistoryDetailSheet(
      mission: mission,
      onShowOnMap: () {
        AppNav.pop(sheetContext);
        onShowOnMap();
      },
      onOpenBadge: onOpenBadge,
    ),
  );
}

class MissionHistoryDetailSheet extends StatelessWidget {
  final CompletedMission mission;
  final VoidCallback onShowOnMap;
  final VoidCallback? onOpenBadge;

  const MissionHistoryDetailSheet({
    super.key,
    required this.mission,
    required this.onShowOnMap,
    this.onOpenBadge,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.88;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        key: const ValueKey('mission-history-detail'),
        decoration: BoxDecoration(
          color: context.pageBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailHero(mission: mission),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      child: _BadgeEarnedCard(
                        mission: mission,
                        onTap: onOpenBadge,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: _StatGrid(mission: mission),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                      child: Text(
                        'Jejak Waypoint',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _WaypointTrail(mission: mission),
                    ),
                    SizedBox(
                      height: mission.destinationId.isEmpty
                          ? 24 + bottom
                          : 16,
                    ),
                  ],
                ),
              ),
            ),
            if (mission.destinationId.isNotEmpty)
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottom),
              decoration: BoxDecoration(
                color: context.cardBg,
                border: Border(top: BorderSide(color: context.borderColor)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  key: const ValueKey('mission-history-show-map'),
                  onPressed: onShowOnMap,
                  style: FilledButton.styleFrom(
                    backgroundColor: context.brandColor,
                    foregroundColor: context.isDarkMode
                        ? const Color(0xFF082F49)
                        : AppColors.cardWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.map_rounded, size: 18),
                  label: Text(
                    'Lihat ${mission.destinationName} di Peta',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHero extends StatelessWidget {
  final CompletedMission mission;

  const _DetailHero({required this.mission});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppPathImage(
            path: mission.imagePath,
            fallback: Container(color: AppColors.brandBlueDark),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.eventPhotoScrimGradient,
            ),
          ),
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 22,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardWhite.withValues(alpha: 0.92),
                shape: BoxShape.circle,
              ),
              child: MissionPassportStamp(
                mission: mission,
                size: 96,
                tilt: -0.14,
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 12,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          'Tuntas ${MissionHistoryFormatters.shortDate(mission.completedAt)} · ${MissionHistoryFormatters.time(mission.completedAt)}',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  mission.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: AppColors.cardWhite,
                  ),
                ),
                Text(
                  '${mission.destinationName} · ${mission.regionLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.cardWhite.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeEarnedCard extends StatelessWidget {
  final CompletedMission mission;
  final VoidCallback? onTap;

  const _BadgeEarnedCard({required this.mission, this.onTap});

  @override
  Widget build(BuildContext context) {
    final card = _buildCard(context);
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('mission-history-badge-link'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: card,
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final badge = mission.badge;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          MissionBadgeMedallion(
            badge: badge,
            size: 48,
            ringColor: context.isDarkMode
                ? AppColors.rewardAmber.withValues(alpha: 0.2)
                : AppColors.rewardAmberPastel,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LENCANA DIRAIH',
                  style: GoogleFonts.poppins(
                    fontSize: 9.5,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: context.isDarkMode
                        ? AppColors.rewardAmber
                        : AppColors.rewardAmberText,
                  ),
                ),
                Text(
                  badge.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                if (onTap != null)
                  Text(
                    'Lihat di koleksi lencana',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: context.brandColor,
                    ),
                  ),
              ],
            ),
          ),
          MissionBadgeRarityPill(
            rarity: badge.rarity,
            label: badge.rarityLabel,
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              color: context.textMuted,
            ),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  final CompletedMission mission;

  const _StatGrid({required this.mission});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final items = [
      if (mission.duration > Duration.zero)
        (
          Icons.timer_outlined,
          MissionHistoryFormatters.duration(mission.duration),
          'Durasi',
          isDark
              ? const Color(0xFF60A5FA).withValues(alpha: 0.16)
              : AppColors.durationPastel,
          isDark ? const Color(0xFF93C5FD) : AppColors.durationText,
        ),
      if (mission.distanceKm > 0)
        (
          Icons.route_rounded,
          AppNumberFormatter.formatDistanceKm(mission.distanceKm),
          'Jarak',
          isDark
              ? const Color(0xFF4ADE80).withValues(alpha: 0.16)
              : AppColors.statMintPastel,
          isDark ? const Color(0xFF4ADE80) : AppColors.statMintText,
        ),
      (
        Icons.flag_rounded,
        '${mission.waypointCount}',
        'Waypoint',
        isDark
            ? const Color(0xFFA78BFA).withValues(alpha: 0.16)
            : AppColors.waypointPastel,
        isDark ? const Color(0xFFC4B5FD) : AppColors.waypointText,
      ),
      (
        Icons.flash_on_rounded,
        '+${mission.xpEarned}',
        'XP',
        isDark
            ? AppColors.rewardAmber.withValues(alpha: 0.16)
            : AppColors.rewardAmberPastel,
        isDark ? AppColors.rewardAmber : AppColors.rewardAmberText,
      ),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: items[i].$4,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Icon(items[i].$1, size: 16, color: items[i].$5),
                  const SizedBox(height: 4),
                  Text(
                    items[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    items[i].$3,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      color: items[i].$5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _WaypointTrail extends StatelessWidget {
  final CompletedMission mission;

  const _WaypointTrail({required this.mission});

  @override
  Widget build(BuildContext context) {
    final ink = missionHistoryCategoryColor(mission.category);
    final waypoints = mission.waypoints;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 4),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          for (var i = 0; i < waypoints.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: i == waypoints.length - 1
                                ? ink
                                : ink.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: i == waypoints.length - 1
                              ? const Icon(
                                  Icons.flag_rounded,
                                  size: 13,
                                  color: AppColors.cardWhite,
                                )
                              : Text(
                                  '${i + 1}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                        ),
                        if (i < waypoints.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              color: ink.withValues(alpha: 0.3),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 14),
                      child: Text(
                        waypoints[i].name,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: i == waypoints.length - 1
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      MissionHistoryFormatters.time(waypoints[i].reachedAt),
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: context.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
