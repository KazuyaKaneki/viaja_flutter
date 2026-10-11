import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_almost_unlocked_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_daily_quests_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_nearby_map_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_quick_menu_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_streak_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_weather_widget.dart';

class HomeSecondaryV2View extends ConsumerWidget {
  const HomeSecondaryV2View({super.key});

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
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const HomeHeaderWidget(),
          _buildArrivedDestinationCard(context),
          _buildCompactEventBanner(context, ref),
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

  Widget _buildArrivedDestinationCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: AppColors.homeSecondaryV2HeroGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.successGreenDark.withValues(alpha: 0.25),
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
                  width: 64,
                  height: 64,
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 12, color: AppColors.cardWhite),
                          const SizedBox(width: 4),
                          Text(
                            'Di lokasi',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cardWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kamu sudah tiba di Lawang Sewu',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                    Text(
                      'Check-in sekarang dan raih +150 XP. Streak jadi 6 hari.',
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
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ScanQrView()),
                );
              },
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
              label: Text(
                'Check-in Sekarang',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cardWhite,
                foregroundColor: AppColors.successGreenDark,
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

  Widget _buildCompactEventBanner(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(eventViewModelProvider);
    final isCompleted = eventState.activeBabak.status == EventStatus.completed;
    final subtext = isCompleted
        ? '${eventState.userKeysCount}/3 kunci · Event berakhir'
        : '${eventState.userKeysCount}/3 kunci · sisa ${eventState.remainingTimeFormatted}';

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
              color: AppColors.brandBluePastel,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.vpn_key_rounded,
              color: AppColors.brandBlue,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Berburu Cahaya Timur',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slateTextDark,
                  ),
                ),
                Text(
                  subtext,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.slateTextMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => openEventView(context),
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 48,
                minWidth: 48,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Lanjutkan →',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
