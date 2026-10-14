enum ContributorDestinationStatus {
  active,
  pending,
  draft,
}

enum ContributorEventType {
  openTrip,
  expedition,
  privateTrip,
}

enum ContributorEventStatus {
  active,
  inProgress,
  completed,
}

class ContributorDestination {
  final String id;
  final String title;
  final String category;
  final String difficulty;
  final String region;
  final ContributorDestinationStatus status;
  final int viewsCount;
  final int bookmarksCount;
  final double rating;
  final int reviewsCount;
  final double distanceKm;
  final int elevationMdpl;
  final int poiCount;
  final String submissionTime;
  final String imagePath;
  final String? curationNotice;

  const ContributorDestination({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.region,
    required this.status,
    this.viewsCount = 0,
    this.bookmarksCount = 0,
    this.rating = 5.0,
    this.reviewsCount = 0,
    required this.distanceKm,
    required this.elevationMdpl,
    this.poiCount = 4,
    this.submissionTime = '',
    required this.imagePath,
    this.curationNotice,
  });

  ContributorDestination copyWith({
    String? id,
    String? title,
    String? category,
    String? difficulty,
    String? region,
    ContributorDestinationStatus? status,
    int? viewsCount,
    int? bookmarksCount,
    double? rating,
    int? reviewsCount,
    double? distanceKm,
    int? elevationMdpl,
    int? poiCount,
    String? submissionTime,
    String? imagePath,
    String? curationNotice,
  }) {
    return ContributorDestination(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      region: region ?? this.region,
      status: status ?? this.status,
      viewsCount: viewsCount ?? this.viewsCount,
      bookmarksCount: bookmarksCount ?? this.bookmarksCount,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      distanceKm: distanceKm ?? this.distanceKm,
      elevationMdpl: elevationMdpl ?? this.elevationMdpl,
      poiCount: poiCount ?? this.poiCount,
      submissionTime: submissionTime ?? this.submissionTime,
      imagePath: imagePath ?? this.imagePath,
      curationNotice: curationNotice ?? this.curationNotice,
    );
  }
}

class ContributorEvent {
  final String id;
  final String title;
  final ContributorEventType type;
  final ContributorEventStatus status;
  final String startDate;
  final String endDate;
  final String meetingPoint;
  final String region;
  final String imagePath;
  final int participantsCount;
  final int maxParticipants;
  final String briefingTime;

  const ContributorEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.meetingPoint,
    required this.region,
    required this.imagePath,
    this.participantsCount = 12,
    this.maxParticipants = 20,
    this.briefingTime = '16:30 WIB Hari Ini',
  });

  ContributorEvent copyWith({
    String? id,
    String? title,
    ContributorEventType? type,
    ContributorEventStatus? status,
    String? startDate,
    String? endDate,
    String? meetingPoint,
    String? region,
    String? imagePath,
    int? participantsCount,
    int? maxParticipants,
    String? briefingTime,
  }) {
    return ContributorEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      region: region ?? this.region,
      imagePath: imagePath ?? this.imagePath,
      participantsCount: participantsCount ?? this.participantsCount,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      briefingTime: briefingTime ?? this.briefingTime,
    );
  }
}

class ContributorMissionVerification {
  final String id;
  final String missionNumber;
  final String title;
  final String requirement;
  final int rewardXp;
  final String badgeReward;
  final String explorerName;
  final String explorerUsername;
  final String explorerAvatar;
  final String timeAgo;
  final String proofPhotoPath;
  final bool isApproved;
  final bool isRejected;

  const ContributorMissionVerification({
    required this.id,
    required this.missionNumber,
    required this.title,
    required this.requirement,
    required this.rewardXp,
    required this.badgeReward,
    required this.explorerName,
    required this.explorerUsername,
    required this.explorerAvatar,
    required this.timeAgo,
    required this.proofPhotoPath,
    this.isApproved = false,
    this.isRejected = false,
  });

  ContributorMissionVerification copyWith({
    String? id,
    String? missionNumber,
    String? title,
    String? requirement,
    int? rewardXp,
    String? badgeReward,
    String? explorerName,
    String? explorerUsername,
    String? explorerAvatar,
    String? timeAgo,
    String? proofPhotoPath,
    bool? isApproved,
    bool? isRejected,
  }) {
    return ContributorMissionVerification(
      id: id ?? this.id,
      missionNumber: missionNumber ?? this.missionNumber,
      title: title ?? this.title,
      requirement: requirement ?? this.requirement,
      rewardXp: rewardXp ?? this.rewardXp,
      badgeReward: badgeReward ?? this.badgeReward,
      explorerName: explorerName ?? this.explorerName,
      explorerUsername: explorerUsername ?? this.explorerUsername,
      explorerAvatar: explorerAvatar ?? this.explorerAvatar,
      timeAgo: timeAgo ?? this.timeAgo,
      proofPhotoPath: proofPhotoPath ?? this.proofPhotoPath,
      isApproved: isApproved ?? this.isApproved,
      isRejected: isRejected ?? this.isRejected,
    );
  }
}

class ContributorParticipant {
  final String id;
  final String name;
  final String code;
  final String gender;
  final String tent;

  const ContributorParticipant({
    required this.id,
    required this.name,
    required this.code,
    required this.gender,
    required this.tent,
  });
}

class ContributorPoi {
  final String id;
  final String name;
  final String type;
  final int elevationMdpl;
  final double lat;
  final double lng;
  final bool isPrimary;

  const ContributorPoi({
    required this.id,
    required this.name,
    required this.type,
    required this.elevationMdpl,
    required this.lat,
    required this.lng,
    this.isPrimary = false,
  });
}
