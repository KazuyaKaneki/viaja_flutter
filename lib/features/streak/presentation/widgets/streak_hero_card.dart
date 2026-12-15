import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/features/streak/presentation/utils/streak_formatters.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/animated_streak_flame.dart';

class StreakHeroCard extends StatelessWidget {
  final StreakState state;

  const StreakHeroCard({super.key, required this.state});

  bool get _isZero => state.currentStreak == 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildAsymmetricSplitCard(),
        const SizedBox(height: 12),
        _buildFloatingMessageStrip(),
      ],
    );
  }

  Widget _buildAsymmetricSplitCard() {
    final isZero = _isZero;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isZero ? AppColors.slateBorder : AppColors.coastalSkyBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isZero ? AppColors.slateTextMuted : AppColors.streakPrimaryBlue)
                .withValues(alpha: isZero ? 0.10 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 148),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildApricotFlamePanel(),
                Expanded(child: _buildTelemetryPanel()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildApricotFlamePanel() {
    final isZero = _isZero;
    return AnimatedContainer(
      duration: AppMotion.gradientDuration,
      curve: AppMotion.easeOut,
      width: 118,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isZero
              ? const [
                  Color(0xFFF8FAFC),
                  Color(0xFFF1F5F9),
                  Color(0xFFE2E8F0),
                ]
              : const [
                  AppColors.sunriseCream,
                  AppColors.streakFlameCream,
                  AppColors.streakPeachBorder,
                ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedStreakFlame(
            key: const ValueKey('streak-hero-flame'),
            isActive: !isZero,
            size: 68,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isZero
                  ? AppColors.slateTextMuted
                  : AppColors.streakOrangeText,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${state.currentStreak} HARI',
              key: const ValueKey('streak-hero-count'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryPanel() {
    final isSafe = state.isActiveToday;
    final isZero = _isZero;
    final statusBg = isSafe
        ? AppColors.successGreenPastel
        : isZero
        ? AppColors.slateDivider
        : AppColors.streakPeach;
    final statusFg = isSafe
        ? AppColors.statMintText
        : isZero
        ? AppColors.slateTextMuted
        : AppColors.statPeachText;
    final statusIcon = isSafe
        ? Icons.check_circle_outline_rounded
        : isZero
        ? Icons.local_fire_department_outlined
        : Icons.schedule_rounded;

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, size: 12, color: statusFg),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    isSafe
                        ? 'Aman hari ini'
                        : state.currentStreak > 0
                        ? 'Perlu dijaga'
                        : 'Belum mulai',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: statusFg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.currentStreak > 0 ? 'Streak Aktif!' : 'Mulai Streak!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isZero
                        ? AppColors.slateTextDark
                        : AppColors.coastalNavy,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.currentStreak > 0
                      ? 'Aktif sejak ${StreakFormatters.shortDate(state.activeSince)}'
                      : 'Belum ada streak berjalan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.streakBodyText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isZero
                  ? AppColors.pageBackgroundAlt
                  : AppColors.streakFlameCream,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events_rounded,
                  size: 12,
                  color: isZero
                      ? AppColors.slateTextMuted
                      : AppColors.sunriseAmberDeep,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Rekor ${state.recordStreak} hari',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: isZero
                          ? AppColors.slateTextMuted
                          : AppColors.sunriseAmberDeep,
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

  Widget _buildFloatingMessageStrip() {
    final copy = state.currentStreak > 0
        ? 'Kamu sudah menjaga api selama ${state.currentStreak} hari berturut-turut. Hebat!'
        : state.recordStreak > 0
        ? 'Mulai petualangan hari ini untuk menyalakan lagi api streak-mu!'
        : 'Mulai petualangan hari ini untuk menyalakan api streak pertamamu!';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coastalSkyBorder),
      ),
      child: Text(
        copy,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.slateTextDark,
          height: 1.4,
        ),
      ),
    );
  }
}
