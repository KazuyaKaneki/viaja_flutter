import 'package:flutter/material.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_almost_unlocked_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_daily_quests_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_nearby_map_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_quick_menu_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_weather_widget.dart';

class HomeMainView extends StatelessWidget {
  const HomeMainView({super.key});

  static const List<DestinationItem> _destinations = [
    DestinationItem(
      id: '1',
      title: 'Lawang Sewu',
      location: 'Semarang, Jawa Tengah',
      rating: 4.8,
      xpReward: 150,
      imagePath: 'assets/images/destination_lawang_sewu.png',
      category: 'Budaya',
    ),
    DestinationItem(
      id: '2',
      title: 'Kota Lama Semarang',
      location: 'Semarang, Jawa Tengah',
      rating: 4.7,
      xpReward: 120,
      imagePath: 'assets/images/destination_kota_lama.png',
      category: 'Budaya',
    ),
    DestinationItem(
      id: '3',
      title: 'Curug Lawe Benowo',
      location: 'Ungaran, Jawa Tengah',
      rating: 4.9,
      xpReward: 200,
      imagePath: 'assets/images/destination_curug_lawe.png',
      category: 'Alam',
    ),
    DestinationItem(
      id: '4',
      title: 'Candi Gedong Songo',
      location: 'Bandungan, Jawa Tengah',
      rating: 4.8,
      xpReward: 250,
      imagePath: 'assets/images/destination_gedong_songo.png',
      category: 'Budaya',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const HomeHeaderWidget(),
          HomeEventBannerWidget(
            onAction: () => openEventView(context),
          ),
          const HomeQuickMenuWidget(),
          const HomeStreakWidget(),
          const HomeDailyQuestsWidget(),
          const HomeWeatherWidget(),
          const HomeNearbyMapWidget(),
          const HomeRecommendationsWidget(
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
}
