enum ExplorationActiveMissionStage {
  preparingRoute,
  navigating,
  nearWaypoint,
  waypointVerified,
}

class ExplorationWaypointTask {
  final String id;
  final String missionId;
  final int number;
  final String title;
  final String subtitle;
  final String listDescription;
  final int xpReward;
  final String instructionTitle;
  final String instructionSubtitle;
  final String distanceText;
  final String durationText;
  final String autoOpenHint;
  final int nearDistanceMeters;
  final int distanceMeters;
  final int estimatedMinutes;
  final int scanRadiusMeters;
  final String verificationType;
  final double latitude;
  final double longitude;
  final String targetTitle;
  final String targetSubtitle;
  final bool isLastWaypoint;
  final String aiAnalyzingText;
  final String aiMatchedSubtitle;
  final String verifiedLocationSubtitle;
  final bool isQrVerifiedBadge;
  final String nextPreviewText;
  final String nextDistanceDurationText;

  /// Photo waypoints: what to photograph and the organiser's reference
  /// photos (server paths or URLs).
  final String photoSubject;
  final List<String> photoReferenceUrls;

  /// Whether the waypoint has a plaque code (for photo waypoints only a
  /// fallback once the server allows it).
  final bool hasPlaqueCode;

  const ExplorationWaypointTask({
    required this.id,
    this.missionId = '',
    required this.number,
    required this.title,
    required this.subtitle,
    required this.listDescription,
    required this.xpReward,
    required this.instructionTitle,
    required this.instructionSubtitle,
    required this.distanceText,
    required this.durationText,
    required this.autoOpenHint,
    required this.nearDistanceMeters,
    this.distanceMeters = 35,
    this.estimatedMinutes = 1,
    this.scanRadiusMeters = 10,
    this.verificationType = 'qr_or_photo',
    this.latitude = -7.607874,
    this.longitude = 110.203751,
    required this.targetTitle,
    required this.targetSubtitle,
    this.isLastWaypoint = false,
    required this.aiAnalyzingText,
    required this.aiMatchedSubtitle,
    required this.verifiedLocationSubtitle,
    required this.isQrVerifiedBadge,
    required this.nextPreviewText,
    required this.nextDistanceDurationText,
    this.photoSubject = '',
    this.photoReferenceUrls = const [],
    this.hasPlaqueCode = true,
  });

  /// Server "photo": an AI checks a photo of [photoSubject].
  bool get isPhotoCheck => verificationType == 'photo';

  /// Server "gps": being inside the radius is enough, no code.
  bool get isGpsOnly => verificationType == 'gps';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'missionId': missionId,
      'number': number,
      'title': title,
      'subtitle': subtitle,
      'listDescription': listDescription,
      'xpReward': xpReward,
      'instructionTitle': instructionTitle,
      'instructionSubtitle': instructionSubtitle,
      'distanceText': distanceText,
      'durationText': durationText,
      'autoOpenHint': autoOpenHint,
      'nearDistanceMeters': nearDistanceMeters,
      'distanceMeters': distanceMeters,
      'estimatedMinutes': estimatedMinutes,
      'scanRadiusMeters': scanRadiusMeters,
      'verificationType': verificationType,
      'latitude': latitude,
      'longitude': longitude,
      'targetTitle': targetTitle,
      'targetSubtitle': targetSubtitle,
      'isLastWaypoint': isLastWaypoint,
      'aiAnalyzingText': aiAnalyzingText,
      'aiMatchedSubtitle': aiMatchedSubtitle,
      'verifiedLocationSubtitle': verifiedLocationSubtitle,
      'isQrVerifiedBadge': isQrVerifiedBadge,
      'nextPreviewText': nextPreviewText,
      'nextDistanceDurationText': nextDistanceDurationText,
      'photoSubject': photoSubject,
      'photoReferenceUrls': photoReferenceUrls,
      'hasPlaqueCode': hasPlaqueCode,
    };
  }

  factory ExplorationWaypointTask.fromJson(Map<String, dynamic> json) {
    return ExplorationWaypointTask(
      id: json['id'] as String,
      missionId: json['missionId'] as String? ?? '',
      number: (json['number'] as num).toInt(),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      listDescription: json['listDescription'] as String,
      xpReward: (json['xpReward'] as num).toInt(),
      instructionTitle: json['instructionTitle'] as String,
      instructionSubtitle: json['instructionSubtitle'] as String,
      distanceText: json['distanceText'] as String,
      durationText: json['durationText'] as String,
      autoOpenHint: json['autoOpenHint'] as String,
      nearDistanceMeters: (json['nearDistanceMeters'] as num).toInt(),
      distanceMeters: (json['distanceMeters'] as num?)?.toInt() ?? 35,
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 1,
      scanRadiusMeters: (json['scanRadiusMeters'] as num?)?.toInt() ?? 10,
      verificationType: json['verificationType'] as String? ?? 'qr_or_photo',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      targetTitle: json['targetTitle'] as String,
      targetSubtitle: json['targetSubtitle'] as String,
      isLastWaypoint: json['isLastWaypoint'] as bool? ?? false,
      aiAnalyzingText: json['aiAnalyzingText'] as String,
      aiMatchedSubtitle: json['aiMatchedSubtitle'] as String,
      verifiedLocationSubtitle: json['verifiedLocationSubtitle'] as String,
      isQrVerifiedBadge: json['isQrVerifiedBadge'] as bool? ?? false,
      nextPreviewText: json['nextPreviewText'] as String,
      nextDistanceDurationText: json['nextDistanceDurationText'] as String,
      photoSubject: json['photoSubject'] as String? ?? '',
      photoReferenceUrls: [
        for (final url in json['photoReferenceUrls'] as List? ?? const [])
          if (url is String) url,
      ],
      hasPlaqueCode: json['hasPlaqueCode'] as bool? ?? true,
    );
  }
}
