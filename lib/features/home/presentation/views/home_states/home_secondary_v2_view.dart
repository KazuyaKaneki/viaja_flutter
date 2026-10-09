import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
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

class HomeSecondaryV2View extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const HomeHeaderWidget(),
          _buildArrivedDestinationCard(context),
          _buildCompactEventBanner(),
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
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildArrivedDestinationCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF86EFAC), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1516A34A),
            blurRadius: 10,
            offset: Offset(0, 4),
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
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 12, color: Color(0xFF15803D)),
                          const SizedBox(width: 4),
                          Text(
                            'Di lokasi',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF15803D),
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
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Check-in sekarang dan raih +150 XP. Streak jadi 6 hari.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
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
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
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

  Widget _buildCompactEventBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0F2FE)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.flash_on_rounded,
              color: Color(0xFF0284C7),
              size: 20,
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
                    color: const Color(0xFF0369A1),
                  ),
                ),
                Text(
                  '3/8 lokasi · sisa 02:30:00',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Lanjutkan →',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.buttonBlue,
            ),
          ),
        ],
      ),
    );
  }
}
