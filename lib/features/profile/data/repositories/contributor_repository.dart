import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

class ContributorRepository {
  final List<ContributorDestination> _destinations = [
    const ContributorDestination(
      id: 'dest-1',
      title: 'Jalur Puncak Gunung Gede via Cibodas',
      category: 'Jalur Trekking • Sedang',
      difficulty: 'Sedang',
      region: 'Wonosobo, Jawa Tengah',
      status: ContributorDestinationStatus.active,
      viewsCount: 1200,
      bookmarksCount: 430,
      rating: 4.9,
      reviewsCount: 128,
      distanceKm: 13.5,
      elevationMdpl: 2958,
      poiCount: 4,
      imagePath: 'assets/images/destination_borobudur.png',
    ),
    const ContributorDestination(
      id: 'dest-2',
      title: 'Curug Cikaso & Tebing Bidadari',
      category: 'Wisata Alam Air • Santai',
      difficulty: 'Mudah',
      region: 'Sukabumi, Jawa Barat',
      status: ContributorDestinationStatus.active,
      viewsCount: 850,
      bookmarksCount: 215,
      rating: 4.8,
      reviewsCount: 74,
      distanceKm: 4.8,
      elevationMdpl: 450,
      poiCount: 3,
      imagePath: 'assets/images/destination_curug_lawe.png',
    ),
    const ContributorDestination(
      id: 'dest-3',
      title: 'Ranu Regulo Secret Trail',
      category: 'Hutan Konservasi • Sedang',
      difficulty: 'Sedang',
      region: 'Lumajang, Jawa Timur',
      status: ContributorDestinationStatus.pending,
      viewsCount: 120,
      bookmarksCount: 45,
      rating: 4.7,
      reviewsCount: 12,
      distanceKm: 6.2,
      elevationMdpl: 2100,
      poiCount: 3,
      submissionTime: 'Diajukan 2 jam yang lalu',
      curationNotice: 'Review Tim Viaja! maks. 1x24 jam. Kami memverifikasi koordinat GPS dan kepatuhan konservasi.',
      imagePath: 'assets/images/search/ranu_kumbolo_hd.jpg',
    ),
  ];

