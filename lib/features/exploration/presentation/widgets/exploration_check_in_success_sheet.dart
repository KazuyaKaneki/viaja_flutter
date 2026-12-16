import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/animations/viaja_lottie_assets.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/viaja_lottie.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/providers/destination_mission_provider.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';

class ExplorationCheckInSuccessSheet extends ConsumerWidget {
  final ExplorationDestination destination;
  final String checkInTime;
  final int xpAwarded;
  final VoidCallback onStartMission;
  final VoidCallback onLater;

  const ExplorationCheckInSuccessSheet({
    super.key,
    required this.destination,
    required this.checkInTime,
    this.xpAwarded = 150,
    required this.onStartMission,
    required this.onLater,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mission = ref.watch(destinationMissionProvider(destination));
    final hasMission = mission != null;

    return Container(
      key: const ValueKey('checkin-success-sheet'),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.borderColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: ViajaLottie(
                  asset: ViajaLottieAssets.successCheck,
                  width: 68,
                  height: 68,
                  repeat: false,
                  fallback: Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.successGreen,
                    size: 48,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Check-in Berhasil!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    '${destination.name} · $checkInTime WIB',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: context.textMuted,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.16)
                          : AppColors.rewardAmberPastel,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.35)
                            : AppColors.rewardAmberBorder,
                      ),
                    ),
                    child: Text(
                      '+$xpAwarded XP',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (hasMission)
                ExplorationMissionCard(
                  mission: mission,
                  isAtLocation: true,
                  compact: true,
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: context.pageBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          value: '+$xpAwarded XP',
                          label: 'Poin Didapat',
                          valueColor: context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberText,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: context.borderColor,
                      ),
                      Expanded(
                        child: _MetricTile(
                          value: 'Tercatat',
                          label: 'Riwayat Kunjungan',
                          valueColor: context.isDarkMode
                              ? const Color(0xFF4ADE80)
                              : AppColors.successGreenDark,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  key: const ValueKey('checkin-success-start-mission-button'),
                  onPressed: hasMission ? onStartMission : onLater,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlue,
                    foregroundColor: AppColors.cardWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    hasMission ? Icons.flag_rounded : Icons.check_rounded,
                    size: 18,
                  ),
                  label: Text(
                    hasMission ? 'Mulai Misi' : 'Tutup',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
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
                      color: context.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 14,
                    color: context.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Tercatat di Riwayat Check-in',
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
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _MetricTile({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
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
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: context.textMuted,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
