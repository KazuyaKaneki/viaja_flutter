import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/core/widgets/dashed_border_container.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/widgets/streak_card.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class StreakShieldCard extends StatelessWidget {
  final StreakState state;
  final VoidCallback onShowInfo;

  const StreakShieldCard({
    super.key,
    required this.state,
    required this.onShowInfo,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return StreakCard(
      key: const ValueKey('streak-shield-card'),
      borderColor: AppColors.coastalSkyBorder,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MonthlyStatsPills(state: state, onShieldTap: onShowInfo),
          const SizedBox(height: 12),
          Container(height: 1, color: context.borderColor),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 18,
                color: context.brandColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pelindung Streak',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                      : AppColors.coastalSkyLight,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${state.shieldsOwned}/${state.shieldCapacity} tersimpan',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.rewardAmber
                        : AppColors.durationText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Menjaga api tetap menyala saat kamu absen satu hari.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.4,
              color: context.textSecondary,
            ),
          ),
          if (state.shieldCapacity > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < state.shieldCapacity; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: StreakShieldSlot(
                      key: ValueKey('streak-shield-slot-$i'),
                      isFilled: i < state.shieldsOwned,
                      height: 60,
                    ),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 12),
          _NextShieldProgress(state: state),
          const SizedBox(height: 12),
          _ProtectionStatus(isProtected: state.isProtected),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              key: const ValueKey('streak-shield-info'),
              onTap: onShowInfo,
              borderRadius: BorderRadius.circular(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Cara kerja pelindung',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: context.brandColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: context.brandColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyStatsPills extends StatelessWidget {
  final StreakState state;
  final VoidCallback onShieldTap;

  const _MonthlyStatsPills({
    required this.state,
    required this.onShieldTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Row(
      children: [
        Expanded(
          child: Container(
            key: const ValueKey('streak-stat-active-days'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.streakOrange.withValues(alpha: 0.16)
                  : AppColors.sunrisePeachSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 15,
                  color: AppColors.streakOrangeDark,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${state.activeDaysThisMonth} Hari aktif bulan ini',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? const Color(0xFFFB923C)
                          : AppColors.statPeachText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Material(
            color: isDark
                ? context.brandColor.withValues(alpha: 0.16)
                : AppColors.coastalSkyLight,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: const ValueKey('streak-stat-shields'),
              onTap: onShieldTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 15,
                      color: context.brandColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${state.shieldsUsed} Pelindung dipakai',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? context.textPrimary
                              : AppColors.coastalNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class StreakShieldSlot extends StatelessWidget {
  final bool isFilled;
  final double height;
  final bool showLabel;

  const StreakShieldSlot({
    super.key,
    required this.isFilled,
    this.height = 60,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isFilled ? 'Pelindung tersedia' : 'Slot pelindung kosong',
      child: isFilled ? _buildFilled() : _buildEmpty(context),
    );
  }

  Widget _buildFilled() {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.coastalSkyMid, AppColors.streakPrimaryBlue],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.streakPrimaryBlue),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shield_rounded,
            size: showLabel ? 20 : height * 0.52,
            color: AppColors.white,
          ),
          if (showLabel) ...[
            const SizedBox(height: 3),
            Text(
              'Aktif',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final isDark = context.isDarkMode;
    return DashedBorderContainer(
      height: height,
      borderRadius: 14,
      backgroundColor: isDark ? context.subtleBg : AppColors.coastalSkySoft,
      color: isDark ? context.borderLight : AppColors.coastalSkyStrongBorder,
      strokeWidth: 1.5,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shield_outlined,
            size: showLabel ? 20 : height * 0.52,
            color: isDark ? context.textSecondary : AppColors.durationText,
          ),
          if (showLabel) ...[
            const SizedBox(height: 3),
            Text(
              'Kosong',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isDark ? context.textSecondary : AppColors.durationText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextShieldProgress extends StatelessWidget {
  final StreakState state;

  const _NextShieldProgress({required this.state});

  @override
  Widget build(BuildContext context) {
    final full = state.isShieldFull;
    final progress = (full ? 1.0 : state.shieldProgress).clamp(0.0, 1.0);
    final label = full
        ? 'Slot penuh. Pakai dulu agar bisa mengisi lagi.'
        : '${state.daysToNextShield} hari beruntun lagi untuk pelindung berikutnya';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: const ValueKey('streak-shield-progress'),
          width: double.infinity,
          height: 8,
          decoration: BoxDecoration(
            color: context.borderColor,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.streakPrimaryBlue,
                    AppColors.coastalSkyMid,
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ProtectionStatus extends StatelessWidget {
  final bool isProtected;

  const _ProtectionStatus({required this.isProtected});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final background = isProtected
        ? (isDark
              ? AppColors.successGreen.withValues(alpha: 0.16)
              : AppColors.statMintPastel)
        : (isDark
              ? AppColors.streakOrange.withValues(alpha: 0.16)
              : AppColors.sunrisePeachSoft);
    final foreground = isProtected
        ? (isDark ? const Color(0xFF4ADE80) : AppColors.statMintText)
        : (isDark ? const Color(0xFFFB923C) : AppColors.statPeachText);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isProtected
                ? Icons.verified_user_outlined
                : Icons.info_outline_rounded,
            size: 16,
            color: isProtected
                ? (isDark ? const Color(0xFF4ADE80) : AppColors.sunriseSafeGreen)
                : foreground,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isProtected
                  ? 'Streak-mu terlindungi besok'
                  : 'Belum ada pelindung tersimpan',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showStreakShieldInfo(BuildContext context, StreakState state) {
  return showViajaBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: ResponsiveLayout.sheetConstraints(context),
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) => _StreakShieldInfoSheet(state: state),
  );
}

class _StreakShieldInfoSheet extends StatelessWidget {
  final StreakState state;

  const _StreakShieldInfoSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    final steps = [
      (
        Icons.local_fire_department_rounded,
        'Kumpulkan',
        state.data.shieldEarnEveryDays > 0
            ? 'Dapatkan 1 pelindung setiap ${state.data.shieldEarnEveryDays} hari streak beruntun, maksimal ${state.shieldCapacity} tersimpan.'
            : 'Kumpulkan pelindung dari pencapaian streak beruntun, maksimal ${state.shieldCapacity} tersimpan.',
      ),
      (
        Icons.shield_rounded,
        'Terpakai otomatis',
        'Jika kamu melewatkan satu hari, 1 pelindung terpakai dan api tetap menyala.',
      ),
      (
        Icons.restart_alt_rounded,
        'Saat habis',
        'Tanpa pelindung, streak kembali ke 0 ketika kamu absen.',
      ),
    ];
    return ClippedSheetSurface(
      key: const ValueKey('streak-shield-sheet'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      color: context.cardBg,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.borderColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < state.shieldCapacity; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                SizedBox(
                  width: 44,
                  child: StreakShieldSlot(
                    isFilled: i < state.shieldsOwned,
                    height: 48,
                    showLabel: false,
                  ),
                ),
              ],
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pelindung Streak',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      '${state.shieldsOwned} tersimpan · ${state.shieldsUsed} digunakan',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: context.isDarkMode
                          ? context.brandColor.withValues(alpha: 0.16)
                          : AppColors.brandBluePastel,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      step.$1,
                      size: 18,
                      color: context.brandColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.$2,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          step.$3,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.4,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              key: const ValueKey('streak-shield-sheet-close'),
              onPressed: () => AppNav.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.streakPrimaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Mengerti',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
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