  final List<ContributorEvent> _events = [
    const ContributorEvent(
      id: 'event-1',
      title: 'Berburu Cahaya Timur',
      type: ContributorEventType.expedition,
      status: ContributorEventStatus.active,
      startDate: '10 Okt 2026',
      endDate: '24 Okt 2026',
      meetingPoint: 'Basecamp Eksplorasi Timur',
      region: 'Jawa Timur & Jawa Tengah',
      imagePath: 'assets/images/destination_borobudur.png',
      participantsCount: 128,
      maxParticipants: 150,
      briefingTime: '10 Okt 2026 • 08:00 WIB',
      roundTitle: 'JEJAK NUSANTARA · BABAK 01',
      subtitle: 'Pilih lokasi, baca petunjuk, lalu temukan kodenya.',
      grandPrizeTitle: 'Jersey Real Madrid',
      grandPrizeSubtitle: 'Original Official Match Edition',
      grandPrizeBadge: 'GRAND PRIZE',
      bonusXpWinner: 500,
      bonusXpKeyHolder: 300,
      bonusXpParticipant: 100,
      destinations: [
        ContributorEventDestination(
          id: 'kawah_ijen',
          name: 'Kawah Ijen',
          region: 'Banyuwangi, Jawa Timur',
          imagePath: 'assets/images/search/kawah_ijen_hd.jpg',
          secretCode: 'IJEN01',
          clueLandmark:
              'Plang kayu tua elevasi 2.386 mdpl di bibir barat kaldera.',
          clueQrPosition:
              'Tersembunyi di balik tiang penyangga batu belerang sisi utara.',
          clueBestTime: 'Pukul 03.00 - 05.00 WIB sebelum asap belerang tebal menutup jalur.',
        ),
        ContributorEventDestination(
          id: 'ranu_kumbolo',
          name: 'Ranu Kumbolo',
          region: 'TN Bromo Tengger Semeru, Jawa Timur',
          imagePath: 'assets/images/search/ranu_kumbolo_hd.jpg',
          secretCode: 'RANU02',
          clueLandmark: 'Dermaga kayu kecil di tepi danau dekat pos savanna.',
          clueQrPosition:
              'Di balik tiang plang informasi batas konservasi air danau.',
          clueBestTime:
              'Pukul 05.30 - 06.30 WIB saat matahari muncul di celah bukit.',
        ),
        ContributorEventDestination(
          id: 'candi_borobudur',
          name: 'Candi Borobudur',
          region: 'Magelang, Jawa Tengah',
          imagePath: 'assets/images/search/borobudur_hd.jpg',
          secretCode: 'BORO03',
          clueLandmark: 'Plat relief Karmawibhangga di lorong lantai dasar sisi tenggara.',
          clueQrPosition: 'Tersembunyi di dekat batu penanda zona inti candi.',
          clueBestTime:
              'Pukul 06.00 - 08.00 WIB saat gerbang sunrise tour dibuka.',
        ),
      ],
    ),
    const ContributorEvent(
      id: 'event-2',
      title: 'Trekking & Ekspedisi Curug Lawe Ungaran',
      type: ContributorEventType.expedition,
      status: ContributorEventStatus.inProgress,
      startDate: '18 Okt 2026',
      endDate: '20 Okt 2026',
      meetingPoint: 'Stasiun Poncol Semarang',
      region: 'Semarang, Jawa Tengah',
      imagePath: 'assets/images/destination_curug_lawe.png',
      participantsCount: 18,
      maxParticipants: 20,
      briefingTime: 'Briefing Besok Pagi',
      roundTitle: 'EKSPEDISI AIR TERJUN · BABAK 02',
      subtitle: 'Telusuri lereng Gunung Ungaran dan temukan 2 kunci pos.',
      grandPrizeTitle: 'Carrier Petualang 60L',
      grandPrizeSubtitle: 'Viaja Outdoor Series Exclusive',
      grandPrizeBadge: 'GRAND PRIZE',
      bonusXpWinner: 500,
      bonusXpKeyHolder: 300,
      bonusXpParticipant: 100,
      destinations: [
        ContributorEventDestination(
          id: 'ed-4',
          name: 'Curug Lawe Ungaran',
          region: 'Semarang, Jawa Tengah',
          imagePath: 'assets/images/destination_curug_lawe.png',
          secretCode: 'LAWE-KEY-01',
          clueLandmark: 'Jembatan Romantis & Tebing Curug',
          clueQrPosition: 'Papan Peringatan Curug',
          clueBestTime: '08:00 - 12:00 WIB',
        ),
        ContributorEventDestination(
          id: 'ed-5',
          name: 'Curug Benowo',
          region: 'Semarang, Jawa Tengah',
          imagePath: 'assets/images/curuglawe.jpg',
          secretCode: 'BENO-KEY-02',
          clueLandmark: 'Jalur Pipa Air & Batu Berlumut',
          clueQrPosition: 'Pos Peristirahatan 2',
          clueBestTime: '10:00 - 14:00 WIB',
        ),
      ],
    ),
  ];

