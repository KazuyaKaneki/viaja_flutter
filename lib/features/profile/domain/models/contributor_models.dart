enum ContributorDestinationStatus {
  active,
  pending,
  draft,
  approved,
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
  final String openingHours;
  final String ticketPrice;
  final String accessTime;
  final String entryRoute;
  final List<String> facilities;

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
    this.openingHours = '06:30 - 17:00 WIB',
    this.ticketPrice = 'Rp 50.000',
    this.accessTime = '5 mnt Jalan Kaki',
    this.entryRoute = 'Rute ke Gerbang Utama • 350 m dari parkir',
    this.facilities = const [],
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
    String? openingHours,
    String? ticketPrice,
    String? accessTime,
    String? entryRoute,
    List<String>? facilities,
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
      openingHours: openingHours ?? this.openingHours,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      accessTime: accessTime ?? this.accessTime,
      entryRoute: entryRoute ?? this.entryRoute,
      facilities: facilities ?? this.facilities,
    );
  }
}

class ContributorEventDestination {
  final String id;
  final String name;
  final String region;
  final String imagePath;
  final String secretCode;
  final String clueLandmark;
  final String clueQrPosition;
  final String clueBestTime;

  const ContributorEventDestination({
    required this.id,
    required this.name,
    required this.region,
    required this.imagePath,
    this.secretCode = 'VIAJA01',
    this.clueLandmark = '',
    this.clueQrPosition = '',
    this.clueBestTime = '',
  });

  ContributorEventDestination copyWith({
    String? id,
    String? name,
    String? region,
    String? imagePath,
    String? secretCode,
    String? clueLandmark,
    String? clueQrPosition,
    String? clueBestTime,
  }) {
    return ContributorEventDestination(
      id: id ?? this.id,
      name: name ?? this.name,
      region: region ?? this.region,
      imagePath: imagePath ?? this.imagePath,
      secretCode: secretCode ?? this.secretCode,
      clueLandmark: clueLandmark ?? this.clueLandmark,
      clueQrPosition: clueQrPosition ?? this.clueQrPosition,
      clueBestTime: clueBestTime ?? this.clueBestTime,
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
  final String roundTitle;
  final String subtitle;
  final List<ContributorEventDestination> destinations;
  final String grandPrizeTitle;
  final String grandPrizeSubtitle;
  final String grandPrizeBadge;
  final int bonusXpWinner;
  final int bonusXpKeyHolder;
  final int bonusXpParticipant;
  final List<String> terms;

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
    this.roundTitle = 'JEJAK NUSANTARA · BABAK 01',
    this.subtitle = 'Pilih lokasi, baca petunjuk, lalu temukan kodenya.',
    this.destinations = const [],
    this.grandPrizeTitle = 'Jersey Real Madrid',
    this.grandPrizeSubtitle = 'Original Official Match Edition',
    this.grandPrizeBadge = 'GRAND PRIZE',
    this.bonusXpWinner = 500,
    this.bonusXpKeyHolder = 300,
    this.bonusXpParticipant = 100,
    this.terms = const [
      'Sistem 1 Kunci per Destinasi',
      'Batas Waktu Periode Countdown',
      'Penentuan Juara Durasi Tercepat',
      'Hadiah Hiburan & Bonus XP Partisipan',
    ],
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
    String? roundTitle,
    String? subtitle,
    List<ContributorEventDestination>? destinations,
    String? grandPrizeTitle,
    String? grandPrizeSubtitle,
    String? grandPrizeBadge,
    int? bonusXpWinner,
    int? bonusXpKeyHolder,
    int? bonusXpParticipant,
    List<String>? terms,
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
      roundTitle: roundTitle ?? this.roundTitle,
      subtitle: subtitle ?? this.subtitle,
      destinations: destinations ?? this.destinations,
      grandPrizeTitle: grandPrizeTitle ?? this.grandPrizeTitle,
      grandPrizeSubtitle: grandPrizeSubtitle ?? this.grandPrizeSubtitle,
      grandPrizeBadge: grandPrizeBadge ?? this.grandPrizeBadge,
      bonusXpWinner: bonusXpWinner ?? this.bonusXpWinner,
      bonusXpKeyHolder: bonusXpKeyHolder ?? this.bonusXpKeyHolder,
      bonusXpParticipant: bonusXpParticipant ?? this.bonusXpParticipant,
      terms: terms ?? this.terms,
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
  final String destinationId;
  final String destinationName;
  final String? customBadgeIconPath;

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
    this.destinationId = '',
    this.destinationName = '',
    this.customBadgeIconPath,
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
    String? destinationId,
    String? destinationName,
    String? customBadgeIconPath,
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
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      customBadgeIconPath: customBadgeIconPath ?? this.customBadgeIconPath,
    );
  }
}

class ContributorParticipant {
  final String id;
  final String name;
  final String code;
  final String gender;
  final String tent;
  final String role;
  final int keysFound;
  final int totalKeys;
  final bool isCheckedIn;

  const ContributorParticipant({
    required this.id,
    required this.name,
    required this.code,
    required this.gender,
    required this.tent,
    this.role = 'Partisipan',
    this.keysFound = 1,
    this.totalKeys = 3,
    this.isCheckedIn = false,
  });

  ContributorParticipant copyWith({
    String? id,
    String? name,
    String? code,
    String? gender,
    String? tent,
    String? role,
    int? keysFound,
    int? totalKeys,
    bool? isCheckedIn,
  }) {
    return ContributorParticipant(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      gender: gender ?? this.gender,
      tent: tent ?? this.tent,
      role: role ?? this.role,
      keysFound: keysFound ?? this.keysFound,
      totalKeys: totalKeys ?? this.totalKeys,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }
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
