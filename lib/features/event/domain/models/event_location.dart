enum EventKeyStatus { available, claimed, locked }

class EventClueItem {
  final int number;
  final String title;
  final String description;
  final String? highlightText;

  const EventClueItem({
    required this.number,
    required this.title,
    required this.description,
    this.highlightText,
  });
}

class EventLocation {
  final String id;
  final String name;
  final String region;
  final String hint;
  final String photoAsset;
  final EventKeyStatus status;
  final int orderIndex;
  final int totalLocations;
  final List<EventClueItem> clues;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final String spotLabel;
  final DateTime? claimedAt;

  const EventLocation({
    required this.id,
    required this.name,
    required this.region,
    required this.hint,
    required this.photoAsset,
    required this.status,
    required this.orderIndex,
    required this.totalLocations,
    this.clues = const [],
    this.latitude = 0,
    this.longitude = 0,
    this.radiusMeters = 100,
    this.spotLabel = '',
    this.claimedAt,
  });

  bool get hasCoordinates => latitude != 0 || longitude != 0;

  bool get isClaimed => status == EventKeyStatus.claimed;

  EventLocation copyWith({
    String? id,
    String? name,
    String? region,
    String? hint,
    String? photoAsset,
    EventKeyStatus? status,
    int? orderIndex,
    int? totalLocations,
    List<EventClueItem>? clues,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    String? spotLabel,
    DateTime? claimedAt,
  }) {
    return EventLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      region: region ?? this.region,
      hint: hint ?? this.hint,
      photoAsset: photoAsset ?? this.photoAsset,
      status: status ?? this.status,
      orderIndex: orderIndex ?? this.orderIndex,
      totalLocations: totalLocations ?? this.totalLocations,
      clues: clues ?? this.clues,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      spotLabel: spotLabel ?? this.spotLabel,
      claimedAt: claimedAt ?? this.claimedAt,
    );
  }
}