  final List<ContributorMissionVerification> _missions = [
    const ContributorMissionVerification(
      id: 'm-1',
      missionNumber: 'Misi #01',
      title: 'Foto Check-in Puncak Prau 2.565 MDPL',
      requirement: 'Syarat: Foto Explorer memegang plang puncak Prau.',
      rewardXp: 150,
      badgeReward: 'Badge Explorer',
      explorerName: 'Rakhuy Widy',
      explorerUsername: '@rakhuy_explorer',
      explorerAvatar: 'assets/images/avatar_rakhuy_explorer.png',
      timeAgo: '10 menit lalu',
      proofPhotoPath: 'assets/images/search/borobudur_hd.jpg',
    ),
    const ContributorMissionVerification(
      id: 'm-2',
      missionNumber: 'Misi #02',
      title: 'Aksi Bersih Sampah Ranu Kumbolo',
      requirement: 'Syarat: Foto bukti pengumpulan minimal 1 kantong sampah di area camp.',
      rewardXp: 300,
      badgeReward: 'Eco Pin',
      explorerName: 'Pandji Petualang',
      explorerUsername: '@pandji_petualang',
      explorerAvatar: 'assets/images/feeds/avatar_farel.png',
      timeAgo: '1 jam lalu',
      proofPhotoPath: 'assets/images/search/ranu_kumbolo_hd.jpg',
    ),
    const ContributorMissionVerification(
      id: 'm-3',
      missionNumber: 'Misi #04',
      title: 'Sunset Point King Kong Hill Bromo',
      requirement: 'Syarat: Foto matahari terbenam dengan latar belakang Lautan Pasir Bromo.',
      rewardXp: 200,
      badgeReward: 'Stamp Bromo',
      explorerName: 'Pebri Trekker',
      explorerUsername: '@pebri_trekker',
      explorerAvatar: 'assets/images/feeds/avatar_bahrul.png',
      timeAgo: '2 jam lalu',
      proofPhotoPath: 'assets/images/search/coban_rondo_hd.jpg',
    ),
    const ContributorMissionVerification(
      id: 'm-4',
      missionNumber: 'Misi #05',
      title: 'Susur Goa Jomblang Semanu',
      requirement:
          'Syarat: Foto di bawah Cahaya Surga (Light of Heaven) Goa Jomblang.',
      rewardXp: 250,
      badgeReward: '+250 XP',
      explorerName: 'Reza Auditore',
      explorerUsername: '@reza_adventure',
      explorerAvatar: 'assets/images/feeds/avatar_nduy.png',
      timeAgo: '4 jam lalu',
      proofPhotoPath: 'assets/images/destination_gedong_songo.png',
    ),
  ];

  final List<ContributorParticipant> _participants = [
    const ContributorParticipant(
      id: 'p-1',
      name: 'Nadira Putri',
      code: '#EXP-001',
      gender: 'P',
      tent: 'Pos Kawah Ijen',
      role: 'Pemegang Kunci',
      keysFound: 1,
      totalKeys: 3,
      isCheckedIn: true,
    ),
    const ContributorParticipant(
      id: 'p-2',
      name: 'Dimas Arga',
      code: '#EXP-002',
      gender: 'L',
      tent: 'Pos Ranu Kumbolo',
      role: 'Partisipan',
      keysFound: 0,
      totalKeys: 3,
      isCheckedIn: true,
    ),
    const ContributorParticipant(
      id: 'p-3',
      name: 'Maya Anindya',
      code: '#EXP-003',
      gender: 'P',
      tent: 'Pos Candi Borobudur',
      role: 'Partisipan',
      keysFound: 0,
      totalKeys: 3,
      isCheckedIn: false,
    ),
    const ContributorParticipant(
      id: 'p-4',
      name: 'Bayu Pranata',
      code: '#EXP-004',
      gender: 'L',
      tent: 'Pos Basecamp',
      role: 'Partisipan',
      keysFound: 0,
      totalKeys: 3,
      isCheckedIn: false,
    ),
    const ContributorParticipant(
      id: 'p-5',
      name: 'Salsa Kirana',
      code: '#EXP-005',
      gender: 'P',
      tent: 'Pos Basecamp',
      role: 'Partisipan',
      keysFound: 0,
      totalKeys: 3,
      isCheckedIn: false,
    ),
    const ContributorParticipant(
      id: 'p-6',
      name: 'Raka Mahendra',
      code: '#EXP-006',
      gender: 'L',
      tent: 'Pos Basecamp',
      role: 'Partisipan',
      keysFound: 0,
      totalKeys: 3,
      isCheckedIn: false,
    ),
    const ContributorParticipant(
      id: 'p-7',
      name: 'Intan Larasati',
      code: '#EXP-007',
      gender: 'P',
      tent: 'Pos Basecamp',
      role: 'Partisipan',
      keysFound: 0,
      totalKeys: 3,
      isCheckedIn: false,
    ),
    const ContributorParticipant(
      id: 'p-8',
      name: 'Kamu',
      code: '#EXP-018',
      gender: 'L',
      tent: 'Pos Basecamp',
      role: 'Partisipan',
      keysFound: 0,
      totalKeys: 3,
      isCheckedIn: false,
    ),
  ];

