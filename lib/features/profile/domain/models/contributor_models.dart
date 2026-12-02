import 'package:viaja_app/core/data/destination_info.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';

const String contributorForbiddenMessage =
    'Hanya kontributor atau admin yang dapat mengakses fitur ini.';
const String adminForbiddenMessage =
    'Hanya admin yang dapat mengakses halaman kurasi ini.';

/// Returns true only for `admin` and `contributor` roles.
bool isAdminOrContributorRole(String? role) {
  final normalized = role?.trim().toLowerCase();
  return normalized == 'admin' || normalized == 'contributor';
}

/// Returns true only for the `admin` role.
bool isAdminRole(String? role) => role?.trim().toLowerCase() == 'admin';

/// Resolves whether the current session (and fallback profile for signed-out
/// widget tests) may view or call admin workspace features.
bool canAccessAdminMenu({
  required UserSession? session,
  bool profileIsAdmin = false,
  String? profileId,
}) {
  if (session != null && session.isLoggedIn) {
    final role = session.userRole?.trim();
    if (role != null && role.isNotEmpty) {
      return isAdminRole(role);
    }
    final sessionId = session.userId?.trim();
    final currentProfileId = profileId?.trim();
    if (sessionId != null &&
        sessionId.isNotEmpty &&
        currentProfileId != null &&
        currentProfileId.isNotEmpty &&
        sessionId != currentProfileId) {
      return false;
    }
    return profileIsAdmin;
  }
  return profileIsAdmin;
}

/// Resolves whether the current session (and fallback profile for signed-out
/// widget tests) may view or call contributor workspace features.
bool canAccessContributorMenu({
  required UserSession? session,
  bool profileIsContributor = false,
  String? profileId,
}) {
  if (session != null && session.isLoggedIn) {
    final role = session.userRole?.trim();
    if (role != null && role.isNotEmpty) {
      return isAdminOrContributorRole(role);
    }
    final sessionId = session.userId?.trim();
    final currentProfileId = profileId?.trim();
    if (sessionId != null &&
        sessionId.isNotEmpty &&
        currentProfileId != null &&
        currentProfileId.isNotEmpty &&
        sessionId != currentProfileId) {
      return false;
    }
    return profileIsContributor;
  }
  return profileIsContributor;
}

/// Review state of an event or mission a contributor proposed.
enum ContributionStatus {
  pending,
  published,
  rejected;

  static ContributionStatus fromServer(dynamic value) {
    switch (value?.toString()) {
      case 'published':
        return ContributionStatus.published;
      case 'rejected':
        return ContributionStatus.rejected;
      default:
        return ContributionStatus.pending;
    }
  }

  String get label {
    switch (this) {
      case ContributionStatus.pending:
        return 'Menunggu Tinjauan';
      case ContributionStatus.published:
        return 'Terbit';
      case ContributionStatus.rejected:
        return 'Ditolak';
    }
  }

  /// Only proposals not yet published can still be edited.
  bool get isEditable => this != ContributionStatus.published;
}

/// Where a destination of the contributor stands.
enum DestinationEntryStatus {
  active,
  pendingCreate,
  pendingChange,
  pendingRemoval,
  rejected;

  String get label {
    switch (this) {
      case DestinationEntryStatus.active:
        return 'Aktif';
      case DestinationEntryStatus.pendingCreate:
        return 'Menunggu Kurasi';
      case DestinationEntryStatus.pendingChange:
        return 'Perubahan Ditinjau';
      case DestinationEntryStatus.pendingRemoval:
        return 'Penghapusan Ditinjau';
      case DestinationEntryStatus.rejected:
        return 'Ditolak';
    }
  }

  bool get isPending =>
      this == DestinationEntryStatus.pendingCreate ||
      this == DestinationEntryStatus.pendingChange ||
      this == DestinationEntryStatus.pendingRemoval;
}

int _int(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}') ?? fallback;
}

double? _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? ''}');
}

