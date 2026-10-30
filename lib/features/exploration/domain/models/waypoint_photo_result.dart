/// Outcome of sending a photo of a photo waypoint to the server's AI check.
enum WaypointPhotoStatus {
  /// The AI accepted the photo; the waypoint is verified.
  approved,

  /// The photo does not show the object (see [WaypointPhotoResult.reason]).
  rejected,

  /// The AI could not be reached (no key, quota used up, network).
  unavailable,

  /// The request itself failed (outside the radius, too many tries, ...).
  error,
}

class WaypointPhotoResult {
  final WaypointPhotoStatus status;
  final String message;
  final double? confidence;
  final int? attemptsLeft;
  final bool canUseCode;

  const WaypointPhotoResult({
    required this.status,
    required this.message,
    this.confidence,
    this.attemptsLeft,
    this.canUseCode = false,
  });

  bool get isApproved => status == WaypointPhotoStatus.approved;

  factory WaypointPhotoResult.fromServer(Map<String, dynamic> data) {
    final photo = data['photo'] is Map<String, dynamic>
        ? data['photo'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final status = switch (photo['status']) {
      'approved' => WaypointPhotoStatus.approved,
      'unavailable' => WaypointPhotoStatus.unavailable,
      _ =>
        data['verified'] == true
            ? WaypointPhotoStatus.approved
            : WaypointPhotoStatus.rejected,
    };
    final reason = (photo['reason'] as String? ?? '').trim();
    return WaypointPhotoResult(
      status: status,
      message: reason.isNotEmpty
          ? reason
          : switch (status) {
              WaypointPhotoStatus.approved => 'Foto cocok.',
              WaypointPhotoStatus.unavailable =>
                'Verifikasi foto sedang tidak tersedia.',
              _ => 'Foto belum cocok. Coba foto lagi.',
            },
      confidence: (photo['confidence'] as num?)?.toDouble(),
      attemptsLeft: (data['attempts_left'] as num?)?.toInt(),
      canUseCode: data['can_use_code'] == true,
    );
  }

  factory WaypointPhotoResult.error(
    String message, {
    bool canUseCode = false,
  }) => WaypointPhotoResult(
    status: WaypointPhotoStatus.error,
    message: message,
    canUseCode: canUseCode,
  );
}
