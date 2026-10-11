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

  const EventValidationResult({
    required this.status,
    required this.message,
    this.keysAwarded = 0,
    this.locationName,
  });

  bool get isSuccess => status == EventValidationStatus.success;
}
