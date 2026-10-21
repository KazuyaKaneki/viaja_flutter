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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: AppColors.homeSecondaryHeroGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandBlueDark.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/thumb_lawang_sewu.png',
                  width: 68,
                  height: 68,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Terdekat darimu',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lawang Sewu hanya 1,2 km darimu',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Text(
                      'Check-in dan raih +150 XP hari ini',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.cardWhite.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.directions_walk_rounded,
                      size: 12,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Jalan kaki 15 mnt',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: AppColors.cardWhite,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Buka sampai 17:00',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: () {
                ref.read(homeViewModelProvider.notifier).setNavIndex(1);
              },
              icon: const Icon(Icons.navigation_rounded, size: 16),
              label: Text(
                'Navigasi ke Lokasi',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cardWhite,
                foregroundColor: AppColors.brandBlueDark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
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
              final enabled =
                  ref.read(eventReminderProvider.notifier).toggle();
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
              backgroundColor:
                  isReminderSet ? AppColors.brandBluePastel : null,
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
