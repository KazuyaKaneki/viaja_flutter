/// How the user proved presence: live GPS, or scanning the destination's
/// QR plakat (the server still checks GPS and radius).
enum CheckInMethod { gps, qr }

class CheckInResult {
  /// Asia/Jakarta (WIB) is UTC+7 all year, without daylight saving.
  static const Duration wibOffset = Duration(hours: 7);

  final String destinationName;
  final int xpAwarded;
  final int? newTotalXp;
  final DateTime checkedInAt;
  final int? distanceMeters;
  final bool alreadyAwardedToday;
  final String message;

  const CheckInResult({
    required this.destinationName,
    required this.xpAwarded,
    required this.checkedInAt,
    this.newTotalXp,
    this.distanceMeters,
    this.alreadyAwardedToday = false,
    this.message = '',
  });

  /// "HH:mm" in WIB, as shown next to "WIB" in the UI.
  String get wibTimeLabel {
    final wib = checkedInAt.toUtc().add(wibOffset);
    final hour = wib.hour.toString().padLeft(2, '0');
    final minute = wib.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static int? _readInt(dynamic value) {
    if (value is num) return value.round();
    if (value is String) return num.tryParse(value)?.round();
    return null;
  }

  factory CheckInResult.fromJson(
    Map<String, dynamic> data, {
    String message = '',
  }) {
    final time = data['check_in_time'];
    return CheckInResult(
      destinationName: data['destination_name']?.toString() ?? '',
      xpAwarded: _readInt(data['xp_awarded']) ?? 0,
      newTotalXp: _readInt(data['new_total_xp']),
      checkedInAt:
          (time is String ? DateTime.tryParse(time) : null) ?? DateTime.now(),
      distanceMeters: _readInt(data['distance_m']),
      alreadyAwardedToday: data['already_awarded_today'] == true,
      message: message,
    );
  }
}

/// One destination in the server's check-in history for a day.
class CheckInHistoryEntry {
  final int destinationServerId;
  final String destinationName;
  final DateTime firstCheckedInAt;
  final int checkInCount;
  final int xpAwarded;

  const CheckInHistoryEntry({
    required this.destinationServerId,
    required this.destinationName,
    required this.firstCheckedInAt,
    this.checkInCount = 1,
    this.xpAwarded = 0,
  });

  String get wibTimeLabel => CheckInResult(
    destinationName: destinationName,
    xpAwarded: xpAwarded,
    checkedInAt: firstCheckedInAt,
  ).wibTimeLabel;

  factory CheckInHistoryEntry.fromJson(Map<String, dynamic> json) {
    final time = json['first_checked_in_at'];
    return CheckInHistoryEntry(
      destinationServerId: CheckInResult._readInt(json['destination_id']) ?? 0,
      destinationName: json['destination_name']?.toString() ?? '',
      firstCheckedInAt:
          (time is String ? DateTime.tryParse(time) : null) ?? DateTime.now(),
      checkInCount: CheckInResult._readInt(json['check_in_count']) ?? 1,
      xpAwarded: CheckInResult._readInt(json['xp_awarded']) ?? 0,
    );
  }
}

class CheckInFailure implements Exception {
  final String message;

  const CheckInFailure(this.message);

  @override
  String toString() => 'CheckInFailure: $message';
}
