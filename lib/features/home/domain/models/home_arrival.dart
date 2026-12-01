class HomeArrival {
  final String destinationId;
  final String destinationName;
  final String photoAsset;
  final int xpReward;
  final String distanceLabel;
  final String travelLabel;
  final String openUntilLabel;
  final bool isAtDestination;
  final bool isCheckedIn;

  const HomeArrival({
    required this.destinationId,
    required this.destinationName,
    required this.photoAsset,
    required this.xpReward,
    this.distanceLabel = '',
    this.travelLabel = '',
    this.openUntilLabel = '',
    this.isAtDestination = false,
    this.isCheckedIn = false,
  });

  const HomeArrival.empty()
    : destinationId = '',
      destinationName = '',
      photoAsset = '',
      xpReward = 0,
      distanceLabel = '',
      travelLabel = '',
      openUntilLabel = '',
      isAtDestination = false,
      isCheckedIn = false;

  bool get canCheckIn => isAtDestination && !isCheckedIn;

  HomeArrival copyWith({
    String? destinationId,
    String? destinationName,
    String? photoAsset,
    int? xpReward,
    String? distanceLabel,
    String? travelLabel,
    String? openUntilLabel,
    bool? isAtDestination,
    bool? isCheckedIn,
  }) {
    return HomeArrival(
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      photoAsset: photoAsset ?? this.photoAsset,
      xpReward: xpReward ?? this.xpReward,
      distanceLabel: distanceLabel ?? this.distanceLabel,
      travelLabel: travelLabel ?? this.travelLabel,
      openUntilLabel: openUntilLabel ?? this.openUntilLabel,
      isAtDestination: isAtDestination ?? this.isAtDestination,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }
}
