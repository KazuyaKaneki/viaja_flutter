import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';

/// Local photo for a server destination id (catalog asset), or null.
typedef EventPhotoLookup = String? Function(int? destinationId);

/// The running event as the server sees it for the signed-in user.
class ServerEventSnapshot {
  final String eventId;
  final EventBabak babak;
  final List<EventLocation> locations;
  final DateTime startsAt;
  final DateTime endsAt;
  final EventParticipantRole role;
  final List<DateTime> claimTimes;
  final bool isJoined;

  /// Posts of an announced event: only their number is public until it starts.
  final int postsCount;

  const ServerEventSnapshot({
    required this.eventId,
    required this.babak,
    required this.locations,
    required this.startsAt,
    required this.endsAt,
    required this.role,
    required this.claimTimes,
    this.isJoined = false,
    this.postsCount = 0,
  });
}

/// Maps the Laravel event endpoints to the app's event models.
class EventServerMapper {
  static const String defaultPhoto =
      '/storage/destinations/ranu-kumbolo-hd.jpg';

  static const List<String> _months = [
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

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

  static double _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}') ?? 0;

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.tryParse('$value')?.toLocal();

  static String _period(DateTime start, DateTime end) =>
      '${start.day} ${_months[start.month]} – ${end.day} ${_months[end.month]} ${end.year}';

  static EventParticipantRole role(Object? value) {
    return switch (value) {
      'winner' => EventParticipantRole.winner,
      'keyHolder' => EventParticipantRole.keyHolder,
      'participant' => EventParticipantRole.participant,
      _ => EventParticipantRole.nonParticipant,
    };
  }

