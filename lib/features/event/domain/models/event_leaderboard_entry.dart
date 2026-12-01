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
    this.totalLocations = 0,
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

  bool get hasCompletedAll => totalLocations > 0 && keysCount >= totalLocations;

  Duration? get completionDuration {
    if (claimedKeyTimes.length < totalLocations) return null;
    if (claimedKeyTimes.length < 2) {
      return claimedKeyTimes.isEmpty ? null : Duration.zero;
    }
    final sorted = List<DateTime>.from(claimedKeyTimes)..sort();
    return sorted.last.difference(sorted.first);
  }

  String? get formattedDuration {
    final duration = completionDuration;
    if (duration == null) return null;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0 && minutes > 0) {
      return '${hours}j ${minutes}m';
    } else if (hours > 0) {
      return '${hours}j 0m';
    } else {
      return '${minutes}m';
    }
  }

  String? get formattedLastClaimTime {
    final dt = lastClaimedAt;
    if (dt == null) return null;
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final m = (dt.month >= 1 && dt.month <= 12) ? months[dt.month] : '';
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} $m $h:$min';
  }

  String? get timingSubtitle {
    if (keysCount == 3) {
      return formattedDuration;
    } else if (keysCount > 0) {
      return formattedLastClaimTime;
    }
    return null;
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
