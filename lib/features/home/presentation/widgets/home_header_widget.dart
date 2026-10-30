import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/laporan_masalah_view.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';

class HomeHeaderWidget extends ConsumerWidget {
  const HomeHeaderWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProgress = ref.watch(userProgressProvider);
    final unreadNotifications = ref.watch(
      notificationViewModelProvider.select((state) => state.unreadCount),
    );
    final session = ref.watch(sessionProvider).value;
    final profile = ref.watch(
      profileViewModelProvider.select((state) => state.userProfile),
    );
    final displayName = session?.userName ?? profile.name;
    // Server avatar (URL) or a picked file; the bundled header art otherwise.
    const defaultAvatar = AvatarPaths.neutral;
    final avatarPath = AppImagePath.isAsset(profile.avatarPath)
        ? defaultAvatar
        : profile.avatarPath;
    final handle = profile.username.isNotEmpty
        ? profile.username
        : (session?.handle ?? 'penjelajah');
    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandBlue,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        20.0,
        MediaQuery.paddingOf(context).top + 10.0,
        20.0,
        20.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppLogo(
                variant: AppLogoVariant.noBackground,
                size: 36,
                paddingFactor: 0.20,
              ),
              const SizedBox(width: 10),
              Text(
                'Viaja',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cardWhite,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    key: const ValueKey('home-header-avatar'),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardWhite, width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AppPathImage(
                        path: avatarPath,
                        fallback: Image.asset(defaultAvatar, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -6,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'Lvl ${userProgress.level}',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo Penjelajah',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.cardWhite.withValues(alpha: 0.8),
                      ),
                    ),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Text(
                      '@$handle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.cardWhite.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: userProgress.levelProgressRatio,
                              minHeight: 5,
                              backgroundColor: AppColors.cardWhite.withValues(
                                alpha: 0.25,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.rewardAmber,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          userProgress.formattedXpSummary,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cardWhite,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LaporanMasalahView(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.cardWhite,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NotificationView(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            color: AppColors.cardWhite,
                            size: 22,
                          ),
                          if (unreadNotifications > 0)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.all(3.5),
                                decoration: const BoxDecoration(
                                  color: AppColors.badgeRed,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unreadNotifications > 9
                                      ? '9+'
                                      : '$unreadNotifications',
                                  style: GoogleFonts.poppins(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.cardWhite,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          AppSearchBar(
            readOnly: true,
            onTap: () => openSearchEntry(context),
            onFilterTap: () async {
              final applied = await showExplorationFilter(context);
              if (!applied || !context.mounted) return;
              openExplorationResults(
                context,
                ref,
                query: ref.read(explorationViewModelProvider).searchQuery,
              );
            },
          ),
        ],
      ),
    );
  }
}
