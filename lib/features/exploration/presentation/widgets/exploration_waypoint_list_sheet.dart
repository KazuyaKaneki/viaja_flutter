import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';

class ExplorationWaypointListSheet extends StatelessWidget {
  final List<ExplorationWaypointTask> waypoints;
  final int currentWaypointIndex;
  final Set<String> completedWaypointIds;
  final VoidCallback? onNavigateToActive;

  /// Where the mission takes place, shown under the title.
  final String? placeName;

  const ExplorationWaypointListSheet({
    super.key,
    required this.waypoints,
    required this.currentWaypointIndex,
    required this.completedWaypointIds,
    this.onNavigateToActive,
    this.placeName,
  });

  @override
  Widget build(BuildContext context) {
    final completedCount = completedWaypointIds.length;
    final totalWaypoints = waypoints.length;
    final lockedCount = (totalWaypoints - completedCount - 1).clamp(
      0,
      totalWaypoints,
    );

    return ClippedSheetSurface(
      key: const ValueKey('exploration-waypoint-list-sheet'),
      color: context.cardBg,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar Waypoint',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    placeName == null
                        ? '$totalWaypoints Checkpoint'
                        : '$totalWaypoints Checkpoint $placeName',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildSummaryPill(
                    label: '$completedCount Selesai',
                    bgColor: context.isDarkMode
                        ? AppColors.successGreen.withValues(alpha: 0.16)
                        : AppColors.successGreenPastel,
                    textColor: context.isDarkMode
                        ? const Color(0xFF4ADE80)
                        : AppColors.successGreenText,
                    icon: Icons.check_circle_rounded,
                  ),
                  const SizedBox(width: 8),
                  _buildSummaryPill(
                    label: '1 Aktif',
                    bgColor: context.isDarkMode
                        ? AppColors.mapPinMission.withValues(alpha: 0.18)
                        : AppColors.missionPurplePastel,
                    textColor: context.isDarkMode
                        ? const Color(0xFFC084FC)
                        : AppColors.missionPurpleText,
                    icon: Icons.flag_rounded,
                  ),
                  const SizedBox(width: 8),
                  _buildSummaryPill(
                    label: '$lockedCount Terkunci',
                    bgColor: context.subtleBg,
                    textColor: context.textMuted,
                    icon: Icons.lock_outline_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.52,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      for (
                        int index = 0;
                        index < waypoints.length;
                        index++
                      ) ...[
                        if (index > 0) const SizedBox(height: 10),
                        _buildWaypointCard(
                          context,
                          wp: waypoints[index],
                          isCompleted: completedWaypointIds.contains(
                            waypoints[index].id,
                          ),
                          isActive:
                              currentWaypointIndex == index &&
                              !completedWaypointIds.contains(
                                waypoints[index].id,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const ValueKey('navigate-to-active-waypoint-button'),
                onPressed: () {
                  AppNav.pop(context);
                  onNavigateToActive?.call();
                },
                icon: const Icon(
                  Icons.navigation_rounded,
                  size: 18,
                  color: AppColors.cardWhite,
                ),
                label: Text(
                  'Navigasi ke Waypoint Aktif',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryPill({
    required String label,
    required Color bgColor,
    required Color textColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaypointCard(
    BuildContext context, {
    required ExplorationWaypointTask wp,
    required bool isCompleted,
    required bool isActive,
  }) {
    final borderColor = isActive
        ? AppColors.mapPinMission
        : isCompleted
        ? AppColors.successGreen.withValues(alpha: 0.5)
        : context.borderColor;
    final bgColor = isActive
        ? (context.isDarkMode
            ? AppColors.mapPinMission.withValues(alpha: 0.14)
            : AppColors.missionPurplePastel.withValues(alpha: 0.25))
        : isCompleted
        ? context.cardBg
        : context.pageBg;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isActive ? 2 : 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isCompleted
                  ? AppColors.successGreen
                  : isActive
                  ? AppColors.mapPinMission
                  : context.borderLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      color: AppColors.cardWhite,
                      size: 20,
                    )
                  : Text(
                      '${wp.number}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isActive
                            ? AppColors.cardWhite
                            : context.textMuted,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'WP #${wp.number} · ${wp.title}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? AppColors.mapPinMission.withValues(alpha: 0.22)
                              : AppColors.missionPurplePastel,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Aktif',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: context.isDarkMode
                                ? const Color(0xFFC084FC)
                                : AppColors.missionPurpleText,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  wp.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: context.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.16)
                            : AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '+${wp.xpReward} XP',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        wp.listDescription,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: context.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
