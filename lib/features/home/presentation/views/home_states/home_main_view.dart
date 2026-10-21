import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/domain/models/home_section_style.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_section_style_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_friends_postcard.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_unlock_ring_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_weather_sky_card.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_almost_unlocked_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_check_in_card.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_daily_quests_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_nearby_map_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_quick_menu_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_weather_widget.dart';

class HomeMainView extends ConsumerWidget {
  const HomeMainView({super.key});

  static final List<DestinationItem> _destinations =
      HomeRecommendationsWidget.catalogItems(
        DestinationCatalog.nearbyRecommendationIds,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playful =
        ref.watch(homeSectionStyleProvider) == HomeSectionStyle.playful;
    return SingleChildScrollView(
      child: Column(
        children: [
          const HomeHeaderWidget(),
          HomeEventBannerWidget(onAction: () => openEventView(context)),
          const HomeCheckInCard(),
          const HomeQuickMenuWidget(),
          const HomeStreakWidget(),
          const HomeDailyQuestsWidget(),
          if (playful)
            const HomeWeatherSkyCard()
          else
            const HomeWeatherWidget(),
          HomeNearbyMapWidget(playful: playful),
          HomeRecommendationsWidget(
            title: 'Rekomendasi Wisata',
            items: _destinations,
          ),
          if (playful)
            const HomeFriendsPostcard()
          else
            const HomeFriendsWidget(),
          if (playful)
            const HomeUnlockRingCard()
          else
            const HomeAlmostUnlockedWidget(),
          const SizedBox(height: 120),
        ],
      ),
    );
  }
}
