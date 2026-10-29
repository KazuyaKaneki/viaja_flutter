import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';

/// Look of the weather card for one part of the day and one sky condition.
class WeatherSkyStyle {
  final List<Color> gradient;
  final IconData icon;

  /// Disc behind [icon] and the soft halo around it.
  final Color iconBackground;
  final Color glow;
  final bool showStars;
  final bool showClouds;
  final bool showRain;

  const WeatherSkyStyle({
    required this.gradient,
    required this.icon,
    required this.iconBackground,
    required this.glow,
    this.showStars = false,
    this.showClouds = false,
    this.showRain = false,
  });

  static const Map<DayPhase, List<Color>> _phaseGradients = {
    DayPhase.morning: [Color(0xFFFFA77A), Color(0xFF4FB3E8)],
    DayPhase.noon: [AppColors.infoCyan, AppColors.brandBlue],
    DayPhase.afternoon: [Color(0xFFF08A4B), Color(0xFF7E57C2)],
    DayPhase.night: [Color(0xFF26346E), Color(0xFF0B1230)],
  };

  /// Colour the sky is pulled towards by each condition, and by how much.
  static const Map<WeatherCondition, (Color, double)> _conditionTints = {
    WeatherCondition.cloudy: (Color(0xFF8FA3B8), 0.45),
    WeatherCondition.rain: (Color(0xFF4A6178), 0.55),
    WeatherCondition.thunderstorm: (Color(0xFF2D3250), 0.65),
    WeatherCondition.fog: (Color(0xFF7F8FA0), 0.55),
  };

  static List<Color> _gradientFor(DayPhase phase, WeatherCondition condition) {
    final base = _phaseGradients[phase]!;
    final tint = _conditionTints[condition];
    if (tint == null) return base;
    return [for (final color in base) Color.lerp(color, tint.$1, tint.$2)!];
  }

  static IconData _iconFor(DayPhase phase, WeatherCondition condition) {
    final night = phase == DayPhase.night;
    switch (condition) {
      case WeatherCondition.clear:
        if (night) return Icons.nightlight_round;
        return phase == DayPhase.noon
            ? Icons.wb_sunny_rounded
            : Icons.wb_twilight_rounded;
      case WeatherCondition.cloudy:
        return night ? Icons.nights_stay_rounded : Icons.wb_cloudy_rounded;
      case WeatherCondition.rain:
        return Icons.umbrella_rounded;
      case WeatherCondition.thunderstorm:
        return Icons.thunderstorm_rounded;
      case WeatherCondition.fog:
        return Icons.foggy;
    }
  }

  factory WeatherSkyStyle.of(DayPhase phase, WeatherCondition condition) {
    final night = phase == DayPhase.night;
    final clear = condition == WeatherCondition.clear;
    final Color background;
    final Color glow;
    if (clear && night) {
      background = const Color(0xFF8B9CFF);
      glow = const Color(0xFFC7D2FE);
    } else if (clear) {
      background = AppColors.rewardAmber;
      glow = AppColors.rewardAmber;
    } else {
      background = AppColors.cardWhite.withValues(alpha: 0.22);
      glow = AppColors.cardWhite;
    }
    return WeatherSkyStyle(
      gradient: _gradientFor(phase, condition),
      icon: _iconFor(phase, condition),
      iconBackground: background,
      glow: glow,
      showStars:
          night &&
          (condition == WeatherCondition.clear ||
              condition == WeatherCondition.cloudy),
      showClouds: !clear,
      showRain:
          condition == WeatherCondition.rain ||
          condition == WeatherCondition.thunderstorm,
    );
  }
}

/// One "Siapkan sebelum berangkat" chip.
class WeatherTip {
  final IconData icon;
  final String label;

  const WeatherTip(this.icon, this.label);
}

/// What to bring for the weather, at most [maxTips] chips.
class WeatherAdvice {
  const WeatherAdvice._();

  static const int maxTips = 3;

  static List<WeatherTip> tips(WeatherSnapshot weather, DayPhase phase) {
    final night = phase == DayPhase.night;
    final tips = <WeatherTip>[];

    switch (weather.condition) {
      case WeatherCondition.thunderstorm:
        tips
          ..add(const WeatherTip(Icons.umbrella_outlined, 'Jas hujan'))
          ..add(const WeatherTip(Icons.warning_amber_rounded, 'Hindari lapang'))
          ..add(const WeatherTip(Icons.hiking_rounded, 'Sepatu anti-slip'));
      case WeatherCondition.rain:
        tips
          ..add(const WeatherTip(Icons.umbrella_outlined, 'Jas hujan'))
          ..add(const WeatherTip(Icons.hiking_rounded, 'Sepatu anti-slip'))
          ..add(const WeatherTip(Icons.backpack_outlined, 'Tas anti-air'));
      case WeatherCondition.fog:
        tips
          ..add(const WeatherTip(Icons.flashlight_on_outlined, 'Senter'))
          ..add(const WeatherTip(Icons.visibility_outlined, 'Jaga jarak'))
          ..add(const WeatherTip(Icons.checkroom_outlined, 'Jaket'));
      case WeatherCondition.clear:
      case WeatherCondition.cloudy:
        if (night) {
          tips
            ..add(const WeatherTip(Icons.flashlight_on_outlined, 'Senter'))
            ..add(const WeatherTip(Icons.checkroom_outlined, 'Jaket'));
        } else {
          if (weather.uvIndex >= 6) {
            tips
              ..add(const WeatherTip(Icons.wb_sunny_outlined, 'Tabir surya'))
              ..add(
                const WeatherTip(
                  Icons.face_retouching_natural_outlined,
                  'Topi',
                ),
              );
          }
          if (phase == DayPhase.morning && weather.temperature < 24) {
            tips.add(const WeatherTip(Icons.checkroom_outlined, 'Jaket'));
          }
        }
    }

    if (!night && weather.temperature >= 30) {
      tips.add(const WeatherTip(Icons.water_drop_outlined, 'Air minum'));
    }
    if (weather.rainChancePercent >= 50 &&
        weather.condition != WeatherCondition.rain &&
        weather.condition != WeatherCondition.thunderstorm) {
      tips.add(const WeatherTip(Icons.umbrella_outlined, 'Payung'));
    }
    if (tips.isEmpty) {
      tips.add(const WeatherTip(Icons.water_drop_outlined, 'Air minum'));
    }

    final seen = <String>{};
    return [
      for (final tip in tips)
        if (seen.add(tip.label)) tip,
    ].take(maxTips).toList();
  }
}

/// UV level in the WHO scale.
String uvLabel(int uv) {
  if (uv >= 11) return 'Ekstrem';
  if (uv >= 8) return 'Sangat tinggi';
  if (uv >= 6) return 'Tinggi';
  if (uv >= 3) return 'Sedang';
  return 'Rendah';
}
