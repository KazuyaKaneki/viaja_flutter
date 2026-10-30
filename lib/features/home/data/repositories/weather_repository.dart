import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/home/domain/models/weather_models.dart';

/// Current weather from Open-Meteo (free, no API key).
///
/// The position is rounded to two decimals (about 1 km) before it leaves the
/// device, so the exact spot is never sent.
class WeatherRepository {
  static const String _host = 'api.open-meteo.com';
  static const Duration _timeout = Duration(seconds: 12);

  final http.Client _client;
  final DateTime Function() _now;

  WeatherRepository({http.Client? client, DateTime Function()? now})
    : _client = client ?? http.Client(),
      _now = now ?? DateTime.now;

  static double _round2(double value) => (value * 100).round() / 100;

  Uri requestUri(LatLng position) => Uri.https(_host, '/v1/forecast', {
    'latitude': _round2(position.latitude).toString(),
    'longitude': _round2(position.longitude).toString(),
    'current': 'temperature_2m,weather_code,wind_speed_10m,uv_index',
    'daily': 'sunrise,sunset,precipitation_probability_max',
    'timezone': 'auto',
    'forecast_days': '1',
  });

  Future<WeatherSnapshot> fetch(LatLng position) async {
    final response = await _client.get(requestUri(position)).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Cuaca tidak tersedia (${response.statusCode})',
      );
    }
    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Respons cuaca tidak dikenali');
    }
    return WeatherSnapshot.fromOpenMeteo(body, fetchedAt: _now());
  }
}
