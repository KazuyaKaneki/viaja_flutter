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
import 'package:viaja_app/features/home/presentation/widgets/home_quick_menu_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';

class HomeMissingPermissionView extends StatelessWidget {
  const HomeMissingPermissionView({super.key});

  static const List<DestinationItem> _nationalDestinations = [
    DestinationItem(
      id: '5',
      title: 'Candi Borobudur',
      location: 'Magelang, Jawa Tengah',
      rating: 4.9,
      xpReward: 350,
      imagePath: 'assets/images/destination_borobudur.png',
      category: 'Budaya',
    ),
    DestinationItem(
      id: '6',
      title: 'Pantai Pink',
      location: 'Labuan Bajo, NTT',
      rating: 4.8,
      xpReward: 200,
      imagePath: 'assets/images/destination_pantai_pink.png',
      category: 'Alam',
    ),
    DestinationItem(
      id: '7',
      title: 'Kawah Ijen',
      location: 'Banyuwangi, Jawa Timur',
      rating: 4.8,
      xpReward: 300,
      imagePath: 'assets/images/destination_kawah_ijen.png',
      category: 'Alam',
    ),
  ];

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
          const HomeRecommendationsWidget(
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
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFD97706),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'GPS belum aktif. Rekomendasi terdekat dinonaktifkan.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF92400E),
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
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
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
