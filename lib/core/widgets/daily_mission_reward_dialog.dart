import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class DailyMissionRewardDialog extends StatelessWidget {
  final String missionTitle;
  final int xpAwarded;
  final int bonusXp;
  final int completedCount;
  final int totalCount;
  final UserProgress previousProgress;
  final UserProgress currentProgress;
  final int dailyBonusPreviewXp;
  final VoidCallback? onContinue;

  const DailyMissionRewardDialog({
    super.key,
    required this.missionTitle,
    required this.xpAwarded,
    this.bonusXp = 0,
    required this.completedCount,
    required this.totalCount,
    required this.previousProgress,
    required this.currentProgress,
    this.dailyBonusPreviewXp = 100,
    this.onContinue,
  });

  static Future<void> show(
    BuildContext context, {
    required String missionTitle,
    required int xpAwarded,
    int bonusXp = 0,
    required int completedCount,
    required int totalCount,
    required UserProgress previousProgress,
    required UserProgress currentProgress,
    int dailyBonusPreviewXp = 100,
    VoidCallback? onContinue,
  }) {
    return showViajaDialog<void>(
      context: context,
      barrierColor: context.isDarkMode
          ? Colors.black.withValues(alpha: 0.65)
          : AppColors.slateTextDark.withValues(alpha: 0.43),
      builder: (_) => DailyMissionRewardDialog(
        missionTitle: missionTitle,
        xpAwarded: xpAwarded,
        bonusXp: bonusXp,
        completedCount: completedCount,
        totalCount: totalCount,
        previousProgress: previousProgress,
        currentProgress: currentProgress,
        dailyBonusPreviewXp: dailyBonusPreviewXp,
        onContinue: onContinue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAllCompleted =
        bonusXp > 0 || (totalCount > 0 && completedCount >= totalCount);
    final totalGainedXp = xpAwarded + bonusXp;
    final leveledUp = currentProgress.level > previousProgress.level;

    final currentRatio = currentProgress.levelProgressRatio;
    final baseRatio = leveledUp
        ? 0.0
        : previousProgress.levelProgressRatio.clamp(0.0, currentRatio);
    final gainRatio = (currentRatio - baseRatio).clamp(0.0, 1.0 - baseRatio);

    final remainingCount = (totalCount - completedCount).clamp(
      1,
      totalCount > 0 ? totalCount : 1,
    );
    final remainingXp = (currentProgress.nextLevelXp - currentProgress.currentXp)
        .clamp(0, currentProgress.nextLevelXp);

    final levelLabel = isAllCompleted
        ? (leveledUp
              ? 'Level ${previousProgress.level} → ${currentProgress.level}'
              : 'Level ${currentProgress.level} → ${currentProgress.level + 1}')
        : (leveledUp
              ? 'Level ${previousProgress.level} → ${currentProgress.level}'
              : 'Level ${currentProgress.level}');

    final hintText = isAllCompleted
        ? '${UserProgress.formatNumber(remainingXp)} XP lagi menuju Level ${currentProgress.level + 1}'
        : '$remainingCount misi lagi untuk bonus +$dailyBonusPreviewXp XP';

    return Dialog(
      key: const ValueKey('daily-mission-reward-dialog'),
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveLayout.isTabletOrDesktop(context) ? 420 : 326,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isAllCompleted
                  ? (context.isDarkMode
                        ? AppColors.rewardAmber.withValues(alpha: 0.5)
                        : AppColors.rewardAmberBorder)
                  : (context.isDarkMode
                        ? context.borderColor
                        : AppColors.coastalSkyBorder),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: context.isDarkMode
                    ? Colors.black.withValues(alpha: 0.35)
                    : AppColors.slateTextDark.withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: isAllCompleted
                      ? _buildM2ACrest(context)
                      : _buildM1AEmblem(context),
                ),
                const SizedBox(height: 14),
                Text(
                  isAllCompleted
                      ? 'MISI HARIAN SELESAI · $completedCount/$totalCount'
                      : 'PROGRES HARIAN · $completedCount/$totalCount',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: isAllCompleted
                        ? (context.isDarkMode
                              ? const Color(0xFF4ADE80)
                              : AppColors.statMintText)
                        : context.brandColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '+${UserProgress.formatNumber(totalGainedXp)} XP',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: isAllCompleted ? 32 : 30,
                    fontWeight: FontWeight.w700,
                    color: isAllCompleted
                        ? context.brandColor
                        : context.textPrimary,
                    height: 1.15,
                  ),
                ),
                if (isAllCompleted && bonusXp > 0) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? AppColors.rewardAmber.withValues(alpha: 0.16)
                            : AppColors.briefingAmberPillBg,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: context.isDarkMode
                              ? AppColors.rewardAmber.withValues(alpha: 0.4)
                              : AppColors.rewardAmberBorder,
                        ),
                      ),
                      child: Text(
                        'Misi +$xpAwarded XP  ·  Bonus +$bonusXp XP',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.briefingAmberText,
                        ),
                      ),
                    ),
                  ),
                ] else if (!isAllCompleted) ...[
                  const SizedBox(height: 4),
                  Text(
                    '$missionTitle selesai',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(height: 1, color: context.dividerColor),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        levelLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${currentProgress.formattedCurrentXp} / ${currentProgress.formattedNextLevelXp} XP',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: context.brandColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _DualSegmentXpTrack(
                  baseRatio: baseRatio,
                  gainRatio: gainRatio,
                ),
                const SizedBox(height: 6),
                Text(
                  hintText,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    key: const ValueKey('daily-mission-reward-cta'),
                    onPressed:
                        onContinue ?? () => AppNav.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.brandColor,
                      foregroundColor: context.isDarkMode
                          ? const Color(0xFF082F49)
                          : AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      isAllCompleted ? 'Selesai' : 'Lanjutkan',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildM1AEmblem(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppColors.rewardAmber.withValues(alpha: 0.16)
            : AppColors.briefingAmberPillBg,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.rewardAmber, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.star_outline_rounded,
        size: 24,
        color: context.isDarkMode
            ? AppColors.rewardAmber
            : AppColors.rewardAmberDark,
      ),
    );
  }

  Widget _buildM2ACrest(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 5,
          height: 5,
          decoration: const BoxDecoration(
            color: AppColors.rewardAmber,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: context.isDarkMode
                ? AppColors.sunriseSafeGreen.withValues(alpha: 0.16)
                : AppColors.statMintPastel,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.sunriseSafeGreen, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.verified_user_outlined,
            size: 26,
            color: context.isDarkMode
                ? const Color(0xFF4ADE80)
                : AppColors.statMintText,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 5,
          height: 5,
          decoration: const BoxDecoration(
            color: AppColors.authCoralDot,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _DualSegmentXpTrack extends StatelessWidget {
  final double baseRatio;
  final double gainRatio;

  const _DualSegmentXpTrack({
    required this.baseRatio,
    required this.gainRatio,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 6,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          final clampedBase = baseRatio.clamp(0.0, 1.0);
          final clampedGain = gainRatio.clamp(0.0, 1.0 - clampedBase);
          final hasBoth = clampedBase > 0 && clampedGain > 0;
          final gap = hasBoth ? 2.0 : 0.0;
          final usableWidth = (totalWidth - gap).clamp(0.0, totalWidth);
          final baseWidth = usableWidth * clampedBase;
          final gainWidth = usableWidth * clampedGain;

          return Container(
            width: totalWidth,
            height: 6,
            decoration: BoxDecoration(
              color: context.borderColor,
              borderRadius: BorderRadius.circular(3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Row(
                children: [
                  if (baseWidth > 0)
                    Container(
                      width: baseWidth,
                      height: 6,
                      decoration: BoxDecoration(
                        color: context.brandColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  if (hasBoth) const SizedBox(width: 2),
                  if (gainWidth > 0)
                    Container(
                      width: gainWidth,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.rewardAmber,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
