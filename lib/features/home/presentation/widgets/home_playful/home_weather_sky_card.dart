import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';
import 'package:viaja_app/features/home/presentation/providers/home_clock_provider.dart';
import 'package:viaja_app/features/home/presentation/providers/weather_provider.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/weather_sky_style.dart';

/// Weather at the user's position, drawn for the part of the day and the sky.
class HomeWeatherSkyCard extends ConsumerWidget {
  const HomeWeatherSkyCard({super.key});

  static const double _minHeight = 168;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);
    final state = weather.value;

    if (state == null) {
      return const _SkyShell(
        key: ValueKey('home-weather-sky-card'),
        gradient: [AppColors.infoCyan, AppColors.brandBlue],
        child: _PlaceholderBody(
          title: 'Mengambil cuaca…',
          message: 'Sebentar, kami cek langit di sekitarmu.',
        ),
      );
    }

    return switch (state) {
      WeatherNeedsLocation() => _SkyShell(
        key: const ValueKey('home-weather-sky-card'),
        gradient: const [AppColors.infoCyan, AppColors.brandBlue],
        child: _PlaceholderBody(
          title: 'Cuaca di sekitarmu',
          message: 'Aktifkan lokasi untuk melihat cuaca dan saran perjalanan.',
          actionLabel: 'Aktifkan lokasi',
          onAction: () =>
              ref.read(userLocationProvider.notifier).requestAccess(),
        ),
      ),
      WeatherUnavailable() => _SkyShell(
        key: const ValueKey('home-weather-sky-card'),
        gradient: const [AppColors.infoCyan, AppColors.brandBlue],
        child: _PlaceholderBody(
          title: 'Cuaca belum tersedia',
          message: 'Periksa koneksi internet, lalu coba lagi.',
          actionLabel: 'Coba lagi',
          onAction: () => ref.invalidate(weatherProvider),
        ),
      ),
      WeatherReady(:final snapshot, :final isStale) => _WeatherBody(
        snapshot: snapshot,
        isStale: isStale,
        city: ref.watch(weatherPlaceLabelProvider),
        now: ref.watch(homeClockProvider)(),
      ),
    };
  }
}

class _WeatherBody extends StatelessWidget {
  final WeatherSnapshot snapshot;
  final bool isStale;
  final String city;
  final DateTime now;

  const _WeatherBody({
    required this.snapshot,
    required this.isStale,
    required this.city,
    required this.now,
  });

  static const int _uvMax = 11;

