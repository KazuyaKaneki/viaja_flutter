import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/core/widgets/app_pressable.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/utils/exploration_search_flow.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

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

    final isDark = context.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF081A2E), Color(0xFF0E2C4A)],
              )
            : AppColors.homeHeaderH6Gradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.coastalSkyDeep)
                .withValues(alpha: isDark ? 0.32 : 0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -24,
              child: IgnorePointer(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.1),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            ResponsiveCenter(
              maxWidth: 1200,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20.0,
                  MediaQuery.paddingOf(context).top + 8.0,
                  20.0,
                  20.0,
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 42,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const AppLogo(
                                variant: AppLogoVariant.noBackground,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Text(
                              'Viaja',
                              style: GoogleFonts.poppins(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ],
                        ),
                        AppPressable(
                          child: Material(
                            color: isDark
                                ? context.cardBg.withValues(alpha: 0.9)
                                : AppColors.white,
                            shape: CircleBorder(
                              side: isDark
                                  ? BorderSide(color: context.borderColor)
                                  : BorderSide.none,
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () {
                                AppNav.push(
                                  context,
                                  AppRoutes.notifications,
                                  builder: (_) => const NotificationView(),
                                );
                              },
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      Icons.notifications_none_rounded,
                                      color: isDark
                                          ? context.textPrimary
                                          : AppColors.coastalSkyDeep,
                                      size: 21,
                                    ),
                                    if (unreadNotifications > 0)
                                      Positioned(
                                        top: 3,
                                        right: 3,
                                        child: Container(
                                          constraints: const BoxConstraints(
                                            minWidth: 16,
                                            minHeight: 16,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.homeHeaderBadgeRed,
                                            shape: unreadNotifications > 9
                                                ? BoxShape.rectangle
                                                : BoxShape.circle,
                                            borderRadius: unreadNotifications > 9
                                                ? BorderRadius.circular(8)
                                                : null,
                                            border: Border.all(
                                              color: AppColors.white,
                                              width: 1.5,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            unreadNotifications > 9
                                                ? '9+'
                                                : '$unreadNotifications',
                                            style: GoogleFonts.poppins(
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.white,
                                              height: 1,
                                            ),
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
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 62,
                        height: 68,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            Container(
                              key: const ValueKey('home-header-avatar'),
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? context.subtleBg
                                    : AppColors.coastalSkyLight,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isDark
                                      ? context.borderLight
                                      : AppColors.white,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: AppPathImage(
                                  path: avatarPath,
                                  fallback: Image.asset(
                                    defaultAvatar,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 50,
                                  minHeight: 22,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.briefingAmberPillBg,
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: AppColors.rewardAmberBorder,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Lvl ${userProgress.level}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.briefingAmberText,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo Penjelajah!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    '@$handle',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.coastalSkyLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  userProgress.formattedXpSummary,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: userProgress.levelProgressRatio,
                      minHeight: 6,
                      backgroundColor: AppColors.white.withValues(alpha: 0.22),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.rewardAmber,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppSearchBar(
                    height: 48,
                    borderRadius: 20,
                    padding: const EdgeInsets.fromLTRB(14, 0, 5, 0),
                    borderColor: AppColors.coastalSkyBorder,
                    hintColor: AppColors.streakBodyText,
                    searchIconColor: AppColors.coastalSkyDeep,
                    filterBackgroundColor: AppColors.coastalSkyDeep,
                    filterIconColor: AppColors.white,
                    filterButtonSize: 38,
                    filterBorderRadius: 12,
                    filterIconSize: 18,
                    readOnly: true,
                    onTap: () => openSearchEntry(context),
                    onFilterTap: () async {
                      final applied = await showExplorationFilter(context);
                      if (!applied || !context.mounted) return;
                      openExplorationResults(
                        context,
                        ref,
                        query: ref
                            .read(explorationViewModelProvider)
                            .searchQuery,
                      );
                    },
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }
}
