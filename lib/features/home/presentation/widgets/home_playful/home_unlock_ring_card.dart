import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class HomeUnlockRingCard extends ConsumerWidget {
  const HomeUnlockRingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = ref.watch(
      profileViewModelProvider.select((state) => state.almostUnlockedBadge),
    );
    if (badge == null || !badge.hasProgress) return const SizedBox.shrink();
    final remaining = badge.remainingProgress;
    // Nothing collected yet is not "almost" unlocked.
    final started = (badge.progressCurrent ?? 0) > 0;

    final isDark = context.isDarkMode;
    final amberText = isDark
        ? AppColors.rewardAmber
        : AppColors.rewardAmberDark;
    final amberBorder = isDark
        ? AppColors.rewardAmberDark.withValues(alpha: 0.4)
        : AppColors.rewardAmberBorder;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          key: const Key('home_unlock_ring_card'),
          onTap: () => BadgeDetailSheet.show(context, badge),
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: amberBorder),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF2B1F0F), context.cardBg]
                    : const [AppColors.streakFlameCream, AppColors.cardWhite],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _UnlockRing(badge: badge),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            started ? 'HAMPIR TERBUKA' : 'LENCANA BERIKUTNYA',
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                              color: amberText,
                            ),
                          ),
                          Text(
                            started ? 'Tinggal $remaining lagi!' : badge.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: started ? 20 : 15,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            started
                                ? 'Kunjungi $remaining ${badge.progressUnit} lagi untuk lencana ${badge.name}.'
                                : 'Kunjungi $remaining ${badge.progressUnit} untuk membuka lencana ini.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              height: 1.35,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _ProgressPips(
                  current: badge.progressCurrent ?? 0,
                  target: badge.progressTarget ?? 0,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                            : AppColors.rewardAmberPastel,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '+${badge.xpReward} XP',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberText,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Lihat syarat',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: amberText,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: amberText,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnlockRing extends StatelessWidget {
  final ProfileBadge badge;

  const _UnlockRing({required this.badge});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return SizedBox(
      width: 78,
      height: 78,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: badge.progressRatio,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              backgroundColor: isDark
                  ? AppColors.rewardAmberDark.withValues(alpha: 0.2)
                  : AppColors.rewardAmberPastel,
              valueColor: const AlwaysStoppedAnimation(
                AppColors.rewardAmberDark,
              ),
            ),
          ),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: BadgeVisualHelper.getBadgeGradient(
                badge.iconKey,
                category: badge.category,
              ),
            ),
            child: Icon(
              BadgeVisualHelper.getBadgeIcon(badge.iconKey),
              size: 26,
              color: AppColors.cardWhite,
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.cardBg,
                border: Border.all(
                  color: isDark
                      ? AppColors.rewardAmberDark.withValues(alpha: 0.4)
                      : AppColors.rewardAmberBorder,
                ),
              ),
              child: Icon(
                Icons.lock_rounded,
                size: 12,
                color: isDark
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPips extends StatelessWidget {
  final int current;
  final int target;

  const _ProgressPips({required this.current, required this.target});

  @override
  Widget build(BuildContext context) {
    if (target <= 0) return const SizedBox.shrink();
    final isDark = context.isDarkMode;
    final amberText = isDark
        ? AppColors.rewardAmber
        : AppColors.rewardAmberDark;
    final amberBorder = isDark
        ? AppColors.rewardAmberDark.withValues(alpha: 0.4)
        : AppColors.rewardAmberBorder;
    return Semantics(
      label: '$current dari $target',
      child: Row(
        children: [
          for (var i = 0; i < target; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: i < current
                      ? AppColors.rewardAmberDark
                      : context.cardBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: i < current ? AppColors.rewardAmberDark : amberBorder,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: 8),
          Text(
            '$current/$target',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: amberText,
            ),
          ),
        ],
      ),
    );
  }
}