  @override
  Widget build(BuildContext context) {
    final phase = DayPhase.resolve(
      now,
      sunrise: snapshot.sunrise,
      sunset: snapshot.sunset,
    );
    final style = WeatherSkyStyle.of(phase, snapshot.condition);
    final tips = WeatherAdvice.tips(snapshot, phase);
    final showUv = phase != DayPhase.night && snapshot.roundedUv >= 1;

    return _SkyShell(
      key: const ValueKey('home-weather-sky-card'),
      gradient: style.gradient,
      glow: style.glow,
      decor: _SkyDecor(style: style),
      icon: style.icon,
      iconBackground: style.iconBackground,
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
              Flexible(
                child: Text(
                  '$city · ${snapshot.condition.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardWhite,
                  ),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${snapshot.roundedTemperature}°',
                style: GoogleFonts.poppins(
                  fontSize: 46,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: AppColors.cardWhite,
                ),
              ),
              const SizedBox(width: 10),
              _Pill(
                key: const ValueKey('home-weather-phase'),
                label: phase.label,
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (showUv)
            Row(
              children: [
                Text(
                  'UV ${snapshot.roundedUv} · ${uvLabel(snapshot.roundedUv)}',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _UvMeter(value: snapshot.roundedUv, max: _uvMax),
                ),
              ],
            )
          else
            Text(
              'Hujan ${snapshot.rainChancePercent}% · '
              'Angin ${snapshot.windKmh.round()} km/j',
              key: const ValueKey('home-weather-rain-wind'),
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
          const SizedBox(height: 12),
          Text(
            isStale
                ? 'Data terakhir ${_clock(snapshot.fetchedAt)} · '
                      'Siapkan sebelum berangkat'
                : 'Siapkan sebelum berangkat',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.cardWhite.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final tip in tips) _TipChip(tip: tip)],
          ),
        ],
      ),
    );
  }

  static String _clock(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

/// Gradient card with the sky icon in the corner; [child] is its content.
class _SkyShell extends StatelessWidget {
  final List<Color> gradient;
  final Widget child;
  final Widget? decor;
  final Color glow;
  final IconData? icon;
  final Color? iconBackground;

  const _SkyShell({
    super.key,
    required this.gradient,
    required this.child,
    this.decor,
    this.glow = AppColors.cardWhite,
    this.icon,
    this.iconBackground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient.last.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HomeWeatherSkyCard._minHeight,
          ),
          child: Stack(
            children: [
              if (icon != null)
                Positioned(
                  right: -26,
                  top: -26,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: glow.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              if (decor != null) Positioned.fill(child: decor!),
              if (icon != null)
                Positioned(
                  right: 14,
                  top: 12,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconBackground,
                      boxShadow: [
                        BoxShadow(
                          color: glow.withValues(alpha: 0.5),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 32, color: AppColors.cardWhite),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Still decoration for the sky: stars, clouds and rain streaks.
class _SkyDecor extends StatelessWidget {
  final WeatherSkyStyle style;

  const _SkyDecor({required this.style});

  static const List<(double, double, double)> _stars = [
    (0.50, 0.12, 3),
    (0.62, 0.30, 2),
    (0.72, 0.08, 2.5),
    (0.40, 0.34, 2),
    (0.88, 0.40, 3),
    (0.56, 0.62, 2),
    (0.80, 0.72, 2.5),
  ];

  static const List<(double, double, double, double)> _clouds = [
    (0.50, 0.58, 76, 26),
    (0.66, 0.46, 96, 30),
    (0.78, 0.66, 70, 24),
  ];

  static const List<(double, double)> _rain = [
    (0.46, 0.50),
    (0.54, 0.68),
    (0.62, 0.54),
    (0.70, 0.74),
    (0.78, 0.52),
    (0.86, 0.70),
    (0.92, 0.56),
  ];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final height = box.maxHeight;
          return Stack(
            children: [
              if (style.showStars)
                for (final star in _stars)
                  Positioned(
                    left: width * star.$1,
                    top: height * star.$2,
                    child: Container(
                      width: star.$3,
                      height: star.$3,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardWhite.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
              if (style.showClouds)
                for (final cloud in _clouds)
                  Positioned(
                    left: width * cloud.$1,
                    top: height * cloud.$2,
                    child: Container(
                      width: cloud.$3,
                      height: cloud.$4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(cloud.$4),
                        color: AppColors.cardWhite.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
              if (style.showRain)
                for (final drop in _rain)
                  Positioned(
                    left: width * drop.$1,
                    top: height * drop.$2,
                    child: Transform.rotate(
                      angle: 0.35,
                      child: Container(
                        width: 2,
                        height: 14,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: AppColors.cardWhite.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;

  const _Pill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.cardWhite.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.cardWhite.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.cardWhite,
        ),
      ),
    );
  }
}

class _TipChip extends StatelessWidget {
  final WeatherTip tip;

  const _TipChip({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.cardWhite.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.cardWhite.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tip.icon, size: 14, color: AppColors.cardWhite),
          const SizedBox(width: 4),
          Text(
            tip.label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.cardWhite,
            ),
          ),
        ],
      ),
    );
  }
}

/// Body for the loading, no-location and failed states.
class _PlaceholderBody extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _PlaceholderBody({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.cloud_queue_rounded,
              size: 18,
              color: AppColors.cardWhite,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.cardWhite,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 12,
            height: 1.4,
            color: AppColors.cardWhite.withValues(alpha: 0.9),
          ),
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: 14),
          Material(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  actionLabel!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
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
