import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';

abstract class EventRepository {
  EventBabak getActiveEvent();
  List<EventLocation> getLocations();
  EventLocation? getLocationById(String id);
  List<EventLeaderboardEntry> getLeaderboard();
  EventLeaderboardEntry getCurrentUserEntry();
  EventValidationResult validateCode(String locationId, String code);
  EventValidationResult simulateQrScan(String locationId);
  EventParticipantRole getUserRole();
  EventBonusClaimResult claimEventXpBonus();
  void setEventStatusForTesting(EventStatus status);
  void setLeaderboardForTesting(List<EventLeaderboardEntry> entries);
}

class MockEventRepository implements EventRepository {
  late EventBabak _activeEvent;
  late List<EventLocation> _locations;
  late List<EventLeaderboardEntry> _leaderboard;
  bool _hasAttemptedScan = false;

  static const Map<String, String> _primarySecretCodes = {
    'kawah_ijen': 'IJEN01',
    'candi_borobudur': 'BORO03',
    'ranu_kumbolo': 'RANU02',
  };

  static const Map<String, List<String>> _secretCodes = {
    'kawah_ijen': ['IJEN01', 'PULANG'],
    'candi_borobudur': ['BORO03', 'CANDI3'],
    'ranu_kumbolo': ['RANU02', 'KUMBOLO1'],
  };

  static const Set<String> _outOfRangeCodes = {'OUTLOC', 'KABUT0'};

  MockEventRepository() {
    _initData();
  }

