import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/daily_mission_reward_dialog.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/home/domain/models/daily_mission.dart';
import 'package:viaja_app/features/home/presentation/view_models/daily_mission_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/viaja_chip.dart';

class DailyMissionSection extends ConsumerWidget {
  const DailyMissionSection({super.key});

  static String dailyResetLabel([DateTime? nowUtc]) {
    final wibNow = (nowUtc ?? DateTime.now().toUtc()).add(
      const Duration(hours: 7),
    );
    final nextWibMidnight = DateTime.utc(
      wibNow.year,
      wibNow.month,
      wibNow.day + 1,
    );
    final remaining = nextWibMidnight.difference(wibNow);
    final hours = remaining.inHours;
    if (hours <= 0) return 'Reset < 1j lagi';
    return 'Reset ${hours}j lagi';
  }

  static String _dailyResetLabel() => dailyResetLabel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dailyMissionProvider);
    final hPadding = ResponsiveLayout.horizontalPadding(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wb_sunny_rounded,
                        color: AppColors.rewardAmber,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Misi Harian',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ViajaChip(
                  label: _dailyResetLabel(),
                  backgroundColor: context.isDarkMode
                      ? context.brandColor.withValues(alpha: 0.16)
                      : AppColors.brandBluePastel,
                  textColor: context.brandColor,
                  fontSize: 11,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            margin: EdgeInsets.symmetric(horizontal: hPadding),
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.borderColor),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= ResponsiveLayout.twoPaneBreakpoint;

                final progressHeader = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Progres Harian',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: context.textMuted,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${state.completedCount} dari ${state.totalCount} selesai',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.brandColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: state.progressRatio,
                        minHeight: 4,
                        backgroundColor: context.dividerColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          context.brandColor,
                        ),
                      ),
                    ),
                  ],
                );

                final missionsList = Column(
                  key: const Key('daily_mission_rows'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < state.missions.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 16,
                          color: context.dividerColor,
                        ),
                      _buildMissionRow(context, ref, state.missions[i]),
                    ],
                  ],
                );

                final bonusPanel = Container(
                  key: const Key('daily_mission_bonus_row'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? AppColors.rewardAmber.withValues(alpha: 0.14)
                        : AppColors.rewardAmberPastel,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: context.isDarkMode
                          ? AppColors.rewardAmber.withValues(alpha: 0.35)
                          : AppColors.rewardAmberBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.card_giftcard_rounded,
                        color: context.isDarkMode
                            ? AppColors.rewardAmber
                            : AppColors.rewardAmberDark,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.isAllCompleted
                              ? 'Semua misi harian selesai · bonus XP diterima'
                              : 'Selesaikan ${state.totalCount} misi harian · dapatkan bonus XP',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: context.isDarkMode
                                ? AppColors.rewardAmber
                                : AppColors.rewardAmberText,
                          ),
                        ),
                      ),
                      Text(
                        '${state.completedCount}/${state.totalCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: context.isDarkMode
                              ? AppColors.rewardAmber
                              : AppColors.rewardAmberText,
                        ),
                      ),
                    ],
                  ),
                );

                if (!isWide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      progressHeader,
                      const SizedBox(height: 12),
                      missionsList,
                      const SizedBox(height: 12),
                      bonusPanel,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          progressHeader,
                          const SizedBox(height: 12),
                          bonusPanel,
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: missionsList),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionRow(
    BuildContext context,
    WidgetRef ref,
    DailyMission item,
  ) {
    final tileConfig = _getTileConfig(context, item.type);

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: tileConfig.backgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(tileConfig.icon, size: 18, color: tileConfig.iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: item.isCompleted
                      ? context.textMuted
                      : context.textPrimary,
                  decoration: item.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: context.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        ViajaChip(
          label: '+${item.xpReward} XP',
          backgroundColor: context.isDarkMode
              ? AppColors.rewardAmber.withValues(alpha: 0.16)
              : AppColors.rewardAmberPastel,
          textColor: context.isDarkMode
              ? AppColors.rewardAmber
              : AppColors.rewardAmberText,
          fontSize: 10,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
        const SizedBox(width: 6),
        if (item.isClaimable)
          SizedBox(
            height: 28,
            child: ElevatedButton(
              key: ValueKey('daily-mission-claim-${item.id}'),
              onPressed: () => _claim(context, ref, item),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.brandColor,
                foregroundColor: context.isDarkMode
                    ? const Color(0xFF082F49)
                    : AppColors.cardWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Klaim',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          )
        else if (item.isCompleted)
          const Icon(
            Icons.check_circle_rounded,
            size: 20,
            color: AppColors.successGreen,
          )
        else if (item.currentProgress != null &&
            item.targetProgress != null &&
            item.targetProgress! > 1)
          ViajaChip(
            label: '${item.currentProgress}/${item.targetProgress}',
            backgroundColor: context.isDarkMode
                ? AppColors.socialPink.withValues(alpha: 0.16)
                : AppColors.socialPinkPastel,
            textColor: context.isDarkMode
                ? const Color(0xFFF472B6)
                : AppColors.socialPinkText,
            fontSize: 10,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          )
        else if (item.actionText != null)
          SizedBox(
            height: 28,
            child: OutlinedButton(
              onPressed: () => _onMissionAction(context, ref, item),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: context.brandColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                item.actionText!,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: context.brandColor,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _claim(
    BuildContext context,
    WidgetRef ref,
    DailyMission item,
  ) async {
    final previousProgress = ref.read(userProgressProvider);
    final result = await ref.read(dailyMissionProvider.notifier).claim(item.id);
    if (!context.mounted) return;
    if (result.isSuccess && (result.xpAwarded > 0 || result.bonusXp > 0)) {
      final currentProgress = ref.read(userProgressProvider);
      final missionState = ref.read(dailyMissionProvider);
      await DailyMissionRewardDialog.show(
        context,
        missionTitle: item.title,
        xpAwarded: result.xpAwarded,
        bonusXp: result.bonusXp,
        completedCount: missionState.completedCount,
        totalCount: missionState.totalCount,
        previousProgress: previousProgress,
        currentProgress: currentProgress,
      );
      return;
    }
    if (result.message.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(result.message)));
  }

  Future<void> _onMissionAction(
    BuildContext context,
    WidgetRef ref,
    DailyMission item,
  ) async {
    final missionNotifier = ref.read(dailyMissionProvider.notifier);
    if (item.type != DailyMissionType.share) {
      await missionNotifier.toggleMission(item.id);
      return;
    }
    final postIdsBefore = ref
        .read(feedsViewModelProvider)
        .posts
        .map((p) => p.id)
        .toSet();
    await AppNav.pushPage<void>(
      context,
      AppRoutes.feedCreate,
      builder: (_) => const FeedCreatePostView(),
    );
    if (!context.mounted) return;
    final postIdsAfter = ref
        .read(feedsViewModelProvider)
        .posts
        .map((p) => p.id);
    await missionNotifier.completeShareMissionIfPosted(
      missionId: item.id,
      postIdsBefore: postIdsBefore,
      postIdsAfter: postIdsAfter,
    );
  }

  _MissionTileConfig _getTileConfig(
    BuildContext context,
    DailyMissionType type,
  ) {
    switch (type) {
      case DailyMissionType.login:
        return _MissionTileConfig(
          icon: Icons.login_rounded,
          backgroundColor: context.isDarkMode
              ? context.brandColor.withValues(alpha: 0.16)
              : AppColors.brandBluePastel,
          iconColor: context.brandColor,
        );
      case DailyMissionType.stamp:
        return _MissionTileConfig(
          icon: Icons.favorite_rounded,
          backgroundColor: context.isDarkMode
              ? AppColors.socialPink.withValues(alpha: 0.16)
              : AppColors.socialPinkPastel,
          iconColor: AppColors.socialPink,
        );
      case DailyMissionType.share:
        return _MissionTileConfig(
          icon: Icons.share_rounded,
          backgroundColor: context.isDarkMode
              ? AppColors.infoCyanDark.withValues(alpha: 0.16)
              : AppColors.infoCyanPastel,
          iconColor: context.isDarkMode
              ? const Color(0xFF22D3EE)
              : AppColors.infoCyanDark,
        );
    }
  }
}

class _MissionTileConfig {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const _MissionTileConfig({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });
}
