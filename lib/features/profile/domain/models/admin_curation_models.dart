import 'package:viaja_app/core/data/destination_info.dart';

int _readInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

double? _readDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

String? _readText(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

DateTime? _readDate(dynamic value) =>
    value is String ? DateTime.tryParse(value) : null;

String _composeRegion(Map<String, dynamic> map) {
  final parts = <String>[
    if (_readText(map['city']) != null) _readText(map['city'])!,
    if (_readText(map['province']) != null) _readText(map['province'])!,
  ];
  if (parts.isNotEmpty) return parts.join(', ');
  return _readText(map['address']) ?? 'Lokasi belum diisi';
}

/// A pending (or reviewed) destination submission waiting in the Admin queue.
class AdminDestinationSubmission {
  final int id;
  final String action;
  final String status;
  final int? destinationId;
  final String contributorName;
  final String? contributorEmail;
  final String? contributorAvatarUrl;
  final Map<String, dynamic> payload;
  final Map<String, dynamic>? existingDestination;
  final String? reviewNotes;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  const AdminDestinationSubmission({
    required this.id,
    required this.action,
    required this.status,
    this.destinationId,
    required this.contributorName,
    this.contributorEmail,
    this.contributorAvatarUrl,
    this.payload = const {},
    this.existingDestination,
    this.reviewNotes,
    this.createdAt,
    this.reviewedAt,
  });

  factory AdminDestinationSubmission.fromJson(Map<String, dynamic> json) {
    final contributor = json['contributor'] is Map<String, dynamic>
        ? json['contributor'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final destination = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : null;
    final rawPayload = json['payload'];
    final payload = rawPayload is Map<String, dynamic>
        ? rawPayload
        : (rawPayload is Map
              ? Map<String, dynamic>.from(rawPayload)
              : const <String, dynamic>{});

    return AdminDestinationSubmission(
      id: _readInt(json['id']),
      action: _readText(json['action'])?.toLowerCase() ?? 'create',
      status: _readText(json['status'])?.toLowerCase() ?? 'pending',
      destinationId: json['destination_id'] == null
          ? null
          : _readInt(json['destination_id']),
      contributorName: _readText(contributor['name']) ?? 'Kontributor',
      contributorEmail: _readText(contributor['email']),
      contributorAvatarUrl: _readText(contributor['avatar_url']),
      payload: payload,
      existingDestination: destination,
      reviewNotes: _readText(json['review_notes']),
      createdAt: _readDate(json['created_at']),
      reviewedAt: _readDate(json['reviewed_at']),
    );
  }

  /// Effective snapshot merging existing destination with proposed payload.
  Map<String, dynamic> get mergedFields => {
    ...?existingDestination,
    ...payload,
  };

  String get name =>
      _readText(mergedFields['name']) ??
      _readText(existingDestination?['name']) ??
      'Destinasi Tanpa Nama';

  String get region => _composeRegion(mergedFields);

  String? get coverImageUrl => _readText(mergedFields['cover_image_url']);

  String? get description => _readText(mergedFields['description']);

  int get xpReward => _readInt(mergedFields['xp_reward'], 150);

  double? get latitude => _readDouble(mergedFields['latitude']);

  double? get longitude => _readDouble(mergedFields['longitude']);

  double? get checkInLatitude =>
      _readDouble(mergedFields['checkin_latitude']) ?? latitude;

  double? get checkInLongitude =>
      _readDouble(mergedFields['checkin_longitude']) ?? longitude;

  int get checkInRadiusMeters =>
      _readInt(mergedFields['checkin_radius_m'], 100);

  String? get checkInLabel => _readText(mergedFields['checkin_label']);

  DestinationInfo get info => DestinationInfo.fromJson(mergedFields);

  List<String> get galleryUrls {
    final spots = mergedFields['visual_spots'];
    if (spots is! List) return const [];
    return [
      for (final spot in spots)
        if (spot is Map && _readText(spot['image_url']) != null)
          _readText(spot['image_url'])!,
    ];
  }

  String get actionLabel {
    switch (action) {
      case 'update':
        return 'Perubahan Data';
      case 'delete':
        return 'Penghapusan';
      default:
        return 'Pengajuan Baru';
    }
  }

  String get shortActionTag {
    switch (action) {
      case 'update':
        return 'UBAH';
      case 'delete':
        return 'HAPUS';
      default:
        return 'BARU';
    }
  }

  String get contributorInitials {
    final parts = contributorName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'K';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

/// One key post inside a pending event awaiting Admin curation.
class AdminPendingEventPost {
  final String destinationName;
  final String? region;
  final String keyClue;
  final int points;

  const AdminPendingEventPost({
    required this.destinationName,
    this.region,
    required this.keyClue,
    required this.points,
  });

  factory AdminPendingEventPost.fromJson(Map<String, dynamic> json) {
    final dest = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return AdminPendingEventPost(
      destinationName: _readText(dest['name']) ?? 'Destinasi',
      region: _composeRegion(dest),
      keyClue: _readText(json['key_clue']) ?? '-',
      points: _readInt(json['points'], 50),
    );
  }
}

/// A contributor-proposed Event waiting for Admin approval.
class AdminPendingEvent {
  final int id;
  final String title;
  final String description;
  final String? coverImageUrl;
  final String creatorName;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? grandPrizeName;
  final List<AdminPendingEventPost> posts;
  final DateTime? createdAt;

  const AdminPendingEvent({
    required this.id,
    required this.title,
    required this.description,
    this.coverImageUrl,
    required this.creatorName,
    this.startTime,
    this.endTime,
    this.grandPrizeName,
    this.posts = const [],
    this.createdAt,
  });

  factory AdminPendingEvent.fromJson(Map<String, dynamic> json) {
    final creator = json['creator'] is Map<String, dynamic>
        ? json['creator'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawPosts = (json['event_destinations'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(AdminPendingEventPost.fromJson)
        .toList();
    return AdminPendingEvent(
      id: _readInt(json['id']),
      title: _readText(json['title']) ?? 'Event',
      description: _readText(json['description']) ?? '',
      coverImageUrl: _readText(json['cover_image_url']),
      creatorName: _readText(creator['name']) ?? 'Kontributor',
      startTime: _readDate(json['start_time']),
      endTime: _readDate(json['end_time']),
      grandPrizeName: _readText(json['grand_prize_name']),
      posts: rawPosts,
      createdAt: _readDate(json['created_at']),
    );
  }
}

/// One step/waypoint inside a pending Mission awaiting Admin curation.
class AdminPendingMissionStep {
  final int order;
  final String title;
  final String type;
  final String? locationDescription;
  final String? targetTitle;
  final int xpReward;
  final int geofenceRadiusMeters;

  const AdminPendingMissionStep({
    required this.order,
    required this.title,
    required this.type,
    this.locationDescription,
    this.targetTitle,
    required this.xpReward,
    required this.geofenceRadiusMeters,
  });

  factory AdminPendingMissionStep.fromJson(Map<String, dynamic> json) {
    return AdminPendingMissionStep(
      order: _readInt(json['step_number'], 1),
      title: _readText(json['title']) ?? 'Waypoint',
      type: _readText(json['type']) ?? 'gps',
      locationDescription: _readText(json['location_description']),
      targetTitle:
          _readText(json['target_title']) ?? _readText(json['photo_subject']),
      xpReward: _readInt(json['xp_reward'], 100),
      geofenceRadiusMeters: _readInt(json['geofence_radius_meters'], 50),
    );
  }
}

/// A contributor-proposed Mission waiting for Admin approval.
class AdminPendingMission {
  final int id;
  final String title;
  final String description;
  final String destinationName;
  final String destinationRegion;
  final String creatorName;
  final String difficulty;
  final int estimatedDurationMins;
  final int xpReward;
  final List<AdminPendingMissionStep> steps;
  final DateTime? createdAt;

  const AdminPendingMission({
    required this.id,
    required this.title,
    required this.description,
    required this.destinationName,
    required this.destinationRegion,
    required this.creatorName,
    required this.difficulty,
    required this.estimatedDurationMins,
    required this.xpReward,
    this.steps = const [],
    this.createdAt,
  });

  factory AdminPendingMission.fromJson(Map<String, dynamic> json) {
    final dest = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final creator = json['creator'] is Map<String, dynamic>
        ? json['creator'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final steps =
        (json['steps'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AdminPendingMissionStep.fromJson)
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    return AdminPendingMission(
      id: _readInt(json['id']),
      title: _readText(json['title']) ?? 'Misi',
      description: _readText(json['description']) ?? '',
      destinationName: _readText(dest['name']) ?? 'Destinasi',
      destinationRegion: _composeRegion(dest),
      creatorName: _readText(creator['name']) ?? 'Kontributor',
      difficulty: _readText(json['difficulty']) ?? 'easy',
      estimatedDurationMins: _readInt(json['estimated_duration_mins'], 30),
      xpReward: _readInt(json['xp_reward']),
      steps: steps,
      createdAt: _readDate(json['created_at']),
    );
  }
}

class AdminCurationState {
  final bool isLoading;
  final String? errorMessage;
  final List<AdminDestinationSubmission> destinationSubmissions;
  final List<AdminPendingEvent> pendingEvents;
  final List<AdminPendingMission> pendingMissions;

  const AdminCurationState({
    this.isLoading = false,
    this.errorMessage,
    this.destinationSubmissions = const [],
    this.pendingEvents = const [],
    this.pendingMissions = const [],
  });

  int get pendingDestinationsCount => destinationSubmissions.length;
  int get pendingEventsCount => pendingEvents.length;
  int get pendingMissionsCount => pendingMissions.length;
  int get totalPendingCount =>
      pendingDestinationsCount + pendingEventsCount + pendingMissionsCount;

  AdminCurationState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<AdminDestinationSubmission>? destinationSubmissions,
    List<AdminPendingEvent>? pendingEvents,
    List<AdminPendingMission>? pendingMissions,
  }) {
    return AdminCurationState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      destinationSubmissions:
          destinationSubmissions ?? this.destinationSubmissions,
      pendingEvents: pendingEvents ?? this.pendingEvents,
      pendingMissions: pendingMissions ?? this.pendingMissions,
    );
  }
}
