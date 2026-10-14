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
      curationNotice:
          'Review Tim Viaja! maks. 1x24 jam. Kami memverifikasi koordinat GPS dan kepatuhan konservasi.',
      imagePath: 'assets/images/search/ranu_kumbolo_hd.jpg',
    ),
  ];

  final List<ContributorEvent> _events = [
    const ContributorEvent(
      id: 'event-1',
      title: 'Open Trip Ekspedisi Sunrise Borobudur 2D1N',
      type: ContributorEventType.openTrip,
      status: ContributorEventStatus.active,
      startDate: '12 Okt 2026',
      endDate: '14 Okt 2026',
      meetingPoint: 'Stasiun Tugu Yogyakarta',
      region: 'Magelang, Jawa Tengah',
      imagePath: 'assets/images/destination_borobudur.png',
      participantsCount: 12,
      maxParticipants: 20,
      briefingTime: '16:30 WIB Hari Ini',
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
      requirement:
          'Syarat: Foto bukti pengumpulan minimal 1 kantong sampah di area camp.',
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
      requirement:
          'Syarat: Foto matahari terbenam dengan latar belakang Lautan Pasir Bromo.',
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

  final List<ContributorParticipant> _participants = const [
    ContributorParticipant(
      id: 'p-1',
      name: 'Bima Aditya Pratama',
      code: '#PRU-001',
      gender: 'L',
      tent: 'Tenda Reguler 1',
    ),
    ContributorParticipant(
      id: 'p-2',
      name: 'Siti Sarah Nurhaliza',
      code: '#PRU-002',
      gender: 'P',
      tent: 'Tenda Putri 2',
    ),
    ContributorParticipant(
      id: 'p-3',
      name: 'Reza Firmansyah',
      code: '#PRU-003',
      gender: 'L',
      tent: 'Tenda Reguler 2',
    ),
    ContributorParticipant(
      id: 'p-4',
      name: 'Dian Anggraini Kusuma',
      code: '#PRU-004',
      gender: 'P',
      tent: 'Tenda Putri 1',
    ),
    ContributorParticipant(
      id: 'p-5',
      name: 'Farhan Maulana',
      code: '#PRU-005',
      gender: 'L',
      tent: 'Tenda Reguler 3',
    ),
  ];

  final List<ContributorPoi> _pois = const [
    ContributorPoi(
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
      isPrimary: true,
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

  void updateEventSchedule(String eventId, String startDate, String endDate) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      _events[index] = _events[index].copyWith(
        startDate: startDate,
        endDate: endDate,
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
}
