/// Sky condition shown on the Home weather card.
enum WeatherCondition {
  clear('Cerah'),
  cloudy('Berawan'),
  rain('Hujan'),
  thunderstorm('Badai petir'),
  fog('Berkabut');

  final String label;

  const WeatherCondition(this.label);

  /// From a WMO weather interpretation code, as sent by Open-Meteo.
  static WeatherCondition fromWmoCode(int code) {
    if (code == 0 || code == 1) return WeatherCondition.clear;
    if (code == 45 || code == 48) return WeatherCondition.fog;
    if (code >= 95) return WeatherCondition.thunderstorm;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return WeatherCondition.rain;
    }
    return WeatherCondition.cloudy;
  }
}

/// Part of the day at the user's position.
enum DayPhase {
  morning('Pagi'),
  noon('Siang'),
  afternoon('Sore'),
  night('Malam');

  final String label;

  const DayPhase(this.label);

  static const int _noonStartMinute = 10 * 60;
  static const int _afternoonStartMinute = 15 * 60 + 30;
  static const int _duskMinutes = 30;
  static const int _fallbackSunriseMinute = 5 * 60 + 30;
  static const int _fallbackSunsetMinute = 18 * 60;

  static int _minuteOfDay(DateTime time) => time.hour * 60 + time.minute;

  /// Morning runs from sunrise to 10:00, noon to 15:30, the afternoon to
  /// 30 minutes after sunset (dusk); the rest is night. Without sun times
  /// 05:30 and 18:00 are used.
  static DayPhase resolve(DateTime now, {DateTime? sunrise, DateTime? sunset}) {
    final minute = _minuteOfDay(now);
    final rise = sunrise == null
        ? _fallbackSunriseMinute
        : _minuteOfDay(sunrise);
    final set = sunset == null ? _fallbackSunsetMinute : _minuteOfDay(sunset);
    if (minute < rise) return DayPhase.night;
    if (minute < _noonStartMinute) return DayPhase.morning;
    if (minute < _afternoonStartMinute) return DayPhase.noon;
    if (minute < set + _duskMinutes) return DayPhase.afternoon;
    return DayPhase.night;
  }
}

/// Current weather at a position.
class WeatherSnapshot {
  final double temperature;
  final WeatherCondition condition;
  final double uvIndex;
  final int rainChancePercent;
  final double windKmh;
  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime fetchedAt;

  const WeatherSnapshot({
    required this.temperature,
    required this.condition,
    required this.uvIndex,
    required this.rainChancePercent,
    required this.windKmh,
    required this.fetchedAt,
    this.sunrise,
    this.sunset,
  });

  int get roundedTemperature => temperature.round();

  int get roundedUv => uvIndex.round();

  /// Open-Meteo `forecast` response with `current` and `daily` blocks.
  factory WeatherSnapshot.fromOpenMeteo(
    Map<String, dynamic> json, {
    required DateTime fetchedAt,
  }) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Respons cuaca tidak dikenali');
    }
    final daily = json['daily'];

    double number(Object? value) => value is num ? value.toDouble() : 0;

    T? first<T>(String key) {
      final list = daily is Map<String, dynamic> ? daily[key] : null;
      if (list is List && list.isNotEmpty && list.first is T) {
        return list.first as T;
      }
      return null;
    }

    DateTime? time(String key) {
      final text = first<String>(key);
      return text == null ? null : DateTime.tryParse(text);
    }

    return WeatherSnapshot(
      temperature: number(current['temperature_2m']),
      condition: WeatherCondition.fromWmoCode(
        (current['weather_code'] as num?)?.toInt() ?? 3,
      ),
      uvIndex: number(current['uv_index']),
      windKmh: number(current['wind_speed_10m']),
      rainChancePercent: (first<num>('precipitation_probability_max') ?? 0)
          .toInt(),
      sunrise: time('sunrise'),
      sunset: time('sunset'),
      fetchedAt: fetchedAt,
    );
  }
}
