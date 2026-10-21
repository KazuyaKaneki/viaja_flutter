import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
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
import 'package:viaja_app/features/home/presentation/widgets/home_quick_menu_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';

class HomeMissingPermissionView extends StatelessWidget {
  const HomeMissingPermissionView({super.key});

  static final List<DestinationItem> _nationalDestinations =
      HomeRecommendationsWidget.catalogItems(
    DestinationCatalog.nationalRecommendationIds,
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const HomeHeaderWidget(),
          _buildWarningBanner(context),
          HomeEventBannerWidget(
            onAction: () => openEventView(context),
          ),
          const HomeQuickMenuWidget(),
          const HomeStreakWidget(),
          const HomeDailyQuestsWidget(),
          HomeNearbyMapWidget(
            isLocationEnabled: false,
            onEnableLocation: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LocationPermissionView(),
                ),
              );
            },
          ),
          HomeRecommendationsWidget(
            title: 'Terpopuler Nasional',
            items: _nationalDestinations,
          ),
          const HomeFriendsWidget(),
          const HomeAlmostUnlockedWidget(),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: AppColors.rewardAmberPastel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.rewardAmberBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.rewardAmberDark,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'GPS belum aktif. Rekomendasi terdekat dinonaktifkan.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.rewardAmberText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LocationPermissionView(),
                  ),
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
