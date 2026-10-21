import 'package:flutter/material.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/event_reminder_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_almost_unlocked_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_check_in_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_daily_quests_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_nearby_map_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_quick_menu_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_weather_widget.dart';

class HomeSecondaryView extends ConsumerWidget {
  const HomeSecondaryView({super.key});

  static final List<DestinationItem> _destinations =
      HomeRecommendationsWidget.catalogItems(
        DestinationCatalog.nearbyRecommendationIds,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const HomeHeaderWidget(),
          _buildActiveDestinationCard(context, ref),
          _buildSecondaryEventCard(context, ref),
          const HomeQuickMenuWidget(),
          const HomeStreakWidget(),
          const HomeDailyQuestsWidget(),
          const HomeWeatherWidget(),
          const HomeNearbyMapWidget(),
          HomeRecommendationsWidget(
            title: 'Rekomendasi Wisata',
            items: _destinations,
          ),
          const HomeFriendsWidget(),
          const HomeAlmostUnlockedWidget(),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildActiveDestinationCard(BuildContext context, WidgetRef ref) {
    return HomeNavigatingCard(
      destinationName: 'Lawang Sewu',
      distanceLabel: '1,2 km',
      photoAsset: 'assets/images/thumb_lawang_sewu.png',
      travelLabel: 'Jalan kaki 15 mnt',
      openUntilLabel: 'Buka sampai 17:00',
      xpReward: 150,
      onNavigate: () => ref.read(homeViewModelProvider.notifier).setNavIndex(1),
    );
  }

  Widget _buildSecondaryEventCard(BuildContext context, WidgetRef ref) {
    final isReminderSet = ref.watch(eventReminderProvider);
    final eventTitle = ref.watch(
      eventViewModelProvider.select((s) => s.activeBabak.title),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.streakOrangePastel,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              color: AppColors.streakOrange,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Event berikutnya: Jumat 19:00',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.streakOrangeText,
                  ),
                ),
                Text(
                  eventTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {
              final enabled = ref.read(eventReminderProvider.notifier).toggle();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      enabled
                          ? 'Pengingat diatur untuk Jumat 19:00'
                          : 'Pengingat dibatalkan',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: isReminderSet ? AppColors.brandBluePastel : null,
              side: BorderSide(
                color: isReminderSet
                    ? AppColors.brandBlue
                    : AppColors.slateBorder,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              isReminderSet ? 'Diingatkan' : 'Ingatkan Saya',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.brandBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
