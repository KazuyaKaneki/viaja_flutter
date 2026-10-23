enum EventValidationStatus {
  success,
  invalidCode,
  alreadyClaimed,
  outOfRange,
  eventEnded,
}

class EventValidationResult {
  final EventValidationStatus status;
  final String message;
  final int keysAwarded;
  final String? locationName;

  /// XP the server gave for this key (0 for the offline demo).
  final int xpAwarded;

  const EventValidationResult({
    required this.status,
    required this.message,
    this.keysAwarded = 0,
    this.locationName,
    this.xpAwarded = 0,
  });

  bool get isSuccess => status == EventValidationStatus.success;
}
