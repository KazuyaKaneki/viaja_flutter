import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/league/domain/models/league_state.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class LeagueRulesSheet extends StatelessWidget {
  final LeagueState state;

  const LeagueRulesSheet({super.key, required this.state});

  static Future<void> show(BuildContext context, LeagueState state) {
    return showViajaBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: context.cardBg,
      barrierColor: AppColors.leagueSheetBarrier,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LeagueRulesSheet(state: state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final nextTier = state.nextTier?.displayName ?? 'liga berikutnya';
    final previousTier = state.previousTier?.displayName ?? 'liga sebelumnya';
    final rules = [
      _LeagueRule(
        icon: Icons.trending_up_rounded,
        iconColor: isDark
            ? const Color(0xFF4ADE80)
            : AppColors.successGreenText,
        background: isDark
            ? AppColors.successGreen.withValues(alpha: 0.16)
            : AppColors.successGreenPastel,
        title: 'Top ${state.promotionCutoff} naik liga',
        body:
            'Peringkat 1–${state.promotionCutoff} saat minggu berakhir naik ke $nextTier.',
      ),
      _LeagueRule(
        icon: Icons.trending_down_rounded,
        iconColor: isDark
            ? const Color(0xFFFB923C)
            : AppColors.streakOrangeText,
        background: isDark
            ? AppColors.streakOrange.withValues(alpha: 0.16)
            : AppColors.streakOrangePastel,
        title: '${state.demotionCount} terbawah turun liga',
        body: state.hasDemotionZone
            ? 'Peringkat ${state.demotionStartRank}–${state.totalParticipants} turun ke $previousTier.'
            : state.previousTier == null
            ? 'Tidak ada yang turun dari liga terendah.'
            : 'Belum ada yang turun minggu ini: peserta hanya ${state.totalParticipants} '
                  '(perlu lebih dari ${state.promotionCutoff}).',
      ),
      _LeagueRule(
        icon: Icons.restart_alt_rounded,
        iconColor: isDark ? context.brandColor : AppColors.leagueRankText,
        background: isDark
            ? context.brandColor.withValues(alpha: 0.16)
            : AppColors.brandBluePastel,
        title: 'Reset setiap Senin 00:00',
        body:
            'Klasemen dan XP mingguan dimulai ulang. Sisa waktu minggu ini ${state.formattedTimeLeft}.',
      ),
      _LeagueRule(
        icon: Icons.bolt_rounded,
        iconColor: isDark ? AppColors.rewardAmber : AppColors.rewardAmberText,
        background: isDark
            ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
            : AppColors.rewardAmberPastel,
        title: 'Cara mengumpulkan XP',
        body: 'XP mingguan didapat dari menyelesaikan misi, check-in di destinasi, dan aktivitas di Feeds.',
      ),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
            Text(
              'Aturan Liga',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Bersaing dengan ${state.totalParticipants} penjelajah di ${state.currentTier.displayName} setiap minggu.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            for (final rule in rules) ...[rule, const SizedBox(height: 12)],
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                key: const ValueKey('league-rules-close'),
                onPressed: () => AppNav.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandBlue,
                  foregroundColor: AppColors.cardWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Mengerti',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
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

class _LeagueRule extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color background;
  final String title;
  final String body;

  const _LeagueRule({
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: context.textMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
