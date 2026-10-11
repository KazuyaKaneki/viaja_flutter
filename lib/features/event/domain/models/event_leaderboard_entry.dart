class EventLeaderboardEntry {
  final int rank;
  final String name;
  final String initials;
  final String? avatarAsset;
  final int keysCount;
  final int locationsCompleted;
  final int totalLocations;
  final bool isCurrentUser;
  final int explorerOrder;
  final List<DateTime> claimedKeyTimes;

  const EventLeaderboardEntry({
    required this.rank,
    required this.name,
    required this.initials,
    this.avatarAsset,
    required this.keysCount,
    required this.locationsCompleted,
    this.totalLocations = 3,
    this.isCurrentUser = false,
    this.explorerOrder = 999,
    this.claimedKeyTimes = const [],
  });

  DateTime? get firstClaimedAt {
    if (claimedKeyTimes.isEmpty) return null;
    final sorted = List<DateTime>.from(claimedKeyTimes)..sort();
    return sorted.first;
  }

  DateTime? get lastClaimedAt {
    if (claimedKeyTimes.isEmpty) return null;
    final sorted = List<DateTime>.from(claimedKeyTimes)..sort();
    return sorted.last;
  }

  DateTime? get claimedAt => lastClaimedAt;

  Duration? get completionDuration {
    if (claimedKeyTimes.length < 3) return null;
    final sorted = List<DateTime>.from(claimedKeyTimes)..sort();
    return sorted.last.difference(sorted.first);
  }

  EventLeaderboardEntry copyWith({
    int? rank,
    String? name,
    String? initials,
    String? avatarAsset,
    int? keysCount,
    int? locationsCompleted,
    int? totalLocations,
    bool? isCurrentUser,
    int? explorerOrder,
    List<DateTime>? claimedKeyTimes,
  }) {
    return EventLeaderboardEntry(
      rank: rank ?? this.rank,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      keysCount: keysCount ?? this.keysCount,
      locationsCompleted: locationsCompleted ?? this.locationsCompleted,
      totalLocations: totalLocations ?? this.totalLocations,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
      explorerOrder: explorerOrder ?? this.explorerOrder,
      claimedKeyTimes: claimedKeyTimes ?? this.claimedKeyTimes,
    );
  }
}
