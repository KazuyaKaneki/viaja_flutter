class ExplorationGeoPoint {
  final double latitude;
  final double longitude;
  final String? label;

  const ExplorationGeoPoint({
    required this.latitude,
    required this.longitude,
    this.label,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      if (label != null) 'label': label,
    };
  }

  factory ExplorationGeoPoint.fromJson(Map<String, dynamic> json) {
    return ExplorationGeoPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      label: json['label'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExplorationGeoPoint &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(latitude, longitude, label);
}
