import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';

class WaypointGeofenceInfo {
  final double targetLatitude;
  final double targetLongitude;
  final double radiusMeters;

  const WaypointGeofenceInfo({
    required this.targetLatitude,
    required this.targetLongitude,
    required this.radiusMeters,
  });

  factory WaypointGeofenceInfo.fromJson(Map<String, dynamic> json) {
    return WaypointGeofenceInfo(
      targetLatitude: (json['target_latitude'] as num?)?.toDouble() ?? 0.0,
      targetLongitude: (json['target_longitude'] as num?)?.toDouble() ?? 0.0,
      radiusMeters: (json['radius_meters'] as num?)?.toDouble() ?? 50.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'target_latitude': targetLatitude,
      'target_longitude': targetLongitude,
      'radius_meters': radiusMeters,
    };
  }
}

class WaypointMissionInfo {
  final int? id;
  final String? badgeTitle;
  final String? difficulty;
  final int? estimatedDurationMins;
  final int? completedSteps;
  final int? totalSteps;
  final int? accumulatedXp;
  final String? status;

  const WaypointMissionInfo({
    this.id,
    this.badgeTitle,
    this.difficulty,
    this.estimatedDurationMins,
    this.completedSteps,
    this.totalSteps,
    this.accumulatedXp,
    this.status,
  });

  factory WaypointMissionInfo.fromJson(Map<String, dynamic> json) {
    return WaypointMissionInfo(
      id: (json['id'] as num?)?.toInt(),
      badgeTitle: json['badge_title']?.toString(),
      difficulty: json['difficulty']?.toString(),
      estimatedDurationMins: (json['estimated_duration_mins'] as num?)?.toInt(),
      completedSteps: (json['completed_steps'] as num?)?.toInt(),
      totalSteps: (json['total_steps'] as num?)?.toInt(),
      accumulatedXp: (json['accumulated_xp'] as num?)?.toInt(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'badge_title': badgeTitle,
      'difficulty': difficulty,
      'estimated_duration_mins': estimatedDurationMins,
      'completed_steps': completedSteps,
      'total_steps': totalSteps,
      'accumulated_xp': accumulatedXp,
      'status': status,
    };
  }
}

class WaypointCurrentStepInfo {
  final int id;
  final int stepNumber;
  final String title;
  final String? locationDescription;
  final String type;
  final WaypointGeofenceInfo? geofence;
  final String? targetIdentification;
  final String? targetIdentificationHint;
  final int xpReward;
  final String? instructionText;

  const WaypointCurrentStepInfo({
    required this.id,
    required this.stepNumber,
    required this.title,
    this.locationDescription,
    this.type = 'ar_scan',
    this.geofence,
    this.targetIdentification,
    this.targetIdentificationHint,
    this.xpReward = 50,
    this.instructionText,
  });

