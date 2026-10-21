import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

class StreakStatCards extends StatelessWidget {
  final StreakState state;
  final VoidCallback? onShieldTap;

  const StreakStatCards({super.key, required this.state, this.onShieldTap});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StreakStatCard(
              key: const ValueKey('streak-stat-active-days'),
              value: '${state.activeDaysThisMonth}',
              label: 'Hari aktif bulan ini',
              background: AppColors.streakPeach,
              border: AppColors.streakPeachBorder,
              valueColor: AppColors.streakPeachText,
              labelColor: AppColors.streakPeachText,
              labelWeight: FontWeight.w600,
              leading: const Icon(
                Icons.local_fire_department_rounded,
                size: 24,
                color: AppColors.streakOrangeDark,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StreakStatCard(
              key: const ValueKey('streak-stat-shields'),
              value: '${state.shieldsUsed}',
              label: 'Pelindung digunakan',
              onTap: onShieldTap,
              background: AppColors.cardWhite,
              border: AppColors.slateBorder,
              valueColor: AppColors.slateTextDark,
              labelColor: AppColors.slateTextMuted,
              labelWeight: FontWeight.w500,
              hasShadow: true,
              leading: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.brandBluePastel,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  size: 16,
                  color: AppColors.streakPrimaryBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color background;
  final Color border;
  final Color valueColor;
  final Color labelColor;
  final FontWeight labelWeight;
  final Widget leading;
  final bool hasShadow;
  final VoidCallback? onTap;

  const _StreakStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.background,
    required this.border,
    required this.valueColor,
    required this.labelColor,
    required this.labelWeight,
    required this.leading,
    this.hasShadow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: hasShadow
            ? [
                BoxShadow(
                  color: AppColors.streakPrimaryBlue.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              leading,
              const SizedBox(width: 8),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                  height: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: labelWeight,
              color: labelColor,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: card,
      ),
    );
  }
}
