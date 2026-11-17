import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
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
  EventDemoScenario get currentScenario;
  void applyScenario(EventDemoScenario scenario);
  void resetEvent();
  void setEventStatusForTesting(EventStatus status);
  void setLeaderboardForTesting(List<EventLeaderboardEntry> entries);
  DateTime get demoNow;
  void setDemoNow(DateTime date);
  int get destinationCount;
  void setDestinationCount(int count);
}

class MockEventRepository implements EventRepository {
  late EventBabak _activeEvent;
  late List<EventLocation> _locations;
  late List<EventLeaderboardEntry> _leaderboard;
  bool _hasAttemptedScan = false;
  EventDemoScenario _currentScenario = EventDemoScenario.awal;
  int _destinationCount = 3;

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
  DateTime _demoNow = DateTime(2026, 10, 11, 10, 0);

  MockEventRepository() {
    _initData();
  }

  void _initData() {
    applyScenario(EventDemoScenario.awal);
  }

  List<EventLocation> _createBaseLocations() {
    return [
      const EventLocation(
        id: 'kawah_ijen',
        latitude: -8.058300,
        longitude: 114.242200,
        radiusMeters: 300,
        spotLabel: 'Bibir barat kaldera · plang 2.386 mdpl',
        name: 'Kawah Ijen',
        region: 'Banyuwangi, Jawa Timur',
        hint: 'Api biru menuntunmu sebelum fajar menyentuh kaldera.',
        photoAsset: '/storage/destinations/kawah-ijen-hd.jpg',
        status: EventKeyStatus.available,
        orderIndex: 1,
        totalLocations: 3,
        clues: [
          EventClueItem(
            number: 1,
            title: 'Titik Acuan Landmark',
            description: 'Cari plang kayu tua elevasi 2.386 mdpl di bibir barat kaldera.',
            highlightText: '2.386 mdpl',
          ),
          EventClueItem(
            number: 2,
            title: 'Posisi QR Fisik',
            description: 'Tersembunyi di balik tiang penyangga batu belerang sisi utara.',
            highlightText: 'batu belerang sisi utara',
          ),
          EventClueItem(
            number: 3,
            title: 'Waktu Terbaik',
            description: 'Pukul 03.00 - 05.00 WIB sebelum asap belerang tebal menutup jalur.',
            highlightText: '03.00 - 05.00 WIB',
          ),
        ],
      ),
      const EventLocation(
        id: 'ranu_kumbolo',
        latitude: -8.047200,
        longitude: 112.912800,
        radiusMeters: 300,
        spotLabel: 'Dermaga kayu tepi danau',
        name: 'Ranu Kumbolo',
        region: 'TN Bromo Tengger Semeru, Jawa Timur',
        hint: 'Kabut fajar menyelimuti danau di balik bayang Cemoro Kandang.',
        photoAsset: '/storage/destinations/ranu-kumbolo-hd.jpg',
        status: EventKeyStatus.available,
        orderIndex: 2,
        totalLocations: 3,
        clues: [
          EventClueItem(
            number: 1,
            title: 'Titik Acuan Landmark',
            description: 'Dermaga kayu kecil di tepi danau dekat pos savanna.',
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
        latitude: -7.608500,
        longitude: 110.203100,
        radiusMeters: 150,
        spotLabel: 'Lorong relief Karmawibhangga',
        name: 'Candi Borobudur',
        region: 'Magelang, Jawa Tengah',
        hint: 'Cahaya pertama menembus stupa di puncak bukit suci.',
        photoAsset: '/storage/destinations/borobudur-hd.jpg',
        status: EventKeyStatus.available,
        orderIndex: 3,
        totalLocations: 3,
        clues: [
          EventClueItem(
            number: 1,
            title: 'Titik Acuan Landmark',
            description: 'Plat relief Karmawibhangga di lorong lantai dasar sisi tenggara.',
            highlightText: 'Karmawibhangga',
          ),
          EventClueItem(
            number: 2,
            title: 'Posisi QR Fisik',
            description: 'Tersembunyi di dekat batu penanda zona inti candi.',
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
  }

  List<EventLeaderboardEntry> _createBaseLeaderboard() {
    return [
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

  EventBabak _createBaseEvent(
    EventStatus status, {
    String? winnerName,
    bool bonusClaimed = false,
  }) {
    return EventBabak(
      roundTitle: 'JEJAK NUSANTARA · BABAK 01',
      title: 'Berburu Cahaya Timur',
      subtitle: 'Pilih lokasi, baca petunjuk, lalu temukan kodenya.',
      periodText: '10 Okt – 24 Okt 2026',
      totalParticipants: 128,
      status: status,
      officialWinnerName: winnerName,
      bonusClaimed: bonusClaimed,
      coverAsset: '/storage/destinations/ranu-kumbolo-hd.jpg',
      rewardXp: 1200,
      tagline: 'Eksplorasi sunrise point eksotis',
      badgeRewardLabel: 'Lencana Cahaya Timur · Epic',
      grandPrize: const EventPrizeInfo(
        title: 'Jersey Real Madrid',
        subtitle: 'Original Official Match Edition',
        badgeText: 'GRAND PRIZE',
        countText: '01 / 01',
      ),
      terms: const [
        EventKetentuanItem(
          number: 1,
          title: 'Sistem 1 Kunci per Destinasi',
          description: 'Setiap pos destinasi menyediakan 1 kunci yang dapat diklaim oleh banyak peserta di lokasi. Kumpulkan ketiga kunci di Kawah Ijen, Ranu Kumbolo, dan Candi Borobudur untuk berpeluang meraih Grand Prize.',
          highlightText: 'banyak peserta',
        ),
        EventKetentuanItem(
          number: 2,
          title: 'Periode & Batas Waktu',
          description: 'Klaim hanya sah selama babak berlangsung (10 – 24 Okt 2026). Kode dinonaktifkan otomatis setelah countdown habis.',
          highlightText: '10 – 24 Okt 2026',
        ),
        EventKetentuanItem(
          number: 3,
          title: 'Penentuan Pemenang Grand Prize',
          description: 'Urutan pemenang ditentukan berdasarkan poin terbanyak, lalu jumlah kode terbanyak, lalu waktu tercepat menebus kode terakhir saat periode event berakhir.',
          highlightText: 'poin terbanyak',
        ),
        EventKetentuanItem(
          number: 4,
          title: 'Hadiah Hiburan & Bonus XP',
          description: 'Pemegang kunci selain pemenang utama mendapatkan hadiah hiburan dan bonus +300 XP. Peserta yang menjelajah mendapatkan bonus +100 XP.',
          highlightText: 'bonus +300 XP',
        ),
      ],
    );
  }

  @override
  EventDemoScenario get currentScenario => _currentScenario;

  @override
  void resetEvent() {
    applyScenario(EventDemoScenario.awal);
  }

  @override
  void applyScenario(EventDemoScenario scenario) {
    _currentScenario = scenario;
    _locations = _createBaseLocations();
    final baseEntries = _createBaseLeaderboard();

    switch (scenario) {
      case EventDemoScenario.awal:
        _demoNow = DateTime(2026, 10, 11, 10, 0);
        _hasAttemptedScan = false;
        _activeEvent = _createBaseEvent(EventStatus.active);
        _leaderboard = _sortAndRankEntries(baseEntries);
        break;

      case EventDemoScenario.satuKunci:
        _demoNow = DateTime(2026, 10, 11, 10, 0);
        _hasAttemptedScan = true;
        _locations[0] = _locations[0].copyWith(status: EventKeyStatus.claimed);
        _activeEvent = _createBaseEvent(EventStatus.active);
        final userIdx = baseEntries.indexWhere((e) => e.isCurrentUser);
        baseEntries[userIdx] = baseEntries[userIdx].copyWith(
          keysCount: 1,
          locationsCompleted: 1,
          claimedKeyTimes: [DateTime(2026, 10, 11, 7, 0)],
        );
        _leaderboard = _sortAndRankEntries(baseEntries);
        break;

      case EventDemoScenario.duaKunci:
        _demoNow = DateTime(2026, 10, 11, 10, 0);
        _hasAttemptedScan = true;
        _locations[0] = _locations[0].copyWith(status: EventKeyStatus.claimed);
        _locations[1] = _locations[1].copyWith(status: EventKeyStatus.claimed);
        _activeEvent = _createBaseEvent(EventStatus.active);
        final userIdx = baseEntries.indexWhere((e) => e.isCurrentUser);
        baseEntries[userIdx] = baseEntries[userIdx].copyWith(
          keysCount: 2,
          locationsCompleted: 2,
          claimedKeyTimes: [
            DateTime(2026, 10, 11, 7, 0),
            DateTime(2026, 10, 11, 12, 0),
          ],
        );
        _leaderboard = _sortAndRankEntries(baseEntries);
        break;

      case EventDemoScenario.tigaKunci:
        _demoNow = DateTime(2026, 10, 11, 10, 0);
        _hasAttemptedScan = true;
        _locations[0] = _locations[0].copyWith(status: EventKeyStatus.claimed);
        _locations[1] = _locations[1].copyWith(status: EventKeyStatus.claimed);
        _locations[2] = _locations[2].copyWith(status: EventKeyStatus.claimed);
        _activeEvent = _createBaseEvent(EventStatus.active);
        final userIdx = baseEntries.indexWhere((e) => e.isCurrentUser);
        baseEntries[userIdx] = baseEntries[userIdx].copyWith(
          keysCount: 3,
          locationsCompleted: 3,
          claimedKeyTimes: [
            DateTime(2026, 10, 11, 7, 0),
            DateTime(2026, 10, 11, 12, 0),
            DateTime(2026, 10, 11, 16, 12),
          ],
        );
        _leaderboard = _sortAndRankEntries(baseEntries);
        break;

      case EventDemoScenario.selesaiPeserta:
        _demoNow = DateTime(2026, 10, 25, 10, 0);
        _hasAttemptedScan = true;
        _activeEvent = _createBaseEvent(EventStatus.completed);
        _leaderboard = _sortAndRankEntries(baseEntries);
        break;

      case EventDemoScenario.selesaiPemegangKunci:
        _demoNow = DateTime(2026, 10, 25, 10, 0);
        _hasAttemptedScan = true;
        _locations[0] = _locations[0].copyWith(status: EventKeyStatus.claimed);
        _activeEvent = _createBaseEvent(EventStatus.completed);
        final userIdx = baseEntries.indexWhere((e) => e.isCurrentUser);
        baseEntries[userIdx] = baseEntries[userIdx].copyWith(
          keysCount: 1,
          locationsCompleted: 1,
          claimedKeyTimes: [DateTime(2026, 10, 11, 7, 0)],
        );
        _leaderboard = _sortAndRankEntries(baseEntries);
        break;

      case EventDemoScenario.selesaiPemenang:
        _demoNow = DateTime(2026, 10, 25, 10, 0);
        _hasAttemptedScan = true;
        _locations[0] = _locations[0].copyWith(status: EventKeyStatus.claimed);
        _locations[1] = _locations[1].copyWith(status: EventKeyStatus.claimed);
        _locations[2] = _locations[2].copyWith(status: EventKeyStatus.claimed);
        final userIdx = baseEntries.indexWhere((e) => e.isCurrentUser);
        baseEntries[userIdx] = baseEntries[userIdx].copyWith(
          keysCount: 3,
          locationsCompleted: 3,
          claimedKeyTimes: [
            DateTime(2026, 10, 11, 7, 0),
            DateTime(2026, 10, 11, 12, 0),
            DateTime(2026, 10, 11, 16, 0),
          ],
        );
        _leaderboard = _sortAndRankEntries(baseEntries);
        _activeEvent = _createBaseEvent(
          EventStatus.completed,
          winnerName: 'Kamu',
        );
        break;

      case EventDemoScenario.selesaiTanpaPemenang:
        _demoNow = DateTime(2026, 10, 25, 10, 0);
        _hasAttemptedScan = false;
        _activeEvent = _createBaseEvent(EventStatus.completed);
        _leaderboard = _sortAndRankEntries(baseEntries);
        break;

      case EventDemoScenario.selesaiXpSudahDiklaim:
        _demoNow = DateTime(2026, 10, 25, 10, 0);
        _hasAttemptedScan = true;
        _locations[0] = _locations[0].copyWith(status: EventKeyStatus.claimed);
        _locations[1] = _locations[1].copyWith(status: EventKeyStatus.claimed);
        _locations[2] = _locations[2].copyWith(status: EventKeyStatus.claimed);
        final userIdx = baseEntries.indexWhere((e) => e.isCurrentUser);
        baseEntries[userIdx] = baseEntries[userIdx].copyWith(
          keysCount: 3,
          locationsCompleted: 3,
          claimedKeyTimes: [
            DateTime(2026, 10, 11, 7, 0),
            DateTime(2026, 10, 11, 12, 0),
            DateTime(2026, 10, 11, 16, 0),
          ],
        );
        _leaderboard = _sortAndRankEntries(baseEntries);
        _activeEvent = _createBaseEvent(
          EventStatus.completed,
          winnerName: 'Kamu',
          bonusClaimed: true,
        );
        break;
    }
    _applyDestinationCount();
  }

  @override
  int get destinationCount => _destinationCount;

  @override
  void setDestinationCount(int count) {
    _destinationCount = count.clamp(1, 3);
    applyScenario(_currentScenario);
  }

  void _applyDestinationCount() {
    final count = _destinationCount.clamp(1, _locations.length);
    _locations = [
      for (final loc in _locations.take(count))
        loc.copyWith(totalLocations: count),
    ];
    _leaderboard = _sortAndRankEntries([
      for (final entry in _leaderboard)
        entry.copyWith(
          totalLocations: count,
          keysCount: entry.keysCount > count ? count : entry.keysCount,
          locationsCompleted: entry.locationsCompleted > count
              ? count
              : entry.locationsCompleted,
          claimedKeyTimes: entry.claimedKeyTimes.length > count
              ? (List<DateTime>.of(
                  entry.claimedKeyTimes,
                )..sort()).take(count).toList()
              : entry.claimedKeyTimes,
        ),
    ]);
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
  DateTime get demoNow => _demoNow;

  @override
  void setDemoNow(DateTime date) {
    _demoNow = date;
    final isCompleted = _demoNow.isAfter(DateTime(2026, 10, 24, 23, 59, 59));
    setEventStatusForTesting(
      isCompleted ? EventStatus.completed : EventStatus.active,
    );
  }

  @override
  EventBonusClaimResult claimEventXpBonus() {
    if (_activeEvent.status != EventStatus.completed) {
      return EventBonusClaimResult(
        isSuccess: false,
        message: 'Event belum selesai. Bonus XP hanya dapat diklaim setelah periode event berakhir.',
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
    if (_activeEvent.status == EventStatus.completed) {
      return const EventValidationResult(
        status: EventValidationStatus.eventEnded,
        message: 'Event sudah berakhir. Pos tidak dapat diklaim lagi.',
      );
    }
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

    _locations[locIndex] = loc.copyWith(
      status: EventKeyStatus.claimed,
      claimedAt: DateTime.now(),
    );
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
    List<EventLeaderboardEntry> entries,
  ) {
    final sorted = List<EventLeaderboardEntry>.from(entries);
    sorted.sort(_compareEntries);

    final ranked = <EventLeaderboardEntry>[];
    for (var i = 0; i < sorted.length; i++) {
      final entry = sorted[i];
      final rank = (entry.isCurrentUser && entry.keysCount == 0) ? 18 : i + 1;
      ranked.add(entry.copyWith(rank: rank));
    }
    return ranked;
  }

  static int _compareEntries(EventLeaderboardEntry a, EventLeaderboardEntry b) {
    if (a.keysCount != b.keysCount) {
      return b.keysCount.compareTo(a.keysCount);
    }
    if (a.hasCompletedAll && b.hasCompletedAll) {
      final aDuration = a.completionDuration ?? Duration.zero;
      final bDuration = b.completionDuration ?? Duration.zero;
      if (aDuration != bDuration) {
        return aDuration.compareTo(bDuration);
      }
      final aThirdTime = a.claimedKeyTimes.isNotEmpty
          ? a.claimedKeyTimes.last
          : DateTime.now();
      final bThirdTime = b.claimedKeyTimes.isNotEmpty
          ? b.claimedKeyTimes.last
          : DateTime.now();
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
