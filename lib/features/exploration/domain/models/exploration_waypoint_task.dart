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
    this.missionId = 'mgl-borobudur-challenge',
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
      missionId: json['missionId'] as String? ?? 'mgl-borobudur-challenge',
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
      latitude: (json['latitude'] as num?)?.toDouble() ?? -7.607874,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 110.203751,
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

const List<ExplorationWaypointTask> borobudurWaypointTasks = [
  ExplorationWaypointTask(
    id: 'wp-1',
    missionId: 'mgl-borobudur-challenge',
    number: 1,
    title: 'Gerbang Utama',
    subtitle: 'Gerbang Kenari (Selatan) · Kompleks Candi Borobudur',
    listDescription: 'Checkpoint awal misi',
    xpReward: 150,
    instructionTitle: 'Lurus menuju gerbang',
    instructionSubtitle: '35 m di depan',
    distanceText: '35 m',
    durationText: '±1 mnt',
    autoOpenHint: 'Pemindai QR terbuka otomatis saat kamu sampai di titik',
    nearDistanceMeters: 8,
    distanceMeters: 35,
    estimatedMinutes: 1,
    scanRadiusMeters: 10,
    verificationType: 'qr_or_photo',
    latitude: -7.607874,
    longitude: 110.205500,
    targetTitle: 'Plakat Selamat Datang No. 1',
    targetSubtitle: 'Cari plakat batu di sisi kiri gerbang',
    isLastWaypoint: false,
    aiAnalyzingText: 'Menganalisis plakat Gerbang Utama...',
    aiMatchedSubtitle: 'Plakat Selamat Datang No. 1 terverifikasi',
    verifiedLocationSubtitle: 'Gerbang Utama · Candi Borobudur',
    isQrVerifiedBadge: true,
    nextPreviewText: 'Berikutnya: WP #2 Relief Barat',
    nextDistanceDurationText: '150 m · ±2 mnt',
  ),
  ExplorationWaypointTask(
    id: 'wp-2',
    missionId: 'mgl-borobudur-challenge',
    number: 2,
    title: 'Relief Barat',
    subtitle: 'Selasar Barat · Kompleks Candi Borobudur',
    listDescription: 'Panel relief sisi barat',
    xpReward: 250,
    instructionTitle: 'Belok kiri di Selasar Barat',
    instructionSubtitle: 'Lalu lurus 80 m',
    distanceText: '150 m',
    durationText: '±2 mnt',
    autoOpenHint: 'Pemindai QR terbuka otomatis saat kamu sampai di titik',
    nearDistanceMeters: 9,
    distanceMeters: 80,
    estimatedMinutes: 2,
    scanRadiusMeters: 10,
    verificationType: 'photo_ai',
    latitude: -7.609400,
    longitude: 110.203751,
    targetTitle: 'Relief Barat',
    targetSubtitle: 'Cari relief batu di sisi barat candi',
    isLastWaypoint: false,
    aiAnalyzingText: 'Menganalisis panel Relief Barat...',
    aiMatchedSubtitle: 'Relief Barat terverifikasi',
    verifiedLocationSubtitle: 'Relief Barat · Candi Borobudur',
    isQrVerifiedBadge: false,
    nextPreviewText: 'Berikutnya: WP #3 Relief Karmawibhangga',
    nextDistanceDurationText: '180 m · ±3 mnt',
  ),
  ExplorationWaypointTask(
    id: 'wp-3',
    missionId: 'mgl-borobudur-challenge',
    number: 3,
    title: 'Relief Karmawibhangga',
    subtitle: 'Dinding Sisi Selatan · Kompleks Candi Borobudur',
    listDescription: 'Panel relief terkenal',
    xpReward: 150,
    instructionTitle: 'Ikuti jalur timur',
    instructionSubtitle: 'Belok kanan di Taman Wisata Timur',
    distanceText: '120 m',
    durationText: '±2 mnt',
    autoOpenHint: 'Pemindai QR terbuka otomatis saat kamu sampai di titik',
    nearDistanceMeters: 6,
    distanceMeters: 120,
    estimatedMinutes: 3,
    scanRadiusMeters: 10,
    verificationType: 'photo_ai',
    latitude: -7.607874,
    longitude: 110.201800,
    targetTitle: 'Relief Karmawibhangga',
    targetSubtitle: 'Cari relief batu',
    isLastWaypoint: false,
    aiAnalyzingText: 'Menganalisis panel relief Karmawibhangga...',
    aiMatchedSubtitle: 'Relief Karmawibhangga No. 14 terverifikasi',
    verifiedLocationSubtitle: 'Relief Karmawibhangga · Candi Borobudur',
    isQrVerifiedBadge: false,
    nextPreviewText: 'Berikutnya: WP #4 Stupa Utama',
    nextDistanceDurationText: '180 m · ±3 mnt',
  ),
  ExplorationWaypointTask(
    id: 'wp-4',
    missionId: 'mgl-borobudur-challenge',
    number: 4,
    title: 'Stupa Utama',
    subtitle: 'Teras Atas · Kompleks Candi Borobudur',
    listDescription: 'Stupa induk di puncak',
    xpReward: 150,
    instructionTitle: 'Naik ke teras atas',
    instructionSubtitle: 'Lalu belok kiri menuju stupa',
    distanceText: '180 m',
    durationText: '±3 mnt',
    autoOpenHint: 'Pemindai QR terbuka otomatis saat kamu sampai di titik',
    nearDistanceMeters: 4,
    distanceMeters: 65,
    estimatedMinutes: 2,
    scanRadiusMeters: 10,
    verificationType: 'photo_ai',
    latitude: -7.606300,
    longitude: 110.203751,
    targetTitle: 'Stupa Utama',
    targetSubtitle: 'Cari relief batu',
    isLastWaypoint: false,
    aiAnalyzingText: 'Menganalisis Stupa Utama...',
    aiMatchedSubtitle: 'Stupa Utama terverifikasi',
    verifiedLocationSubtitle: 'Stupa Utama · Candi Borobudur',
    isQrVerifiedBadge: false,
    nextPreviewText: 'Berikutnya: WP #5 Taman Aksobya',
    nextDistanceDurationText: '180 m · ±3 mnt',
  ),
  ExplorationWaypointTask(
    id: 'wp-5',
    missionId: 'mgl-borobudur-challenge',
    number: 5,
    title: 'Taman Aksobya',
    subtitle: 'Taman Aksobya · Kompleks Candi Borobudur',
    listDescription: 'Area taman dan museum',
    xpReward: 100,
    instructionTitle: 'Lurus ke utara',
    instructionSubtitle: 'Menuju Taman Aksobya',
    distanceText: '20 m',
    durationText: '~1 mnt',
    autoOpenHint: 'Pemindai QR terbuka otomatis saat kamu sampai di titik',
    nearDistanceMeters: 5,
    distanceMeters: 40,
    estimatedMinutes: 1,
    scanRadiusMeters: 10,
    verificationType: 'photo_ai',
    latitude: -7.607200,
    longitude: 110.203100,
    targetTitle: 'Taman Aksobya',
    targetSubtitle: 'Foto Taman di Candi Borobudur',
    isLastWaypoint: true,
    aiAnalyzingText: 'Menganalisis Foto Taman Aksobya...',
    aiMatchedSubtitle: 'Pelataran Lor terverifikasi',
    verifiedLocationSubtitle: 'Taman Aksobya · Candi Borobudur',
    isQrVerifiedBadge: false,
    nextPreviewText: 'Semua waypoint selesai!',
    nextDistanceDurationText: 'Selesaikan misi untuk klaim hadiah',
  ),
];
