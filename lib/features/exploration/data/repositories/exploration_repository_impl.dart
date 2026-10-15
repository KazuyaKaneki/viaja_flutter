import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_geo_point.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sort_by.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_sub_filter.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_waypoint_task.dart';
import 'package:viaja_app/features/exploration/domain/repositories/exploration_repository.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';

class ExplorationRepositoryImpl implements ExplorationRepository {
  static const double defaultUserLatitude = -7.609500;
  static const double defaultUserLongitude = 110.206500;
  static const double atLocationUserLatitude = -7.608220;
  static const double atLocationUserLongitude = 110.203850;

  @override
  final double userLatitude;

  @override
  final double userLongitude;

  const ExplorationRepositoryImpl({
    this.userLatitude = defaultUserLatitude,
    this.userLongitude = defaultUserLongitude,
  });

  static const List<ExplorationDestination> _rawDestinations = [
    ExplorationDestination(
      id: 'candi-borobudur',
      name: 'Candi Borobudur',
      category: ExplorationCategory.wisataBudaya,
      latitude: -7.607874,
      longitude: 110.203751,
      rating: 4.9,
      reviewCount: 1200,
      xpReward: 350,
      isOpen: true,
      openingHours: '06:30–17:00',
      ticketPrice: 'Rp 50.000',
      isVerified: true,
      trendingRank: 1,
      isVisited: true,
      isHiddenGem: false,
      photosCount: 24,
      address: 'Magelang, Jawa Tengah',
      description:
          'Candi Borobudur adalah mahakarya arsitektur Buddha terbesar di dunia yang dibangun pada abad ke-8 dan ke-9 Masehi semasa Dinasti Syailendra. [DUMMY] Kompleks candi ini dihiasi ribuan panel relief dan ratusan stupa megah yang memancarkan pesona sejarah dan spiritualitas luhur nusantara.',
      safetyRules: [
        'Gunakan alas kaki yang disediakan',
        'Dilarang menyentuh relief',
        'Jaga jarak di tangga curam',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Rendah (2)',
      bestTimeText: '06:30 – 09:00 WIB',
      hashtags: ['#Sejarah', '#Budaya', '#FotoSpot'],
      assetPath: 'assets/images/destination_borobudur.png',
      mission: ExplorationMission(
        id: 'mgl-borobudur-challenge',
        title: 'Tantangan Borobudur',
        xpReward: 1200,
        waypointCount: 5,
        durationMinutes: 80,
        difficulty: 'Tingkat Sedang',
        unlockedOnlyAtLocation: true,
        waypoints: [
          ExplorationGeoPoint(
            latitude: -7.607874,
            longitude: 110.205500,
            label: 'Gerbang Utama',
          ),
          ExplorationGeoPoint(
            latitude: -7.609400,
            longitude: 110.203751,
            label: 'Relief Barat',
          ),
          ExplorationGeoPoint(
            latitude: -7.607874,
            longitude: 110.201800,
            label: 'Relief Karmawibhangga',
          ),
          ExplorationGeoPoint(
            latitude: -7.606300,
            longitude: 110.203751,
            label: 'Stupa Utama',
          ),
          ExplorationGeoPoint(
            latitude: -7.607200,
            longitude: 110.203100,
            label: 'Taman Aksobya',
          ),
        ],
      ),
    ),
    ExplorationDestination(
      id: 'candi-pawon',
      name: 'Candi Pawon',
      category: ExplorationCategory.wisataBudaya,
      latitude: -7.603400,
      longitude: 110.219600,
      rating: 4.5,
      reviewCount: 340,
      xpReward: 200,
      isOpen: true,
      openingHours: '08:00–17:00',
      ticketPrice: 'Info di lokasi',
      isVerified: true,
      trendingRank: 3,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: 'Kab. Magelang, Jawa Tengah',
      description:
          '[DUMMY] Destinasi wisata cagar budaya di kawasan Magelang yang kaya akan nilai sejarah dan arsitektur kuno.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
    ),
    ExplorationDestination(
      id: 'svargabumi-borobudur',
      name: 'Svargabumi Borobudur',
      category: ExplorationCategory.gunungAlam,
      latitude: -7.591000,
      longitude: 110.202500,
      rating: 4.5,
      reviewCount: 520,
      xpReward: 150,
      isOpen: false,
      openingHours: '14:00–20:00',
      ticketPrice: 'Info di lokasi',
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: 'Kab. Magelang, Jawa Tengah',
      description:
          '[DUMMY] Destinasi wisata alam di kawasan Magelang yang menyajikan panorama asri dan udara sejuk pegunungan.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#GunungAlam', '#Magelang', '#Eksplorasi'],
    ),
    ExplorationDestination(
      id: 'bukit-dagi',
      name: 'Bukit Dagi',
      category: ExplorationCategory.gunungAlam,
      latitude: -7.588000,
      longitude: 110.199800,
      rating: 4.7,
      reviewCount: 280,
      xpReward: 200,
      isOpen: true,
      openingHours: '06:00–18:00',
      ticketPrice: 'Info di lokasi',
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: true,
      photosCount: 12,
      address: 'Kab. Magelang, Jawa Tengah',
      description:
          '[DUMMY] Destinasi wisata alam di kawasan Magelang yang menyajikan panorama asri dan udara sejuk pegunungan.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#GunungAlam', '#Magelang', '#HiddenGem'],
    ),
    ExplorationDestination(
      id: 'desa-wisata-candirejo',
      name: 'Desa Wisata Candirejo',
      category: ExplorationCategory.wisataBudaya,
      latitude: -7.618000,
      longitude: 110.233300,
      rating: 4.6,
      reviewCount: 410,
      xpReward: 200,
      isOpen: true,
      openingHours: '08:00–17:00',
      ticketPrice: 'Info di lokasi',
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: 'Kab. Magelang, Jawa Tengah',
      description:
          '[DUMMY] Destinasi wisata cagar budaya di kawasan Magelang yang kaya akan nilai sejarah dan kearifan lokal.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
    ),
    ExplorationDestination(
      id: 'candi-mendut',
      name: 'Candi Mendut',
      category: ExplorationCategory.wisataBudaya,
      latitude: -7.604500,
      longitude: 110.237800,
      rating: 4.6,
      reviewCount: 310,
      xpReward: 200,
      isOpen: true,
      openingHours: '07:00–17:00',
      ticketPrice: 'Info di lokasi',
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: 'Kab. Magelang, Jawa Tengah',
      description:
          '[DUMMY] Destinasi wisata cagar budaya di kawasan Magelang yang kaya akan nilai sejarah dan arsitektur kuno.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
    ),
    ExplorationDestination(
      id: 'punthuk-setumbu',
      name: 'Punthuk Setumbu',
      category: ExplorationCategory.gunungAlam,
      latitude: -7.606200,
      longitude: 110.172200,
      rating: 4.8,
      reviewCount: 850,
      xpReward: 250,
      isOpen: true,
      openingHours: '04:00–17:00',
      ticketPrice: 'Info di lokasi',
      isVerified: true,
      trendingRank: 2,
      isVisited: false,
      isHiddenGem: true,
      photosCount: 12,
      address: 'Kab. Magelang, Jawa Tengah',
      description:
          '[DUMMY] Destinasi wisata alam di kawasan Magelang yang menyajikan panorama asri dan pemandangan perbukitan.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#GunungAlam', '#Magelang', '#HiddenGem'],
      assetPath: 'assets/images/quest_sunrise_setumbu.png',
    ),
    ExplorationDestination(
      id: 'bukit-rhema',
      name: 'Bukit Rhema (Gereja Ayam)',
      category: ExplorationCategory.wisataBudaya,
      latitude: -7.606000,
      longitude: 110.165800,
      rating: 4.7,
      reviewCount: 640,
      xpReward: 250,
      isOpen: true,
      openingHours: '06:00–17:00',
      ticketPrice: 'Info di lokasi',
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: 'Kab. Magelang, Jawa Tengah',
      description:
          '[DUMMY] Destinasi wisata cagar budaya di kawasan Magelang yang menyajikan pemandangan alam dan bangunan khas.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
      assetPath: 'assets/images/quest_bukit_rhema.png',
    ),
  ];

  @override
  List<ExplorationDestination> getAllDestinations({
    DateTime? currentTime,
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  }) {
    return _attachComputedProperties(
      _rawDestinations,
      currentTime,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
      checkedInIds: checkedInIds,
    );
  }

  @override
  List<ExplorationDestination> queryDestinations({
    required ExplorationFilters filters,
    required ExplorationTab tab,
    required ExplorationSortBy sortBy,
    String query = '',
    Set<String> favoriteIds = const {},
    Set<ExplorationSubFilter> subFilters = const {},
    Set<String> checkedInIds = const {},
    double? userLatitude,
    double? userLongitude,
    DateTime? currentTime,
  }) {
    var result = _attachComputedProperties(
      _rawDestinations,
      currentTime,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
      checkedInIds: checkedInIds,
    );

    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isNotEmpty) {
      result = result
          .where((d) => d.name.toLowerCase().contains(cleanQuery))
          .toList();
    }

    if (filters.selectedCategories.isNotEmpty) {
      result = result
          .where((d) => filters.selectedCategories.contains(d.category))
          .toList();
    }

    result = result.where((d) {
      final km = (d.distanceMeters ?? 0.0) / 1000.0;
      return km <= filters.maxRadiusKm;
    }).toList();

    if (filters.onlyOpenNow) {
      result = result.where((d) => d.isOpen).toList();
    }

    if (filters.minRating > 0.0) {
      result = result.where((d) => d.rating >= filters.minRating).toList();
    }

    if (subFilters.contains(ExplorationSubFilter.favorite)) {
      result = result.where((d) => favoriteIds.contains(d.id)).toList();
    }
    if (subFilters.contains(ExplorationSubFilter.visited)) {
      result = result
          .where((d) => d.isVisited || checkedInIds.contains(d.id))
          .toList();
    }
    if (subFilters.contains(ExplorationSubFilter.hiddenGems)) {
      result = result.where((d) => d.isHiddenGem).toList();
    }

    if (tab == ExplorationTab.popular) {
      result.sort((a, b) {
        final aRank = a.trendingRank ?? 999;
        final bRank = b.trendingRank ?? 999;
        if (aRank != bRank) return aRank.compareTo(bRank);
        final ratingComp = b.rating.compareTo(a.rating);
        if (ratingComp != 0) return ratingComp;
        return (a.distanceMeters ?? 0.0).compareTo(b.distanceMeters ?? 0.0);
      });
    } else {
      switch (sortBy) {
        case ExplorationSortBy.distance:
          result.sort((a, b) =>
              (a.distanceMeters ?? 0.0).compareTo(b.distanceMeters ?? 0.0));
          break;
        case ExplorationSortBy.rating:
          result.sort((a, b) {
            final comp = b.rating.compareTo(a.rating);
            if (comp != 0) return comp;
            return (a.distanceMeters ?? 0.0).compareTo(b.distanceMeters ?? 0.0);
          });
          break;
        case ExplorationSortBy.xp:
          result.sort((a, b) {
            final comp = b.xpReward.compareTo(a.xpReward);
            if (comp != 0) return comp;
            return (a.distanceMeters ?? 0.0).compareTo(b.distanceMeters ?? 0.0);
          });
          break;
      }
    }

    return List.unmodifiable(result);
  }

  @override
  ExplorationDestination? getDestinationById(
    String id, {
    DateTime? currentTime,
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  }) {
    for (final d in getAllDestinations(
      currentTime: currentTime,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
      checkedInIds: checkedInIds,
    )) {
      if (d.id == id) return d;
    }
    return null;
  }

  List<ExplorationDestination> _attachComputedProperties(
    List<ExplorationDestination> destinations,
    DateTime? currentTime, {
    double? userLatitude,
    double? userLongitude,
    Set<String> checkedInIds = const {},
  }) {
    final now = currentTime ?? DateTime(2026, 10, 13, 10, 0);
    final effLat = userLatitude ?? this.userLatitude;
    final effLon = userLongitude ?? this.userLongitude;

    return destinations.map((d) {
      final distance = HaversineDistanceCalculator.calculateDistanceMeters(
        effLat,
        effLon,
        d.latitude,
        d.longitude,
      );
      final isOpen = _isDestinationOpen(d.openingHours, now);
      final isVisited = d.isVisited || checkedInIds.contains(d.id);
      return d.copyWith(
        distanceMeters: distance,
        isOpen: isOpen,
        isVisited: isVisited,
      );
    }).toList();
  }

  bool _isDestinationOpen(String openingHours, DateTime currentTime) {
    try {
      final parts = openingHours.split('–');
      if (parts.length != 2) return true;
      final startParts = parts[0].trim().split(':');
      final endParts = parts[1].trim().split(':');
      final startMinutes =
          int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
      final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
      final currentMinutes = currentTime.hour * 60 + currentTime.minute;
      return currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    } catch (_) {
      return true;
    }
  }

  @override
  List<ExplorationWaypointTask> getMissionWaypoints(String missionId) {
    if (missionId == 'mgl-borobudur-challenge' || missionId == 'm-borobudur') {
      return borobudurWaypointTasks;
    }
    return const [];
  }
}
