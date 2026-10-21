import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/streak/presentation/utils/streak_formatters.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_flame_illustration.dart';

class StreakHeroCard extends StatelessWidget {
  final StreakState state;

  const StreakHeroCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.streakHeroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.streakOrange.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRecordPill(),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _buildStreakSummary()),
              const SizedBox(width: 8),
              const StreakFlameIllustration(size: 116),
            ],
          ),
          const SizedBox(height: 12),
          _buildMessageBox(),
        ],
      ),
    );
  }

  Widget _buildRecordPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 14,
            color: AppColors.streakEmberText,
          ),
          const SizedBox(width: 4),
          Text(
            'Rekor ${state.recordStreak} hari',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.streakEmberText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakSummary() {
    final numberStyle = GoogleFonts.poppins(
      fontSize: 72,
      fontWeight: FontWeight.w800,
      height: 1.05,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Stack(
            children: [
              Text(
                '${state.currentStreak}',
                style: numberStyle.copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 6
                    ..strokeJoin = StrokeJoin.round
                    ..color = AppColors.streakOrangeText,
                  shadows: [
                    Shadow(
                      color: AppColors.streakOrangeText.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              Text(
                '${state.currentStreak}',
                key: const ValueKey('streak-hero-count'),
                style: numberStyle.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
        Text(
          'hari streak!',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.streakEmberText,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Aktif sejak ${StreakFormatters.shortDate(state.activeSince)}',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.streakEmberText.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.streakOrangeText.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.streakFlameCream,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.celebration_rounded,
              size: 20,
              color: AppColors.streakOrangeDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Kamu sudah menjaga api selama '),
                  TextSpan(
                    text: '${state.currentStreak} hari berturut-turut',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      color: AppColors.streakOrangeDark,
                    ),
                  ),
                  const TextSpan(text: '. Hebat!'),
                ],
              ),
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.streakBodyText,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