  void _initData() {
    _activeEvent = const EventBabak(
      roundTitle: 'JEJAK NUSANTARA · BABAK 01',
      title: 'Berburu Cahaya Timur',
      subtitle: 'Pilih lokasi, baca petunjuk, lalu temukan codenya.',
      periodText: '10 Okt – 24 Okt 2026',
      totalParticipants: 128,
      status: EventStatus.active,
      grandPrize: EventPrizeInfo(
        title: 'Jersey Real Madrid',
        subtitle: 'Original Official Match Edition',
        badgeText: 'GRAND PRIZE',
        countText: '01 / 01',
      ),
      terms: [
        EventKetentuanItem(
          number: 1,
          title: 'Sistem 1 Kunci per Destinasi',
          description:
              'Setiap pos destinasi menyediakan 1 kunci untuk tiap penjelajah. Kumpulkan ketiga kunci untuk berpeluang meraih Grand Prize.',
          highlightText: 'ketiga kunci',
        ),
        EventKetentuanItem(
          number: 2,
          title: 'Periode & Batas Waktu',
          description:
              'Klaim hanya sah selama babak berlangsung (10 - 24 Okt 2026). Kode dinonaktifkan otomatis setelah countdown habis.',
          highlightText: '10 - 24 Okt 2026',
        ),
        EventKetentuanItem(
          number: 3,
          title: 'Penentuan Pemenang Grand Prize',
          description:
              'Pemenang Jersey Real Madrid ditentukan mutlak dari peserta yang mengumpulkan 3 kunci dengan durasi penyelesaian tercepat (dihitung dari klaim kunci pertama hingga ketiga). Hadiah hiburan diberikan untuk pemegang kunci lainnya.',
          highlightText: 'durasi penyelesaian tercepat',
        ),
      ],
    );

    _locations = [
      const EventLocation(
        id: 'kawah_ijen',
        name: 'Kawah Ijen',
        region: 'Banyuwangi, Jawa Timur',
        hint: 'Api biru menuntunmu sebelum fajar menyentuh kaldera.',
        photoAsset: 'assets/images/search/kawah_ijen_hd.jpg',
        status: EventKeyStatus.available,
        orderIndex: 1,
        totalLocations: 3,
        clues: [
          EventClueItem(
            number: 1,
            title: 'Titik Acuan Landmark',
            description:
                'Cari plang kayu tua elevasi 2.386 mdpl di bibir barat kaldera.',
            highlightText: '2.386 mdpl',
          ),
          EventClueItem(
            number: 2,
            title: 'Posisi QR Fisik',
            description:
                'Tersembunyi di balik tiang penyangga batu belerang sisi utara.',
            highlightText: 'batu belerang sisi utara',
          ),
          EventClueItem(
            number: 3,
            title: 'Waktu Terbaik',
            description:
                'Pukul 03.00 - 05.00 WIB sebelum asap belerang tebal menutup jalur.',
            highlightText: '03.00 - 05.00 WIB',
          ),
        ],
      ),
      const EventLocation(
        id: 'ranu_kumbolo',
        name: 'Ranu Kumbolo',
        region: 'TN Bromo Tengger Semeru, Jawa Timur',
        hint: 'Kabut fajar menyelimuti danau di balik bayang Cemoro Kandang.',
        photoAsset: 'assets/images/search/ranu_kumbolo_hd.jpg',
        status: EventKeyStatus.available,
        orderIndex: 2,
        totalLocations: 3,
        clues: [
          EventClueItem(
            number: 1,
            title: 'Titik Acuan Landmark',
            description:
                'Dermaga kayu kecil di tepi danau dekat pos savanna.',
            highlightText: 'Dermaga kayu',
          ),
          EventClueItem(
            number: 2,
            title: 'Posisi QR Fisik',
            description:
                'Di balik tiang plang informasi batas konservasi air danau.',
            highlightText: 'tiang plang informasi',
          ),
          EventClueItem(
            number: 3,
            title: 'Waktu Terbaik',
            description:
                'Pukul 05.30 - 06.30 WIB saat matahari muncul di celah bukit.',
            highlightText: '05.30 - 06.30 WIB',
          ),
        ],
      ),
      const EventLocation(
        id: 'candi_borobudur',
        name: 'Candi Borobudur',
        region: 'Magelang, Jawa Tengah',
        hint: 'Cahaya pertama menembus stupa di puncak bukit suci.',
        photoAsset: 'assets/images/search/borobudur_hd.jpg',
        status: EventKeyStatus.available,
        orderIndex: 3,
        totalLocations: 3,
        clues: [
          EventClueItem(
            number: 1,
            title: 'Titik Acuan Landmark',
            description:
                'Plat relief Karmawibhangga di lorong lantai dasar sisi tenggara.',
            highlightText: 'Karmawibhangga',
          ),
          EventClueItem(
            number: 2,
            title: 'Posisi QR Fisik',
            description:
                'Tersembunyi di dekat batu penanda zona inti candi.',
            highlightText: 'batu penanda',
          ),
          EventClueItem(
            number: 3,
            title: 'Waktu Terbaik',
            description:
                'Pukul 06.00 - 08.00 WIB saat gerbang sunrise tour dibuka.',
            highlightText: '06.00 - 08.00 WIB',
          ),
        ],
      ),
    ];

    _leaderboard = [
      EventLeaderboardEntry(
        rank: 1,
        name: 'Nadira Putri',
        initials: 'NP',
        keysCount: 1,
        locationsCompleted: 1,
        explorerOrder: 1,
        claimedKeyTimes: [DateTime(2026, 10, 10, 6, 15)],
      ),
      const EventLeaderboardEntry(
        rank: 2,
        name: 'Dimas Arga',
        initials: 'DA',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 2,
      ),
      const EventLeaderboardEntry(
        rank: 3,
        name: 'Maya Anindya',
        initials: 'MA',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 3,
      ),
      const EventLeaderboardEntry(
        rank: 4,
        name: 'Bayu Pranata',
        initials: 'BP',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 4,
      ),
      const EventLeaderboardEntry(
        rank: 5,
        name: 'Salsa Kirana',
        initials: 'SK',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 5,
      ),
      const EventLeaderboardEntry(
        rank: 6,
        name: 'Raka Mahendra',
        initials: 'RM',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 6,
      ),
      const EventLeaderboardEntry(
        rank: 7,
        name: 'Intan Larasati',
        initials: 'IL',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 7,
      ),
      const EventLeaderboardEntry(
        rank: 8,
        name: 'Fajar Pratama',
        initials: 'FP',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 8,
      ),
      const EventLeaderboardEntry(
        rank: 9,
        name: 'Dina Lestari',
        initials: 'DL',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 9,
      ),
      const EventLeaderboardEntry(
        rank: 10,
        name: 'Budi Santoso',
        initials: 'BS',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 10,
      ),
      const EventLeaderboardEntry(
        rank: 18,
        name: 'Kamu',
        initials: 'KA',
        keysCount: 0,
        locationsCompleted: 0,
        isCurrentUser: true,
        explorerOrder: 18,
      ),
    ];
  }

