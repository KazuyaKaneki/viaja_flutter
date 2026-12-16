import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_motion.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';
import 'package:viaja_app/features/home/presentation/providers/weather_provider.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/animated_weather_scene.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/weather_sky_style.dart';

/// Classic Home weather strip; same data as the sky card.
class HomeWeatherWidget extends ConsumerWidget {
  final bool? animate;

  const HomeWeatherWidget({super.key, this.animate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(weatherProvider).value;
    var icon = Icons.cloud_queue_rounded;
    var title = 'Mengambil cuaca…';
    var detail = 'Sebentar, kami cek langit di sekitarmu.';
    WeatherCondition? condition;
    DayPhase? phase;

    switch (state) {
      case WeatherReady(:final snapshot):
        phase = DayPhase.resolve(
          ref.watch(homeClockProvider)(),
          sunrise: snapshot.sunrise,
          sunset: snapshot.sunset,
        );
        condition = snapshot.condition;
        final city = ref.watch(weatherPlaceLabelProvider);
        icon = WeatherSkyStyle.of(phase, snapshot.condition).icon;
        title =
            '$city · ${snapshot.roundedTemperature}°C '
            '${snapshot.condition.label}';
        final tips = WeatherAdvice.tips(
          snapshot,
          phase,
        ).map((tip) => tip.label).join(', ');
        detail = 'Siapkan: $tips.';
      case WeatherNeedsLocation():
        title = 'Cuaca di sekitarmu';
        detail = 'Aktifkan lokasi untuk melihat cuaca.';
      case WeatherUnavailable():
        title = 'Cuaca belum tersedia';
        detail = 'Periksa koneksi internet, lalu coba lagi.';
      case null:
        break;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? const Color(0xFF0F223A)
            : const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.isDarkMode
              ? const Color(0xFF1E3A5F)
              : const Color(0xFFBAE6FD),
        ),
      ),
      child: AnimatedSwitcher(
        duration: AppMotion.isReducedMotion(context)
            ? const Duration(milliseconds: 120)
            : AppMotion.tabDuration,
        switchInCurve: AppMotion.easeOut,
        switchOutCurve: AppMotion.easeOut,
        child: Row(
          key: ValueKey('classic-weather-$title'),
          children: [
            if (condition != null && phase != null)
              AnimatedWeatherBadge(
                icon: icon,
                condition: condition,
                phase: phase,
                backgroundColor: context.isDarkMode
                    ? const Color(0xFF38BDF8).withValues(alpha: 0.16)
                    : const Color(0xFFE0F2FE),
                glow: const Color(0xFF38BDF8),
                iconColor: context.isDarkMode
                    ? const Color(0xFF38BDF8)
                    : const Color(0xFF0284C7),
                size: 40,
                iconSize: 24,
                animate: animate,
              )
            else
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? const Color(0xFF38BDF8).withValues(alpha: 0.16)
                      : const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: context.isDarkMode
                      ? const Color(0xFF38BDF8)
                      : const Color(0xFF0284C7),
                  size: 24,
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: context.isDarkMode
                          ? const Color(0xFF7DD3FC)
                          : const Color(0xFF0369A1),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: context.isDarkMode
                          ? context.textSecondary
                          : const Color(0xFF0284C7),
                    ),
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
