import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class HomeWeatherSkyCard extends StatelessWidget {
  final String city;
  final int temperature;
  final String condition;
  final int uvIndex;
  final List<(IconData, String)> tips;

  const HomeWeatherSkyCard({
    super.key,
    this.city = 'Semarang',
    this.temperature = 31,
    this.condition = 'Cerah',
    this.uvIndex = 8,
    this.tips = const [
      (Icons.wb_sunny_outlined, 'Tabir surya'),
      (Icons.water_drop_outlined, 'Air minum'),
      (Icons.face_retouching_natural_outlined, 'Topi'),
    ],
  });

  static const int _uvMax = 11;

  String get _uvLabel {
    if (uvIndex >= 8) return 'Tinggi';
    if (uvIndex >= 6) return 'Sedang';
    return 'Rendah';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('home-weather-sky-card'),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.infoCyan, AppColors.brandBlue],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned(
              right: -26,
              top: -26,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.rewardAmber.withValues(alpha: 0.35),
                ),
              ),
            ),
            Positioned(
              right: 14,
              top: 12,
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.rewardAmber,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.rewardAmber.withValues(alpha: 0.6),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.wb_sunny_rounded,
                  size: 32,
                  color: AppColors.cardWhite,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.cardWhite,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$city · $condition',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$temperature°',
                    style: GoogleFonts.poppins(
                      fontSize: 46,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: AppColors.cardWhite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'UV $uvIndex · $_uvLabel',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _UvMeter(value: uvIndex, max: _uvMax),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Siapkan sebelum berangkat',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.cardWhite.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tip in tips)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardWhite.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.cardWhite.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                tip.$1,
                                size: 14,
                                color: AppColors.cardWhite,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tip.$2,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.cardWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UvMeter extends StatelessWidget {
  final int value;
  final int max;

  const _UvMeter({required this.value, required this.max});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= max; i++) ...[
          if (i > 1) const SizedBox(width: 2),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: i <= value
                    ? (i >= 8
                          ? AppColors.streakOrange
                          : i >= 6
                          ? AppColors.rewardAmber
                          : AppColors.successGreen)
                    : AppColors.cardWhite.withValues(alpha: 0.25),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