  @override
  EventBabak getActiveEvent() => _activeEvent;

  @override
  List<EventLocation> getLocations() => List.unmodifiable(_locations);

  @override
  EventLocation? getLocationById(String id) {
    try {
      return _locations.firstWhere((loc) => loc.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  List<EventLeaderboardEntry> getLeaderboard() =>
      List.unmodifiable(_leaderboard);

  @override
  EventLeaderboardEntry getCurrentUserEntry() {
    return _leaderboard.firstWhere(
      (entry) => entry.isCurrentUser,
      orElse: () => const EventLeaderboardEntry(
        rank: 18,
        name: 'Kamu',
        initials: 'KA',
        keysCount: 0,
        locationsCompleted: 0,
        isCurrentUser: true,
        explorerOrder: 18,
      ),
    );
  }

  @override
  EventParticipantRole getUserRole() {
    final currentUser = getCurrentUserEntry();
    if (_activeEvent.status == EventStatus.completed) {
      if (_activeEvent.officialWinnerName != null &&
          currentUser.name == _activeEvent.officialWinnerName) {
        return EventParticipantRole.winner;
      }
      if (currentUser.keysCount > 0) {
        return EventParticipantRole.keyHolder;
      }
    } else {
      if (currentUser.keysCount == 3 && currentUser.rank == 1) {
        return EventParticipantRole.winner;
      }
      if (currentUser.keysCount > 0) {
        return EventParticipantRole.keyHolder;
      }
    }
    if (_hasAttemptedScan) {
      return EventParticipantRole.participant;
    }
    return EventParticipantRole.nonParticipant;
  }

  @override
  void setEventStatusForTesting(EventStatus status) {
    String? winnerName;
    if (status == EventStatus.completed) {
      if (_leaderboard.isNotEmpty && _leaderboard.first.keysCount == 3) {
        winnerName = _leaderboard.first.name;
      }
    }
    _activeEvent = _activeEvent.copyWith(
      status: status,
      officialWinnerName: winnerName,
    );
  }

  @override
  void setLeaderboardForTesting(List<EventLeaderboardEntry> entries) {
    _leaderboard = _sortAndRankEntries(entries);
  }

  @override
  EventBonusClaimResult claimEventXpBonus() {
    if (_activeEvent.status != EventStatus.completed) {
      return EventBonusClaimResult(
        isSuccess: false,
        message:
            'Event belum selesai. Bonus XP hanya dapat diklaim setelah periode event berakhir.',
        role: getUserRole(),
      );
    }

    if (_activeEvent.bonusClaimed) {
      return EventBonusClaimResult(
        isSuccess: false,
        message: 'Bonus XP untuk event ini sudah pernah diklaim.',
        role: getUserRole(),
      );
    }

    final role = getUserRole();
    int xp = 0;
    switch (role) {
      case EventParticipantRole.winner:
        xp = _activeEvent.winnerBonusXp;
        break;
      case EventParticipantRole.keyHolder:
        xp = _activeEvent.keyHolderBonusXp;
        break;
      case EventParticipantRole.participant:
        xp = _activeEvent.participantBonusXp;
        break;
      case EventParticipantRole.nonParticipant:
        xp = 0;
        break;
    }

    _activeEvent = _activeEvent.copyWith(bonusClaimed: true);

    return EventBonusClaimResult(
      isSuccess: true,
      message: xp > 0
          ? 'Selamat! Kamu mendapatkan bonus +$xp XP.'
          : 'Kamu belum berpartisipasi dalam event ini.',
      xpAwarded: xp,
      role: role,
    );
  }

  @override
  EventValidationResult validateCode(String locationId, String code) {
    _hasAttemptedScan = true;
    final trimmed = code.trim().toUpperCase();

    if (_outOfRangeCodes.contains(trimmed)) {
      final loc = getLocationById(locationId);
      return EventValidationResult(
        status: EventValidationStatus.outOfRange,
        message: 'Kamu terdeteksi di luar radius lokasi pos (> 100m).',
        locationName: loc?.name,
      );
    }

    final locIndex = _locations.indexWhere((loc) => loc.id == locationId);
    if (locIndex == -1) {
      return const EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: 'Pos lokasi tidak ditemukan.',
      );
    }

    final loc = _locations[locIndex];
    if (loc.status == EventKeyStatus.claimed) {
      return EventValidationResult(
        status: EventValidationStatus.alreadyClaimed,
        message: 'Kamu sudah memperoleh kunci pos ${loc.name}.',
        locationName: loc.name,
      );
    }

    final validCodes = _secretCodes[locationId] ?? [];
    if (!validCodes.contains(trimmed)) {
      return EventValidationResult(
        status: EventValidationStatus.invalidCode,
        message: 'Kode rahasia tidak cocok dengan pos lokasi ini.',
        locationName: loc.name,
      );
    }

    _locations[locIndex] = loc.copyWith(status: EventKeyStatus.claimed);
    _updateLeaderboardOnClaim(locationId);

    return EventValidationResult(
      status: EventValidationStatus.success,
      message: 'Selamat! Kamu berhasil memperoleh 1 kunci di ${loc.name}.',
      keysAwarded: 1,
      locationName: loc.name,
    );
  }

  @override
  EventValidationResult simulateQrScan(String locationId) {
    final code = _primarySecretCodes[locationId] ?? '';
    return validateCode(locationId, code);
  }

  void _updateLeaderboardOnClaim(String locationId) {
    final userIndex = _leaderboard.indexWhere((e) => e.isCurrentUser);
    if (userIndex == -1) return;

    final currentUser = _leaderboard[userIndex];
    final updatedTimes = List<DateTime>.from(currentUser.claimedKeyTimes)
      ..add(DateTime.now());

    _leaderboard[userIndex] = currentUser.copyWith(
      keysCount: updatedTimes.length,
      locationsCompleted: updatedTimes.length,
      claimedKeyTimes: updatedTimes,
    );

    _leaderboard = _sortAndRankEntries(_leaderboard);
  }

  List<EventLeaderboardEntry> _sortAndRankEntries(
      List<EventLeaderboardEntry> entries) {
    final sorted = List<EventLeaderboardEntry>.from(entries);
    sorted.sort(_compareEntries);

    final ranked = <EventLeaderboardEntry>[];
    for (var i = 0; i < sorted.length; i++) {
      ranked.add(sorted[i].copyWith(rank: i + 1));
    }
    return ranked;
  }

  static int _compareEntries(
      EventLeaderboardEntry a, EventLeaderboardEntry b) {
    if (a.keysCount != b.keysCount) {
      return b.keysCount.compareTo(a.keysCount);
    }
    if (a.keysCount == 3) {
      final aDuration = a.completionDuration ?? Duration.zero;
      final bDuration = b.completionDuration ?? Duration.zero;
      if (aDuration != bDuration) {
        return aDuration.compareTo(bDuration);
      }
      final aThirdTime =
          a.claimedKeyTimes.isNotEmpty ? a.claimedKeyTimes.last : DateTime.now();
      final bThirdTime =
          b.claimedKeyTimes.isNotEmpty ? b.claimedKeyTimes.last : DateTime.now();
      if (aThirdTime != bThirdTime) {
        return aThirdTime.compareTo(bThirdTime);
      }
    }
    if (a.keysCount > 0) {
      final aLast = a.lastClaimedAt ?? DateTime.now();
      final bLast = b.lastClaimedAt ?? DateTime.now();
      if (aLast != bLast) {
        return aLast.compareTo(bLast);
      }
    }
    return a.explorerOrder.compareTo(b.explorerOrder);
  }
}
