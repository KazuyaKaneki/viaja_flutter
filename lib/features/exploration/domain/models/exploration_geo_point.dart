class ExplorationGeoPoint {
  final double latitude;
  final double longitude;
  final String? label;

  const ExplorationGeoPoint({
    required this.latitude,
    required this.longitude,
    this.label,
  });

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
