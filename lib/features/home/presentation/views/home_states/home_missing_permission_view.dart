import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_almost_unlocked_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_daily_quests_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_nearby_map_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';

class HomeMissingPermissionView extends StatelessWidget {
  const HomeMissingPermissionView({super.key});

  static const List<DestinationItem> _nationalDestinations = [];

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveLayout.isTabletOrDesktop(context);
    final nearbyMap = HomeNearbyMapWidget(
      isLocationEnabled: false,
      onEnableLocation: () {
        AppNav.push(
          context,
          AppRoutes.locationPermission,
          builder: (_) => const LocationPermissionView(),
        );
      },
    );

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          const HomeHeaderWidget(),
          ResponsiveCenter(
            maxWidth: 1200,
            child: Column(
              children: [
                _buildWarningBanner(context),
                HomeEventBannerWidget(onAction: () => openEventView(context)),
                if (isWide)
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: HomeStreakWidget()),
                      Expanded(child: HomeAlmostUnlockedWidget()),
                    ],
                  )
                else
                  const HomeStreakWidget(),
                const HomeDailyQuestsWidget(),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: nearbyMap),
                      const Expanded(child: HomeFriendsWidget()),
                    ],
                  )
                else
                  nearbyMap,
                HomeRecommendationsWidget(
                  title: 'Terpopuler Nasional',
                  items: _nationalDestinations,
                ),
                if (!isWide) ...[
                  const HomeFriendsWidget(),
                  const HomeAlmostUnlockedWidget(),
                ],
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppColors.rewardAmberDark.withValues(alpha: 0.16)
            : AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.isDarkMode
              ? AppColors.rewardAmberDark.withValues(alpha: 0.4)
              : AppColors.rewardAmberBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: context.isDarkMode
                ? AppColors.rewardAmber
                : AppColors.rewardAmberDark,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'GPS belum aktif. Rekomendasi terdekat dinonaktifkan.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: context.isDarkMode
                    ? AppColors.rewardAmber
                    : AppColors.rewardAmberText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              onPressed: () {
                AppNav.push(
                  context,
                  AppRoutes.locationPermission,
                  builder: (_) => const LocationPermissionView(),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rewardAmberDark,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(
                'Aktifkan',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
