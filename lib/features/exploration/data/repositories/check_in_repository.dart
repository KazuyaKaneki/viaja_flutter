import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/exploration/domain/models/check_in_result.dart';

class CheckInRepository {
  static const String networkErrorMessage =
      'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.';
  static const String sessionExpiredMessage =
      'Sesi kamu berakhir. Silakan masuk kembali.';

  final ApiClient _client;

  CheckInRepository(this._client);

  /// Sends a GPS check-in. The server re-checks accuracy, mock location and
  /// distance, then awards XP once per destination per day (WIB).
  Future<CheckInResult> checkIn({
    required int destinationServerId,
    required LocationFix fix,
    CheckInMethod method = CheckInMethod.gps,
    String? code,
  }) async {
    final dynamic response;
    try {
      response = await _client.post(
        ApiConstants.gamificationCheckIn,
        body: {
          'destination_id': destinationServerId,
          'latitude': fix.latitude,
          'longitude': fix.longitude,
          'accuracy_m': fix.accuracyMeters ?? 0,
          'is_mocked': fix.isMocked,
          'method': method.name,
          'code': ?code,
        },
      );
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        throw const CheckInFailure(sessionExpiredMessage);
      }
      throw CheckInFailure(error.message);
    } catch (_) {
      throw const CheckInFailure(networkErrorMessage);
    }

    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const CheckInFailure('Respons check-in tidak dikenali.');
    }
    final message = response['message'];
    return CheckInResult.fromJson(
      data,
      message: message is String ? message : '',
    );
  }

  /// Check-ins of the signed-in user today (WIB), one entry per destination.
  /// Throws [ApiException] or a network error; callers treat it as offline.
  Future<List<CheckInHistoryEntry>> fetchToday() async {
    final response = await _client.get(ApiConstants.gamificationCheckIns);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    final list = data is Map<String, dynamic> ? data['check_ins'] : null;
    if (list is! List) {
      throw const FormatException('Respons riwayat check-in tidak dikenali');
    }
    return [
      for (final item in list.whereType<Map<String, dynamic>>())
        CheckInHistoryEntry.fromJson(item),
    ];
  }
}

final checkInRepositoryProvider = Provider<CheckInRepository>((ref) {
  return CheckInRepository(ref.watch(apiClientProvider));
});
