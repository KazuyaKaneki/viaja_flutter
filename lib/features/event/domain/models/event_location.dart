enum EventKeyStatus {
  available,
  claimed,
  locked,
}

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
  });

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
    );
  }
}
