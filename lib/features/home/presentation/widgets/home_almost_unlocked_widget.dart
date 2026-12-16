import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_visual_helper.dart';

class HomeAlmostUnlockedWidget extends ConsumerWidget {
  const HomeAlmostUnlockedWidget({super.key});

  static const String badgeId = ProfileRepository.jawaTengahExplorerBadgeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = ref.watch(
      profileViewModelProvider.select((state) => state.almostUnlockedBadge),
    );
    if (badge == null || !badge.hasProgress) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Material(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: const Key('home_almost_unlocked_card'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => BadgeDetailSheet.show(context, badge),
          child: Container(
            padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
          boxShadow: context.isDarkMode
              ? null
              : [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.024),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  (badge.progressCurrent ?? 0) > 0
                      ? 'Hampir Terbuka'
                      : 'Lencana Berikutnya',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                        : AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge.progressLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: context.isDarkMode
                          ? AppColors.rewardAmber
                          : AppColors.rewardAmberDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _BadgeEmblem(badge: badge),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              badge.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDarkMode
                                  ? AppColors.rewardAmberDark.withValues(
                                      alpha: 0.18,
                                    )
                                  : AppColors.rewardAmberPastel,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '+${badge.xpReward} XP',
                              style: GoogleFonts.poppins(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: context.isDarkMode
                                    ? AppColors.rewardAmber
                                    : AppColors.rewardAmberText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kunjungi ${badge.remainingProgress} ${badge.progressUnit}${(badge.progressCurrent ?? 0) > 0 ? ' lagi' : ''} untuk membuka lencana ini.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: badge.progressRatio,
                minHeight: 6,
                backgroundColor: context.dividerColor,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.rewardAmberDark,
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
}

class _BadgeEmblem extends StatelessWidget {
  final ProfileBadge badge;

  const _BadgeEmblem({required this.badge});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('home_almost_unlocked_badge_emblem'),
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: BadgeVisualHelper.getBadgeBg(
                badge.iconKey,
                category: badge.category,
              ),
              border: Border.all(
                color: BadgeVisualHelper.getBadgeBorder(
                  badge.iconKey,
                  category: badge.category,
                ),
              ),
            ),
            child: Opacity(
              opacity: 0.6,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: BadgeVisualHelper.getBadgeGradient(
                    badge.iconKey,
                    category: badge.category,
                  ),
                ),
                child: Icon(
                  BadgeVisualHelper.getBadgeIcon(badge.iconKey),
                  size: 20,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.cardBg,
                border: Border.all(color: context.borderColor),
              ),
              child: Icon(
                Icons.lock_rounded,
                size: 10,
                color: context.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