  final List<ContributorPoi> _pois = [
    const ContributorPoi(
      id: 'poi-1',
      name: 'Pos 1: Pos Perizinan Senaru',
      type: 'Pos Perizinan',
      elevationMdpl: 601,
      lat: -8.3612,
      lng: 116.4091,
      isPrimary: false,
    ),
    ContributorPoi(
      id: 'poi-2',
      name: 'Pos 3: Plawangan Senaru Camp Area',
      type: 'Camp Area',
      elevationMdpl: 2641,
      lat: -8.3981,
      lng: 116.4223,
      isPrimary: false,
    ),
    ContributorPoi(
      id: 'poi-3',
      name: 'Pos 2: Sumber Air Pos 2 Montong Satas',
      type: 'Sumber Air & Shelter',
      elevationMdpl: 1500,
      lat: -8.3754,
      lng: 116.4158,
      isPrimary: false,
    ),
    ContributorPoi(
      id: 'poi-4',
      name: 'Puncak: Puncak Mount Rinjani',
      type: 'Viewpoint / Puncak',
      elevationMdpl: 3726,
      lat: -8.4114,
      lng: 116.4572,
      isPrimary: false,
    ),
  ];

  List<ContributorDestination> getDestinations() =>
      List.unmodifiable(_destinations);

  List<ContributorEvent> getEvents() => List.unmodifiable(_events);

  List<ContributorMissionVerification> getMissions() =>
      List.unmodifiable(_missions);

  List<ContributorParticipant> getParticipants() =>
      List.unmodifiable(_participants);

  List<ContributorPoi> getPois() => List.unmodifiable(_pois);

  void addDestination(ContributorDestination destination) {
    _destinations.insert(0, destination);
  }

  void deleteDestination(String destinationId) {
    _destinations.removeWhere((d) => d.id == destinationId);
  }

  void addEvent(ContributorEvent event) {
    _events.insert(0, event);
  }

  void deleteEvent(String eventId) {
    _events.removeWhere((e) => e.id == eventId);
  }

  void kickParticipant(String participantId) {
    _participants.removeWhere((p) => p.id == participantId);
  }

  void toggleParticipantCheckIn(String participantId) {
    final index = _participants.indexWhere((p) => p.id == participantId);
    if (index != -1) {
      _participants[index] = _participants[index].copyWith(
        isCheckedIn: !_participants[index].isCheckedIn,
      );
    }
  }

  void updateEvent(ContributorEvent event) {
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      _events[index] = event;
    }
  }

  void updateEventSchedule(
    String eventId,
    String startDate,
    String endDate, {
    String? briefingTime,
    String? meetingPoint,
    String? region,
  }) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      _events[index] = _events[index].copyWith(
        startDate: startDate,
        endDate: endDate,
        briefingTime: briefingTime,
        meetingPoint: meetingPoint,
        region: region,
      );
    }
  }

  void approveMission(String missionId) {
    final index = _missions.indexWhere((m) => m.id == missionId);
    if (index != -1) {
      _missions[index] = _missions[index].copyWith(
        isApproved: true,
        isRejected: false,
      );
    }
  }

  void rejectMission(String missionId) {
    final index = _missions.indexWhere((m) => m.id == missionId);
    if (index != -1) {
      _missions[index] = _missions[index].copyWith(
        isApproved: false,
        isRejected: true,
      );
    }
  }

  void addMission(ContributorMissionVerification mission) {
    _missions.insert(0, mission);
  }

  void publishEvent(String eventId) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      _events[index] = _events[index].copyWith(
        status: ContributorEventStatus.active,
      );
    }
  }

  void movePoiUp(int index) {
    if (index > 0 && index < _pois.length) {
      final item = _pois.removeAt(index);
      _pois.insert(index - 1, item);
    }
  }

  void movePoiDown(int index) {
    if (index >= 0 && index < _pois.length - 1) {
      final item = _pois.removeAt(index);
      _pois.insert(index + 1, item);
    }
  }

  void addPoi(ContributorPoi poi) {
    _pois.add(poi);
  }

  void deletePoi(int index) {
    if (index >= 0 && index < _pois.length) {
      _pois.removeAt(index);
    }
  }
}
