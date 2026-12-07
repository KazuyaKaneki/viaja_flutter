import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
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
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_weather_widget.dart';

class HomeMainView extends ConsumerWidget {
  const HomeMainView({super.key});

  static const List<DestinationItem> _destinations = [];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playful =
        ref.watch(homeSectionStyleProvider) == HomeSectionStyle.playful;
    final isWide = ResponsiveLayout.isTwoPane(context);
    final weatherCard = playful
        ? const HomeWeatherSkyCard()
        : const HomeWeatherWidget();
    final friendsCard = playful
        ? const HomeFriendsPostcard()
        : const HomeFriendsWidget();
    final unlockCard = playful
        ? const HomeUnlockRingCard()
        : const HomeAlmostUnlockedWidget();

    return _StatusBarBackdrop(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            const HomeHeaderWidget(),
            ResponsiveCenter(
              maxWidth: 1200,
              child: Column(
                children: [
                  HomeEventBannerWidget(onAction: () => openEventView(context)),
                  if (isWide) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(child: HomeCheckInCard()),
                        Expanded(child: weatherCard),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(child: HomeStreakWidget()),
                        Expanded(child: unlockCard),
                      ],
                    ),
                  ] else ...[
                    const HomeCheckInCard(),
                    const HomeStreakWidget(),
                  ],
                  const HomeDailyQuestsWidget(),
                  if (!isWide) weatherCard,
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: HomeNearbyMapWidget(playful: playful)),
                        Expanded(child: friendsCard),
                      ],
                    )
                  else
                    HomeNearbyMapWidget(playful: playful),
                  HomeRecommendationsWidget(
                    title: 'Rekomendasi Wisata',
                    items: _destinations,
                  ),
                  if (!isWide) ...[friendsCard, unlockCard],
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps a solid strip behind the status bar once the page is scrolled, so
/// the content does not run into the clock and battery icons.
class _StatusBarBackdrop extends StatefulWidget {
  final Widget child;

  const _StatusBarBackdrop({required this.child});

  @override
  State<_StatusBarBackdrop> createState() => _StatusBarBackdropState();
}

class _StatusBarBackdropState extends State<_StatusBarBackdrop> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final scrolled = notification.metrics.pixels > 0;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        if (_scrolled)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.paddingOf(context).top,
            child: ColoredBox(
              key: const ValueKey('home-status-bar-backdrop'),
              color: AppColors.homeHeaderH6Gradient.colors.first,
            ),
          ),
      ],
    );
  }
}
