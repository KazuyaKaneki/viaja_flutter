import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/views/streak_view.dart';

class HomeStreakWidget extends ConsumerWidget {
  const HomeStreakWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakViewModelProvider);
    final streakCount = streak.currentStreak;
    final days = streak.weekDays;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Material(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: const ValueKey('home-streak-card'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => AppNav.push(
            context,
            AppRoutes.streak,
            builder: (_) => const StreakView(),
          ),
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? AppColors.streakOrange.withValues(alpha: 0.16)
                              : AppColors.streakOrangePastel,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.local_fire_department_rounded,
                          color: AppColors.streakOrange,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$streakCount Hari Streak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                            Text(
                              streak.isActiveToday
                                  ? 'Streak hari ini sudah aman'
                                  : 'Jaga streak-mu hari ini',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.rewardAmberDark.withValues(alpha: 0.18)
                        : AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '+${streak.dailyXpReward} XP hari ini',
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
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: days.map((d) {
                // Today keeps the flame, whether or not it is already active.
                final isFlame = streak.isToday(d.date);
                final isActive =
                    isFlame || d.status == StreakWeekDayStatus.done;
                final label = d.label;

                return Column(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isFlame
                            ? AppColors.streakOrange
                            : isActive
                            ? (context.isDarkMode
                                  ? context.brandColor.withValues(alpha: 0.18)
                                  : AppColors.skyBlueBadge)
                            : context.dividerColor,
                        shape: BoxShape.circle,
                        border: isFlame
                            ? Border.all(
                                color: AppColors.streakOrangeDark,
                                width: 1.5,
                              )
                            : isActive
                            ? Border.all(
                                color: context.isDarkMode
                                    ? context.brandColor.withValues(alpha: 0.45)
                                    : AppColors.brandBluePastel,
                                width: 1.5,
                              )
                            : null,
                      ),
                      child: Center(
                        child: isFlame
                            ? const Icon(
                                Icons.local_fire_department_rounded,
                                size: 20,
                                color: AppColors.cardWhite,
                              )
                            : isActive
                            ? Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: context.brandColor,
                              )
                            : Text(
                                '·',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: context.textMuted,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isActive
                            ? context.textPrimary
                            : context.textMuted,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }
}