  factory WaypointCurrentStepInfo.fromJson(Map<String, dynamic> json) {
    WaypointGeofenceInfo? geofenceInfo;
    if (json['geofence'] is Map<String, dynamic>) {
      geofenceInfo = WaypointGeofenceInfo.fromJson(
        json['geofence'] as Map<String, dynamic>,
      );
    } else if (json['target_latitude'] != null &&
        json['target_longitude'] != null) {
      geofenceInfo = WaypointGeofenceInfo.fromJson(json);
    }

    final rawTargetIdentification = json['target_identification'];
    final targetIdentification = rawTargetIdentification is Map
        ? rawTargetIdentification['title']?.toString()
        : rawTargetIdentification?.toString();
    final targetIdentificationHint = rawTargetIdentification is Map
        ? rawTargetIdentification['hint']?.toString()
        : null;

    return WaypointCurrentStepInfo(
      id:
          (json['id'] as num?)?.toInt() ??
          (json['step_id'] as num?)?.toInt() ??
          (json['step_number'] as num?)?.toInt() ??
          1,
      stepNumber: (json['step_number'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? '',
      locationDescription: json['location_description']?.toString(),
      type: json['type']?.toString() ?? 'ar_scan',
      geofence: geofenceInfo,
      targetIdentification: targetIdentification,
      targetIdentificationHint: targetIdentificationHint,
      xpReward: (json['xp_reward'] as num?)?.toInt() ?? 50,
      instructionText: json['instruction_text']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'step_number': stepNumber,
      'title': title,
      'location_description': locationDescription,
      'type': type,
      'geofence': geofence?.toJson(),
      'target_identification':
          targetIdentification == null && targetIdentificationHint == null
          ? null
          : {'title': targetIdentification, 'hint': targetIdentificationHint},
      'xp_reward': xpReward,
      'instruction_text': instructionText,
    };
  }
}

class WaypointCurrentResponse {
  final bool success;
  final String? message;
  final WaypointMissionInfo? mission;
  final WaypointCurrentStepInfo? currentStep;
  final Map<String, dynamic>? rawData;

  const WaypointCurrentResponse({
    this.success = true,
    this.message,
    this.mission,
    this.currentStep,
    this.rawData,
  });

  factory WaypointCurrentResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        json.containsKey('data') && json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    WaypointMissionInfo? missionInfo;
    if (data['mission'] is Map<String, dynamic>) {
      missionInfo = WaypointMissionInfo.fromJson(
        data['mission'] as Map<String, dynamic>,
      );
    }

    WaypointCurrentStepInfo? stepInfo;
    if (data['current_step'] is Map<String, dynamic>) {
      stepInfo = WaypointCurrentStepInfo.fromJson(
        data['current_step'] as Map<String, dynamic>,
      );
    } else if (data['step'] is Map<String, dynamic>) {
      stepInfo = WaypointCurrentStepInfo.fromJson(
        data['step'] as Map<String, dynamic>,
      );
    }

    return WaypointCurrentResponse(
      success: json['success'] as bool? ?? true,
      message: json['message']?.toString(),
      mission: missionInfo,
      currentStep: stepInfo,
      rawData: json,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'mission': mission?.toJson(),
      'current_step': currentStep?.toJson(),
    };
  }

  ExplorationWaypointTask toDomainTask({String missionId = ''}) {
    final step = currentStep;
    final stepNum = step?.stepNumber ?? 1;
    final stepTitle = step?.title ?? 'Waypoint #$stepNum';
    final stepDesc = step?.locationDescription ?? '';
    final radius = step?.geofence?.radiusMeters.toInt() ?? 50;
    final lat = step?.geofence?.targetLatitude ?? 0.0;
    final lng = step?.geofence?.targetLongitude ?? 0.0;
    final total = mission?.totalSteps ?? 5;
    final completed = mission?.completedSteps ?? 0;
    final isLast = (completed + 1) >= total;

    return ExplorationWaypointTask(
      id: step != null ? 'step-${step.id}' : 'step-$stepNum',
      missionId: missionId,
      number: stepNum,
      title: stepTitle,
      subtitle: stepDesc.isNotEmpty ? stepDesc : 'Lokasi Waypoint #$stepNum',
      listDescription: stepDesc.isNotEmpty
          ? stepDesc
          : 'Kunjungi waypoint untuk melanjutkan',
      xpReward: step?.xpReward ?? 50,
      instructionTitle: 'Instruksi Waypoint',
      instructionSubtitle:
          step?.instructionText ?? 'Arahkan kamera ke target QR / AR',
      distanceText: '±${radius}m',
      durationText: '±${mission?.estimatedDurationMins ?? 15} mnt',
      autoOpenHint: 'Kamera aktif saat berada dalam radius $radius m',
      nearDistanceMeters: radius,
      distanceMeters: radius,
      scanRadiusMeters: radius,
      verificationType: step?.type ?? 'qr_or_photo',
      latitude: lat,
      longitude: lng,
      targetTitle: step?.targetIdentification ?? 'Target Waypoint',
      targetSubtitle:
          step?.targetIdentificationHint ??
          (stepDesc.isNotEmpty ? stepDesc : 'Identifikasi target di lokasi'),
      isLastWaypoint: isLast,
      aiAnalyzingText: 'Memvalidasi waypoint...',
      aiMatchedSubtitle: 'Waypoint terverifikasi',
      verifiedLocationSubtitle: 'Koordinat GPS dan penanda sesuai',
      isQrVerifiedBadge: true,
      nextPreviewText: isLast ? 'Misi Selesai' : 'Langkah Selanjutnya',
      nextDistanceDurationText: 'Sisa langkah: ${total - (completed + 1)}',
    );
  }
}

class WaypointVerifyResponse {
  final bool success;
  final String message;
  final int? stepId;
  final bool isCompleted;
  final int? accumulatedXp;
  final int? xpEarned;
  final bool isMissionCompleted;
  final String? badgeUnlocked;
  final dynamic nextStep;
  final Map<String, dynamic>? rawData;

  const WaypointVerifyResponse({
    this.success = true,
    this.message = 'Waypoint berhasil diverifikasi',
    this.stepId,
    this.isCompleted = true,
    this.accumulatedXp,
    this.xpEarned,
    this.isMissionCompleted = false,
    this.badgeUnlocked,
    this.nextStep,
    this.rawData,
  });

  factory WaypointVerifyResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        json.containsKey('data') && json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final rewards = data['rewards'] is Map<String, dynamic>
        ? data['rewards'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final progress = data['progress'] is Map<String, dynamic>
        ? data['progress'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final missionCompleted =
        (data['is_mission_completed'] as bool?) ??
        (progress['mission_complete'] as bool?) ??
        false;
    final badgeTitle =
        data['badge_unlocked']?.toString() ??
        (missionCompleted ? progress['badge_title']?.toString() : null);

    return WaypointVerifyResponse(
      success:
          (data['verified'] as bool?) ?? (json['success'] as bool?) ?? true,
      message:
          data['message']?.toString() ??
          json['message']?.toString() ??
          'Waypoint berhasil diverifikasi',
      stepId:
          (data['step_id'] as num?)?.toInt() ?? (data['id'] as num?)?.toInt(),
      isCompleted:
          (data['completed'] as bool?) ??
          (data['is_completed'] as bool?) ??
          (data['verified'] as bool?) ??
          true,
      accumulatedXp:
          (data['accumulated_xp'] as num?)?.toInt() ??
          (rewards['accumulated_xp'] as num?)?.toInt(),
      xpEarned:
          (data['xp_earned'] as num?)?.toInt() ??
          (data['xp_reward'] as num?)?.toInt() ??
          (rewards['total_xp_awarded'] as num?)?.toInt() ??
          (rewards['xp_earned'] as num?)?.toInt(),
      isMissionCompleted: missionCompleted,
      badgeUnlocked: badgeTitle,
      nextStep: data['next_step'],
      rawData: json,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'step_id': stepId,
      'completed': isCompleted,
      'accumulated_xp': accumulatedXp,
      'xp_earned': xpEarned,
      'is_mission_completed': isMissionCompleted,
      'badge_unlocked': badgeUnlocked,
      'next_step': nextStep,
    };
  }
}