String? _text(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

DateTime? _date(dynamic value) => DateTime.tryParse('${value ?? ''}');

String _region(Map<String, dynamic> json) {
  final parts = [
    _text(json['city']),
    _text(json['province']),
  ].whereType<String>().toList();
  return parts.isEmpty
      ? (_text(json['address']) ?? 'Indonesia')
      : parts.join(', ');
}

/// One row of "Destinasi Saya": a live destination the contributor
/// created, or a proposal still waiting or rejected.
class ContributorDestinationEntry {
  final int? destinationId;
  final int? submissionId;
  final String name;
  final String region;
  final String? coverImageUrl;
  final DestinationEntryStatus status;

  /// Notes from the last admin decision, e.g. why a proposal was rejected.
  final String? reviewNotes;
  final DateTime? submittedAt;
  final int reviewsCount;
  final double? averageRating;
  final int favoritesCount;
  final int visitsCount;

  /// Server fields of the destination (or the proposal payload), used to
  /// fill the form when the contributor edits it.
  final Map<String, dynamic> fields;

  const ContributorDestinationEntry({
    this.destinationId,
    this.submissionId,
    required this.name,
    required this.region,
    this.coverImageUrl,
    required this.status,
    this.reviewNotes,
    this.submittedAt,
    this.reviewsCount = 0,
    this.averageRating,
    this.favoritesCount = 0,
    this.visitsCount = 0,
    this.fields = const {},
  });

  String get key => destinationId != null
      ? 'dest-$destinationId'
      : 'submission-${submissionId ?? name}';

  DestinationInfo get info => DestinationInfo.fromJson(fields);

  /// Owned destinations, rejected proposals, and pending create/update
  /// proposals can be edited (pending removal cannot).
  bool get canEdit =>
      status == DestinationEntryStatus.active ||
      status == DestinationEntryStatus.rejected ||
      status == DestinationEntryStatus.pendingCreate ||
      status == DestinationEntryStatus.pendingChange;

  /// True when editing this entry updates an existing pending submission
  /// via `PUT /api/contributor/submissions/{submissionId}` rather than
  /// creating a new submission.
  bool get isEditingPendingSubmission =>
      submissionId != null &&
      (status == DestinationEntryStatus.pendingCreate ||
          status == DestinationEntryStatus.pendingChange);
}

class ContributorDestinationList {
  final List<ContributorDestinationEntry> entries;

  const ContributorDestinationList({this.entries = const []});

  int get activeCount =>
      entries.where((e) => e.status == DestinationEntryStatus.active).length;

  int get pendingCount => entries.where((e) => e.status.isPending).length;

  int get rejectedCount =>
      entries.where((e) => e.status == DestinationEntryStatus.rejected).length;

  /// Combines owned destinations and submissions from
  /// `GET /api/contributor/destinations` into one list, newest first.
  factory ContributorDestinationList.fromJson(Map<String, dynamic> json) {
    final destinations = (json['destinations'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final submissions = (json['submissions'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();

    final pendingChangeByDest = <int, Map<String, dynamic>>{};
    final pendingRemovalByDest = <int, Map<String, dynamic>>{};
    final rejectedNotes = <int, String>{};
    final entries = <ContributorDestinationEntry>[];

    for (final submission in submissions) {
      final status = submission['status']?.toString();
      final action = submission['action']?.toString();
      final destinationId = _int(submission['destination_id'], -1);
      final payload = submission['payload'] is Map<String, dynamic>
          ? submission['payload'] as Map<String, dynamic>
          : <String, dynamic>{};
      if (status == 'pending' && action == 'update' && destinationId > 0) {
        pendingChangeByDest.putIfAbsent(destinationId, () => submission);
      } else if (status == 'pending' &&
          action == 'delete' &&
          destinationId > 0) {
        pendingRemovalByDest.putIfAbsent(destinationId, () => submission);
      } else if (status == 'rejected' &&
          action != 'create' &&
          destinationId > 0) {
        rejectedNotes.putIfAbsent(
          destinationId,
          () => _text(submission['review_notes']) ?? 'Perubahan ditolak.',
        );
      } else if (action == 'create' &&
          (status == 'pending' || status == 'rejected')) {
        entries.add(
          ContributorDestinationEntry(
            submissionId: _int(submission['id']),
            name:
                _text(submission['name']) ??
                _text(payload['name']) ??
                'Destinasi baru',
            region: _region(payload),
            coverImageUrl: _text(payload['cover_image_url']),
            status: status == 'pending'
                ? DestinationEntryStatus.pendingCreate
                : DestinationEntryStatus.rejected,
            reviewNotes: _text(submission['review_notes']),
            submittedAt: _date(submission['created_at']),
            fields: payload,
          ),
        );
      }
    }

    for (final destination in destinations) {
      final id = _int(destination['id']);
      final removalSub = pendingRemovalByDest[id];
      final changeSub = pendingChangeByDest[id];
      final status = removalSub != null
          ? DestinationEntryStatus.pendingRemoval
          : (changeSub != null
                ? DestinationEntryStatus.pendingChange
                : DestinationEntryStatus.active);
      final pendingPayload = changeSub?['payload'] is Map<String, dynamic>
          ? changeSub!['payload'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final mergedFields = changeSub != null
          ? <String, dynamic>{...destination, ...pendingPayload}
          : destination;
      final activeSub = removalSub ?? changeSub;
      entries.add(
        ContributorDestinationEntry(
          destinationId: id,
          submissionId: activeSub != null ? _int(activeSub['id']) : null,
          name: _text(mergedFields['name']) ?? 'Destinasi',
          region: _region(mergedFields),
          coverImageUrl: _text(mergedFields['cover_image_url']),
          status: status,
          reviewNotes: rejectedNotes[id],
          submittedAt:
              _date(activeSub?['created_at']) ??
              _date(destination['created_at']),
          reviewsCount: _int(destination['reviews_count']),
          averageRating: _double(destination['reviews_avg_rating']),
          favoritesCount: _int(destination['favorited_by_users_count']),
          visitsCount: _int(destination['visited_by_users_count']),
          fields: mergedFields,
        ),
      );
    }

    entries.sort((a, b) {
      final aDate = a.submittedAt ?? DateTime(2000);
      final bDate = b.submittedAt ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });
    return ContributorDestinationList(entries: List.unmodifiable(entries));
  }
}

/// A published destination that can be used as an event post or a
/// mission location.
class DestinationOption {
  final int id;
  final String name;
  final String region;
  final double? latitude;
  final double? longitude;

  const DestinationOption({
    required this.id,
    required this.name,
    required this.region,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  factory DestinationOption.fromJson(Map<String, dynamic> json) {
    return DestinationOption(
      id: _int(json['id']),
      name: _text(json['name']) ?? 'Destinasi',
      region: _region(json),
      latitude: _double(json['latitude']),
      longitude: _double(json['longitude']),
    );
  }
}

class DestinationCategory {
  final int id;
  final String name;
  final String? icon;
  final String? hexColor;

  const DestinationCategory({
    required this.id,
    required this.name,
    this.icon,
    this.hexColor,
  });

  factory DestinationCategory.fromJson(Map<String, dynamic> json) {
    return DestinationCategory(
      id: _int(json['id']),
      name: _text(json['name']) ?? 'Kategori',
      icon: _text(json['icon']),
      hexColor: _text(json['hex_color'] ?? json['color']),
    );
  }
}

class ContributorEventPost {
  final int destinationId;
  final String destinationName;
  final String region;
  final double? latitude;
  final double? longitude;
  final String keyClue;
  final String code;
  final int points;

  const ContributorEventPost({
    required this.destinationId,
    required this.destinationName,
    this.region = '',
    this.latitude,
    this.longitude,
    required this.keyClue,
    this.code = '',
    this.points = 50,
  });

  factory ContributorEventPost.fromJson(Map<String, dynamic> json) {
    final destination = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return ContributorEventPost(
      destinationId: _int(json['destination_id']),
      destinationName: _text(destination['name']) ?? 'Destinasi',
      region: _region(destination),
      latitude: _double(destination['latitude']),
      longitude: _double(destination['longitude']),
      keyClue: _text(json['key_clue']) ?? '',
      code: _text(json['code']) ?? '',
      points: _int(json['points'], 50),
    );
  }

  Map<String, dynamic> toJson() => {
    'destination_id': destinationId,
    'key_clue': keyClue,
    if (code.trim().isNotEmpty) 'code': code.trim().toUpperCase(),
    'points': points,
  };

  ContributorEventPost copyWith({String? keyClue, String? code, int? points}) {
    return ContributorEventPost(
      destinationId: destinationId,
      destinationName: destinationName,
      region: region,
      latitude: latitude,
      longitude: longitude,
      keyClue: keyClue ?? this.keyClue,
      code: code ?? this.code,
      points: points ?? this.points,
    );
  }
}

class ContributorEvent {
  final int id;
  final String title;
  final String? description;
  final ContributionStatus status;
  final String? reviewNotes;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? grandPrizeName;
  final String? grandPrizeDescription;
  final String? grandPrizeImageUrl;
  final List<ContributorEventPost> posts;
  final int participantsCount;
  final double spreadKm;

  const ContributorEvent({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.reviewNotes,
    this.startTime,
    this.endTime,
    this.grandPrizeName,
    this.grandPrizeDescription,
    this.grandPrizeImageUrl,
    this.posts = const [],
    this.participantsCount = 0,
    this.spreadKm = 0,
  });

  bool get hasStarted =>
      startTime != null && startTime!.isBefore(DateTime.now());

  bool get hasEnded => endTime != null && endTime!.isBefore(DateTime.now());

  factory ContributorEvent.fromJson(Map<String, dynamic> json) {
    return ContributorEvent(
      id: _int(json['id']),
      title: _text(json['title']) ?? 'Event',
      description: _text(json['description']),
      status: ContributionStatus.fromServer(json['status']),
      reviewNotes: _text(json['review_notes']),
      startTime: _date(json['start_time'])?.toLocal(),
      endTime: _date(json['end_time'])?.toLocal(),
      grandPrizeName: _text(json['grand_prize_name']),
      grandPrizeDescription: _text(json['grand_prize_description']),
      grandPrizeImageUrl: _text(json['grand_prize_image_url']),
      posts: (json['event_destinations'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ContributorEventPost.fromJson)
          .toList(),
      participantsCount: _int(json['participants_count']),
      spreadKm: _double(json['spread_km']) ?? 0,
    );
  }
}

/// What the event form sends to `POST/PUT /api/contributor/events`.
class ContributorEventDraft {
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final String grandPrizeName;
  final String grandPrizeDescription;
  final String? grandPrizeImageUrl;
  final List<ContributorEventPost> posts;

  const ContributorEventDraft({
    required this.title,
    this.description = '',
    required this.startTime,
    required this.endTime,
    this.grandPrizeName = '',
    this.grandPrizeDescription = '',
    this.grandPrizeImageUrl,
    required this.posts,
  });

  static String _serverTime(DateTime time) {
    final local = time.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}:00';
  }

  Map<String, dynamic> toJson() => {
    'title': title.trim(),
    if (description.trim().isNotEmpty) 'description': description.trim(),
    'start_time': _serverTime(startTime),
    'end_time': _serverTime(endTime),
    if (grandPrizeName.trim().isNotEmpty)
      'grand_prize_name': grandPrizeName.trim(),
    if (grandPrizeDescription.trim().isNotEmpty)
      'grand_prize_description': grandPrizeDescription.trim(),
    'grand_prize_image_url': ?grandPrizeImageUrl,
    'posts': posts.map((post) => post.toJson()).toList(),
  };
}

class ContributorParticipant {
  final int userId;
  final String name;
  final String? username;
  final String? avatarUrl;
  final int keysFound;
  final int totalKeys;
  final DateTime? firstClaimedAt;
  final DateTime? lastClaimedAt;

  const ContributorParticipant({
    required this.userId,
    required this.name,
    this.username,
    this.avatarUrl,
    this.keysFound = 0,
    this.totalKeys = 0,
    this.firstClaimedAt,
    this.lastClaimedAt,
  });

  bool get hasAllKeys => totalKeys > 0 && keysFound >= totalKeys;

  factory ContributorParticipant.fromJson(Map<String, dynamic> json) {
    return ContributorParticipant(
      userId: _int(json['user_id']),
      name: _text(json['name']) ?? 'Penjelajah',
      username: _text(json['username']),
      avatarUrl: _text(json['avatar_url']),
      keysFound: _int(json['keys_found']),
      totalKeys: _int(json['total_keys']),
      firstClaimedAt: _date(json['first_claimed_at']),
      lastClaimedAt: _date(json['last_claimed_at']),
    );
  }
}

class ContributorMissionStep {
  final String title;
  final String description;
  final String locationDescription;
  final double latitude;
  final double longitude;
  final int radiusMeters;
  final String targetTitle;
  final String targetHint;
  final int xpReward;

  /// Only sent when proposing; the server keeps a hash and never returns
  /// the code, so an edited step without a new code keeps no plaque.
  final String plaqueCode;
  final bool hasPlaque;

  /// Photo steps ask the explorer to photograph [photoSubject]; an AI
  /// model compares it with up to 3 [photoReferenceUrls].
  final bool isPhotoCheck;
  final String photoSubject;
  final List<String> photoReferenceUrls;

  const ContributorMissionStep({
    required this.title,
    this.description = '',
    this.locationDescription = '',
    required this.latitude,
    required this.longitude,
    this.radiusMeters = 50,
    this.targetTitle = '',
    this.targetHint = '',
    this.xpReward = 100,
    this.plaqueCode = '',
    this.hasPlaque = false,
    this.isPhotoCheck = false,
    this.photoSubject = '',
    this.photoReferenceUrls = const [],
  });

  factory ContributorMissionStep.fromJson(Map<String, dynamic> json) {
    return ContributorMissionStep(
      title: _text(json['title']) ?? 'Langkah',
      description: _text(json['description']) ?? '',
      locationDescription: _text(json['location_description']) ?? '',
      latitude: _double(json['latitude']) ?? 0,
      longitude: _double(json['longitude']) ?? 0,
      radiusMeters: _int(json['geofence_radius_meters'], 50),
      targetTitle: _text(json['target_title']) ?? '',
      targetHint: _text(json['target_hint']) ?? '',
      xpReward: _int(json['xp_reward'], 100),
      hasPlaque: json['qr_payload_hash'] != null,
      isPhotoCheck:
          json['type'] == 'photo_check' || json['verification'] == 'photo',
      photoSubject: _text(json['photo_subject']) ?? '',
      photoReferenceUrls: json['photo_reference_urls'] is List
          ? (json['photo_reference_urls'] as List)
                .map((url) => url.toString())
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title.trim(),
    if (description.trim().isNotEmpty) 'description': description.trim(),
    if (locationDescription.trim().isNotEmpty)
      'location_description': locationDescription.trim(),
    'latitude': latitude,
    'longitude': longitude,
    'geofence_radius_meters': radiusMeters,
    if (targetTitle.trim().isNotEmpty) 'target_title': targetTitle.trim(),
    if (targetHint.trim().isNotEmpty) 'target_hint': targetHint.trim(),
    if (plaqueCode.trim().isNotEmpty) 'plaque_code': plaqueCode.trim(),
    'xp_reward': xpReward,
    'verification': isPhotoCheck ? 'photo' : 'gps',
    if (isPhotoCheck) 'photo_subject': photoSubject.trim(),
    if (isPhotoCheck) 'photo_reference_urls': photoReferenceUrls,
  };

  ContributorMissionStep copyWith({
    String? title,
    String? description,
    String? locationDescription,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    String? targetTitle,
    String? targetHint,
    int? xpReward,
    String? plaqueCode,
    bool? isPhotoCheck,
    String? photoSubject,
    List<String>? photoReferenceUrls,
  }) {
    return ContributorMissionStep(
      title: title ?? this.title,
      description: description ?? this.description,
      locationDescription: locationDescription ?? this.locationDescription,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      targetTitle: targetTitle ?? this.targetTitle,
      targetHint: targetHint ?? this.targetHint,
      xpReward: xpReward ?? this.xpReward,
      plaqueCode: plaqueCode ?? this.plaqueCode,
      hasPlaque: hasPlaque,
      isPhotoCheck: isPhotoCheck ?? this.isPhotoCheck,
      photoSubject: photoSubject ?? this.photoSubject,
      photoReferenceUrls: photoReferenceUrls ?? this.photoReferenceUrls,
    );
  }
}

enum MissionDifficulty {
  easy,
  medium,
  hard;

  static MissionDifficulty fromServer(dynamic value) {
    switch (value?.toString()) {
      case 'medium':
        return MissionDifficulty.medium;
      case 'hard':
        return MissionDifficulty.hard;
      default:
        return MissionDifficulty.easy;
    }
  }

  String get label {
    switch (this) {
      case MissionDifficulty.easy:
        return 'Santai';
      case MissionDifficulty.medium:
        return 'Sedang';
      case MissionDifficulty.hard:
        return 'Menantang';
    }
  }
}

class ContributorMission {
  final int id;
  final int destinationId;
  final String destinationName;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final String title;
  final String description;
  final MissionDifficulty difficulty;
  final int durationMinutes;
  final int xpReward;
  final ContributionStatus status;
  final String? reviewNotes;
  final int totalCompletions;
  final List<ContributorMissionStep> steps;

  const ContributorMission({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    this.destinationLatitude,
    this.destinationLongitude,
    required this.title,
    this.description = '',
    this.difficulty = MissionDifficulty.easy,
    this.durationMinutes = 30,
    this.xpReward = 0,
    required this.status,
    this.reviewNotes,
    this.totalCompletions = 0,
    this.steps = const [],
  });

  factory ContributorMission.fromJson(Map<String, dynamic> json) {
    final destination = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return ContributorMission(
      id: _int(json['id']),
      destinationId: _int(json['destination_id']),
      destinationName: _text(destination['name']) ?? 'Destinasi',
      destinationLatitude: _double(destination['latitude']),
      destinationLongitude: _double(destination['longitude']),
      title: _text(json['title']) ?? 'Misi',
      description: _text(json['description']) ?? '',
      difficulty: MissionDifficulty.fromServer(json['difficulty']),
      durationMinutes: _int(json['estimated_duration_mins'], 30),
      xpReward: _int(json['xp_reward']),
      status: ContributionStatus.fromServer(json['status']),
      reviewNotes: _text(json['review_notes']),
      totalCompletions: _int(json['total_completions']),
      steps: (json['steps'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ContributorMissionStep.fromJson)
          .toList(),
    );
  }
}

/// What the mission form sends to `POST/PUT /api/contributor/missions`.
class ContributorMissionDraft {
  final int destinationId;
  final String title;
  final String description;
  final MissionDifficulty difficulty;
  final int durationMinutes;
  final List<ContributorMissionStep> steps;

  const ContributorMissionDraft({
    required this.destinationId,
    required this.title,
    this.description = '',
    this.difficulty = MissionDifficulty.easy,
    required this.durationMinutes,
    required this.steps,
  });

  Map<String, dynamic> toJson() => {
    'destination_id': destinationId,
    'title': title.trim(),
    if (description.trim().isNotEmpty) 'description': description.trim(),
    'difficulty': difficulty.name,
    'estimated_duration_mins': durationMinutes,
    'steps': steps.map((step) => step.toJson()).toList(),
  };
}