  static ServerEventSnapshot snapshot(
    Map<String, dynamic> json, {
    required EventPhotoLookup photoFor,
  }) {
    final now = DateTime.now();
    final startsAt = _date(json['start_time']) ?? now;
    final endsAt = _date(json['end_time']) ?? now;
    final progress = json['my_progress'] is Map<String, dynamic>
        ? json['my_progress'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final bonus = json['bonus_xp'] is Map<String, dynamic>
        ? json['bonus_xp'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawLocations = (json['locations'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();

    final locations = [
      for (final raw in rawLocations) _location(raw, photoFor: photoFor),
    ];
    final total = locations.isNotEmpty
        ? locations.length
        : _int(json['posts_count']);
    final totalPoints = _int(json['total_points']);
    final hasEnded = json['has_ended'] == true || now.isAfter(endsAt);
    final prizeName = json['grand_prize_name']?.toString();
    final winnerXp = _int(bonus['winner']);
    final keyHolderXp = _int(bonus['key_holder']);
    final participantXp = _int(bonus['participant']);
    final period = _period(startsAt, endsAt);

    final babak = EventBabak(
      roundTitle: 'EVENT VIAJA · $total POS',
      title: json['title']?.toString() ?? 'Event Viaja',
      subtitle:
          json['description']?.toString() ??
          'Pilih lokasi, baca petunjuk, lalu temukan kodenya.',
      periodText: period,
      totalParticipants: _int(
        json['participants_count'] ?? json['total_participants'],
      ),
      status: hasEnded ? EventStatus.completed : EventStatus.active,
      bonusClaimed: progress['bonus_claimed'] == true,
      winnerBonusXp: winnerXp,
      keyHolderBonusXp: keyHolderXp,
      participantBonusXp: participantXp,
      coverAsset: locations.isEmpty ? defaultPhoto : locations.first.photoAsset,
      rewardXp: totalPoints,
      tagline: '$total pos · kumpulkan semua kunci',
      badgeRewardLabel: 'Hadiah Utama · ${prizeName ?? 'Event'}',
      grandPrize: EventPrizeInfo(
        title: prizeName ?? 'Hadiah Utama',
        subtitle: json['grand_prize_description']?.toString() ?? '',
      ),
      terms: [
        EventKetentuanItem(
          number: 1,
          title: 'Sistem 1 Kunci per Pos',
          description:
              'Setiap pos menyediakan 1 kunci yang dapat diklaim oleh banyak peserta di lokasi. Kumpulkan $total kunci untuk berpeluang meraih hadiah utama.',
          highlightText: '$total kunci',
        ),
        EventKetentuanItem(
          number: 2,
          title: 'Periode & Lokasi',
          description:
              'Klaim hanya sah selama $period, di dalam radius titik check-in pos (biasanya 100 m), dengan akurasi GPS paling buruk 50 m. Lokasi palsu ditolak.',
          highlightText: period,
        ),
        const EventKetentuanItem(
          number: 3,
          title: 'Urutan Pos Bebas',
          description: 'Pos boleh dikunjungi dalam urutan apa pun. Nomor pos hanya penanda, bukan rute wajib.',
          highlightText: 'urutan apa pun',
        ),
        const EventKetentuanItem(
          number: 4,
          title: 'Penentuan Pemenang',
          description: 'Urutan pemenang berdasarkan poin terbanyak, lalu jumlah kode terbanyak, lalu waktu tercepat menebus kode terakhir. Banyak peserta bisa mengklaim pos yang sama. Akun staf Viaja (admin dan kontributor) tidak ikut peringkat.',
          highlightText: 'poin terbanyak',
        ),
        const EventKetentuanItem(
          number: 5,
          title: 'Kode Hilang atau Lokasi Tutup',
          description: 'Kunci hanya dihitung bila kode dipindai di lokasi. Bila plakat hilang, rusak, atau pos sedang tutup, laporkan lewat Lapor Masalah di Beranda.',
          highlightText: 'Lapor Masalah',
        ),
        EventKetentuanItem(
          number: 6,
          title: 'Bonus XP Akhir Event',
          description:
              'Setelah event berakhir: pemenang +$winnerXp XP, pemegang kunci +$keyHolderXp XP, peserta yang memasukkan kode event +$participantXp XP.',
          highlightText: '+$keyHolderXp XP',
        ),
      ],
    );

    return ServerEventSnapshot(
      eventId: '${json['id']}',
      babak: babak,
      locations: locations,
      startsAt: startsAt,
      endsAt: endsAt,
      role: role(progress['role']),
      isJoined: json['is_joined'] == true,
      postsCount: _int(json['posts_count']),
      claimTimes: [
        for (final location in locations)
          if (location.claimedAt != null) location.claimedAt!,
      ]..sort(),
    );
  }

  static EventLocation _location(
    Map<String, dynamic> raw, {
    required EventPhotoLookup photoFor,
  }) {
    final destinationId = raw['destination_id'] is num
        ? (raw['destination_id'] as num).toInt()
        : null;
    final name = raw['name']?.toString() ?? 'Pos';
    final clues = [
      for (final clue
          in (raw['clues'] as List? ?? const [])
              .whereType<Map<String, dynamic>>())
        EventClueItem(
          number: _int(clue['number']),
          title: clue['title']?.toString() ?? 'Petunjuk',
          description: clue['description']?.toString() ?? '',
          highlightText: clue['highlight_text']?.toString(),
        ),
    ];
    return EventLocation(
      id: '${raw['id']}',
      name: name,
      region: raw['region']?.toString() ?? '',
      hint: raw['hint']?.toString() ?? '',
      photoAsset: photoFor(destinationId) ?? defaultPhoto,
      status: raw['status'] == 'claimed'
          ? EventKeyStatus.claimed
          : EventKeyStatus.available,
      orderIndex: _int(raw['order_index']),
      totalLocations: _int(raw['total_locations']),
      clues: clues,
      latitude: _double(raw['latitude']),
      longitude: _double(raw['longitude']),
      radiusMeters: raw['radius_m'] == null ? 100 : _double(raw['radius_m']),
      spotLabel: 'Titik check-in $name',
      claimedAt: _date(raw['claimed_at']),
    );
  }

  /// Leaderboard rows; [myUserId] marks the signed-in user's row.
  static List<EventLeaderboardEntry> leaderboard(
    Map<String, dynamic> json, {
    required String? myUserId,
    required int totalLocations,
  }) {
    return [
      for (final row
          in (json['leaderboard'] as List? ?? const [])
              .whereType<Map<String, dynamic>>())
        leaderboardEntry(
          row,
          isCurrentUser: myUserId != null && '${row['user_id']}' == myUserId,
          totalLocations: totalLocations,
        ),
    ];
  }

  static EventLeaderboardEntry leaderboardEntry(
    Map<String, dynamic> row, {
    required bool isCurrentUser,
    required int totalLocations,
    List<DateTime>? claimTimes,
  }) {
    final name = isCurrentUser
        ? 'Kamu'
        : row['name']?.toString() ?? 'Penjelajah';
    final keys = _int(row['collected_count']);
    final last = _date(row['last_collected_at']);
    return EventLeaderboardEntry(
      rank: _int(row['rank']),
      name: name,
      initials: _initials(row['name']?.toString() ?? name),
      keysCount: keys,
      locationsCompleted: keys,
      totalLocations: totalLocations,
      isCurrentUser: isCurrentUser,
      explorerOrder: _int(row['rank']),
      claimedKeyTimes: claimTimes ?? [?last],
    );
  }

  /// The signed-in user's row, also when they hold no key yet.
  static EventLeaderboardEntry currentUser(
    Map<String, dynamic>? myRank, {
    required ServerEventSnapshot snapshot,
  }) {
    final total = snapshot.locations.length;
    if (myRank != null) {
      return leaderboardEntry(
        myRank,
        isCurrentUser: true,
        totalLocations: total,
        claimTimes: snapshot.claimTimes,
      );
    }
    final keys = snapshot.claimTimes.length;
    return EventLeaderboardEntry(
      rank: 0,
      name: 'Kamu',
      initials: 'KA',
      keysCount: keys,
      locationsCompleted: keys,
      totalLocations: total,
      isCurrentUser: true,
      claimedKeyTimes: snapshot.claimTimes,
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  static EventValidationResult validation(Map<String, dynamic> json) {
    final status = switch (json['status']) {
      'success' => EventValidationStatus.success,
      'alreadyClaimed' => EventValidationStatus.alreadyClaimed,
      'outOfRange' => EventValidationStatus.outOfRange,
      'eventEnded' => EventValidationStatus.eventEnded,
      _ => EventValidationStatus.invalidCode,
    };
    return EventValidationResult(
      status: status,
      message: json['message']?.toString() ?? 'Kode tidak dapat divalidasi.',
      keysAwarded: status == EventValidationStatus.success ? 1 : 0,
      locationName: json['location_name']?.toString(),
      xpAwarded: _int(json['xp_awarded']),
    );
  }

  static EventBonusClaimResult bonus(Map<String, dynamic> json) {
    return EventBonusClaimResult(
      isSuccess: json['is_success'] == true,
      message: json['message']?.toString() ?? 'Bonus XP tidak dapat diklaim.',
      xpAwarded: _int(json['xp_awarded']),
      role: role(json['role']),
    );
  }
}
