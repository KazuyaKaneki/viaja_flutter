class ExplorationCheckInRecord {
  final String id;
  final String destinationId;
  final String destinationName;
  final DateTime checkedInAt;
  final int xpEarned;
  final double latitude;
  final double longitude;
  final bool hasMission;
  final bool isMissionCompleted;

  const ExplorationCheckInRecord({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.checkedInAt,
    required this.xpEarned,
    required this.latitude,
    required this.longitude,
    this.hasMission = false,
    this.isMissionCompleted = false,
  });

  ExplorationCheckInRecord copyWith({
    String? id,
    String? destinationId,
    String? destinationName,
    DateTime? checkedInAt,
    int? xpEarned,
    double? latitude,
    double? longitude,
    bool? hasMission,
    bool? isMissionCompleted,
  }) {
    return ExplorationCheckInRecord(
      id: id ?? this.id,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      checkedInAt: checkedInAt ?? this.checkedInAt,
      xpEarned: xpEarned ?? this.xpEarned,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      hasMission: hasMission ?? this.hasMission,
      isMissionCompleted: isMissionCompleted ?? this.isMissionCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'checkedInAt': checkedInAt.toIso8601String(),
      'xpEarned': xpEarned,
      'latitude': latitude,
      'longitude': longitude,
      'hasMission': hasMission,
      'isMissionCompleted': isMissionCompleted,
    };
  }

  factory ExplorationCheckInRecord.fromJson(Map<String, dynamic> json) {
    return ExplorationCheckInRecord(
      id: json['id'] as String,
      destinationId: json['destinationId'] as String,
      destinationName: json['destinationName'] as String,
      checkedInAt: DateTime.parse(json['checkedInAt'] as String),
      xpEarned: (json['xpEarned'] as num).toInt(),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      hasMission: json['hasMission'] as bool? ?? false,
      isMissionCompleted: json['isMissionCompleted'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExplorationCheckInRecord &&
        other.id == id &&
        other.destinationId == destinationId &&
        other.destinationName == destinationName &&
        other.checkedInAt == checkedInAt &&
        other.xpEarned == xpEarned &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.hasMission == hasMission &&
        other.isMissionCompleted == isMissionCompleted;
  }

  @override
  int get hashCode => Object.hash(
        id,
        destinationId,
        destinationName,
        checkedInAt,
        xpEarned,
        latitude,
        longitude,
        hasMission,
        isMissionCompleted,
      );
}
