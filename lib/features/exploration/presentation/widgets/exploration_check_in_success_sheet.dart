import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';

class ExplorationCheckInSuccessSheet extends ConsumerWidget {
  final ExplorationDestination destination;
  final String checkInTime;
  final int xpAwarded;
  final VoidCallback onStartMission;
  final VoidCallback onLater;

  const ExplorationCheckInSuccessSheet({
    super.key = const ValueKey('checkin-success-sheet'),
    required this.destination,
    required this.checkInTime,
    this.xpAwarded = 50,
    required this.onStartMission,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mission = ref.watch(destinationMissionProvider(destination));
    final missionTitle = mission?.title ?? 'Misi ${destination.name}';

    return ClippedSheetSurface(
      color: AppColors.cardWhite,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slateBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: -8,
                      top: 4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.rewardAmber,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -10,
                      top: 10,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.brandBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 4,
                      bottom: -2,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.badgeRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.check_rounded,
                          size: 38,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Check-in Berhasil!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slateTextDark,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      value: '+$xpAwarded XP',
                      label: 'Poin Didapat',
                      bgColor: AppColors.rewardAmberPastel,
                      valueColor: AppColors.rewardAmberDark,
                      labelColor: AppColors.rewardAmberText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricCard(
                      value: 'Stempel',
                      label: 'Paspor baru',
                      bgColor: AppColors.successGreenPastel,
                      valueColor: AppColors.successGreenDark,
                      labelColor: AppColors.successGreenText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricCard(
                      value: '${mission?.xpReward ?? xpAwarded} XP',
                      label: 'Total misi',
                      bgColor: AppColors.difficultyMediumPastel,
                      valueColor: AppColors.difficultyMediumText,
                      labelColor: AppColors.difficultyMediumText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '${destination.name} · $checkInTime WIB',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slateTextMuted,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mapPinMission.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.missionPurple.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.missionPurple,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.flag_rounded,
                          size: 18,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Misi tersedia: $missionTitle',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.missionPurpleText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            mission == null
                                ? 'Misi tersedia di destinasi ini'
                                : '${mission.waypointCount} waypoint · ${ExplorationMissionCard.formatDuration(mission.durationMinutes)} · +${ExplorationMissionCard.formatXp(mission.xpReward)} XP',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slateTextDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  key: const ValueKey('checkin-success-start-mission-button'),
                  onPressed: onStartMission,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.flag_rounded,
                        size: 18,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Mulai Misi',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: TextButton(
                  key: const ValueKey('checkin-success-later-button'),
                  onPressed: onLater,
                  child: Text(
                    'Nanti saja',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 14,
                    color: AppColors.slateTextMuted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Tercatat di Riwayat Check-in',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateTextMuted,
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
      ),
    );
  }

  Widget _buildMetricCard({
    required String value,
    required String label,
    required Color bgColor,
    required Color valueColor,
    required Color labelColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
