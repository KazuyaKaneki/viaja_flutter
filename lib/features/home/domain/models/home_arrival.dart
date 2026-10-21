class HomeArrival {
  final String destinationId;
  final String destinationName;
  final String photoAsset;
  final int xpReward;
  final bool isAtDestination;
  final bool isCheckedIn;

  const HomeArrival({
    required this.destinationId,
    required this.destinationName,
    required this.photoAsset,
    required this.xpReward,
    this.isAtDestination = true,
    this.isCheckedIn = false,
  });

  bool get canCheckIn => isAtDestination && !isCheckedIn;

  HomeArrival copyWith({
    String? destinationId,
    String? destinationName,
    String? photoAsset,
    int? xpReward,
    bool? isAtDestination,
    bool? isCheckedIn,
  }) {
    return HomeArrival(
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      photoAsset: photoAsset ?? this.photoAsset,
      xpReward: xpReward ?? this.xpReward,
      isAtDestination: isAtDestination ?? this.isAtDestination,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }
}
