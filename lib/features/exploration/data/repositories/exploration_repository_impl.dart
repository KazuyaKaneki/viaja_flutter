import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_photo_assets.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/data/mappers/exploration_catalog_mapper.dart';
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
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';

class ExplorationRepositoryImpl implements ExplorationRepository {
  static const double defaultUserLatitude =
      DestinationCatalog.simulatedUserLatitude;
  static const double defaultUserLongitude =
      DestinationCatalog.simulatedUserLongitude;
  static const double atLocationUserLatitude = -7.608220;
  static const double atLocationUserLongitude = 110.203850;

  @override
  final double userLatitude;

  @override
  final double userLongitude;

  final DestinationOverlay overlay;

  const ExplorationRepositoryImpl({
    this.userLatitude = defaultUserLatitude,
    this.userLongitude = defaultUserLongitude,
    this.overlay = const DestinationOverlay.empty(),
    this.catalogExtras = const [],
  });

  /// Catalog destinations that are not part of the built-in Borobudur list
  /// (for example Lawang Sewu); ids already in that list are ignored.
  final List<ExplorationDestination> catalogExtras;

  static Set<String> get builtInIds => {
    for (final destination in _rawDestinations) destination.id,
  };

  List<ExplorationDestination> get _baseDestinations {
    if (catalogExtras.isEmpty) return _rawDestinations;
    final ids = builtInIds;
    return [
      ..._rawDestinations,
      ...catalogExtras.where((destination) => !ids.contains(destination.id)),
    ];
  }

  /// Sample builds list the built-in catalog, with the server's values laid
  /// over matching entries. Release builds only list what the server knows:
  /// matched catalog entries (for their local picture and mission data) and
  /// server-only destinations.
  List<ExplorationDestination> get _destinations {
    if (!SampleData.enabled) return _serverDestinations;
    if (overlay.isEmpty) return _baseDestinations;
    final merged = _baseDestinations.map((destination) {
      final remote = overlay.forCatalogId(destination.id);
      if (remote == null) return destination;
      return _mergeRemote(destination, remote);
    }).toList();
    return [...merged, ...overlay.extras.map(_fromRemote)];
  }

  List<ExplorationDestination> get _serverDestinations {
    final baseById = <String, ExplorationDestination>{
      for (final destination in _baseDestinations) destination.id: destination,
    };
    final result = <ExplorationDestination>[];
    for (final entry in overlay.byCatalogId.entries) {
      final remote = entry.value;
      var base = baseById[entry.key];
      if (base == null) {
        final catalog = DestinationCatalog.byId(entry.key);
        if (catalog != null) {
          base = ExplorationCatalogMapper.fromCatalog(catalog, null);
        }
      }
      if (base != null) {
        result.add(_withoutSampleText(_mergeRemote(base, remote), remote));
      } else {
        result.add(_fromRemote(remote));
      }
    }
    return [...result, ...overlay.extras.map(_fromRemote)];
  }

  static ExplorationDestination _mergeRemote(
    ExplorationDestination destination,
    RemoteDestination remote,
  ) {
    final resolvedAsset = DestinationPhotoAssets.resolveCover(
      remoteUrl: remote.coverImageUrl,
      existingPath: destination.assetPath,
      id: destination.id,
      slug: remote.slug,
      name: remote.name,
    );
    return _withInfo(
      destination.copyWith(
        name: remote.name.isNotEmpty ? remote.name : destination.name,
        latitude: remote.latitude,
        longitude: remote.longitude,
        xpReward: remote.xpReward,
        serverId: remote.id,
        checkInRadiusMeters: remote.checkInRadiusMeters,
        regionLabel: remote.city == null ? null : remote.locationLabel,
        rating: remote.hasReviewStats ? (remote.rating ?? 0) : null,
        reviewCount: remote.reviewCount,
        assetPath: resolvedAsset.isEmpty ? destination.assetPath : resolvedAsset,
        galleryUrls: remote.galleryUrls,
        // Keep 1 photo count when a cover image is available.
        photosCount: remote.photoCount > 0
            ? remote.photoCount
            : (resolvedAsset.isNotEmpty ? 1 : destination.photosCount),
      ),
      remote,
    );
  }

  /// A catalog entry matched to the server keeps its picture but not the
  /// bundled description, weather and hashtags: those are sample text.
  static ExplorationDestination _withoutSampleText(
    ExplorationDestination destination,
    RemoteDestination remote,
  ) {
    final hasCover = destination.assetPath?.trim().isNotEmpty ?? false;
    return destination.copyWith(
      description: remote.description ?? '',
      photosCount: remote.photoCount > 0 ? remote.photoCount : (hasCover ? 1 : 0),
      weatherText: '',
      uvIndexText: '',
      hashtags: const [],
    );
  }

  static ExplorationCategory categoryForRemote(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('kuliner')) return ExplorationCategory.kuliner;
    if (name.contains('bahari') ||
        name.contains('pulau') ||
        name.contains('pantai') ||
        name.contains('mangrove')) {
      return ExplorationCategory.bahari;
    }
    if (name.contains('budaya') ||
        name.contains('candi') ||
        name.contains('sejarah') ||
        name.contains('desa')) {
      return ExplorationCategory.wisataBudaya;
    }
    return ExplorationCategory.gunungAlam;
  }

  /// Replaces catalog hours, price, safety and best-time text with the
  /// server's structured info; text without a server value is kept.
  static ExplorationDestination _withInfo(
    ExplorationDestination destination,
    RemoteDestination remote,
  ) {
    final info = remote.info;
    if (info == null) return destination;
    return destination.copyWith(
      info: info,
      openingHours: info.hoursText(DateTime.now()),
      ticketPrice: info.ticketSummary,
      safetyRules: info.safetyRules.isEmpty ? null : info.safetyRules,
      bestTimeText: info.bestTime,
      weatherText: '',
      uvIndexText: '',
    );
  }

  static ExplorationDestination _fromRemote(RemoteDestination remote) {
    return _withInfo(_fromRemoteBase(remote), remote);
  }

  static ExplorationDestination _fromRemoteBase(RemoteDestination remote) {
    final resolvedAsset = DestinationPhotoAssets.resolveCover(
      remoteUrl: remote.coverImageUrl,
      id: remote.catalogStyleId,
      slug: remote.slug,
      name: remote.name,
    );
    return ExplorationDestination(
      id: remote.catalogStyleId,
      name: remote.name,
      category: categoryForRemote(remote.categoryName),
      latitude: remote.latitude!,
      longitude: remote.longitude!,
      rating: remote.rating ?? 0,
      reviewCount: remote.reviewCount ?? 0,
      xpReward: remote.xpReward,
      isOpen: false,
      openingHours: '',
      ticketPrice: 'Belum ada info',
      address: remote.address ?? remote.locationLabel,
      regionLabel: remote.city == null ? null : remote.locationLabel,
      description: remote.description ?? '',
      serverId: remote.id,
      checkInRadiusMeters: remote.checkInRadiusMeters,
      assetPath: resolvedAsset.isEmpty ? null : resolvedAsset,
      galleryUrls: remote.galleryUrls,
      photosCount: remote.photoCount > 0
          ? remote.photoCount
          : (resolvedAsset.isNotEmpty ? 1 : 0),
    );
  }

  static final List<ExplorationDestination> _rawDestinations = [
    ExplorationDestination(
      id: DestinationCatalog.candiBorobudur.id,
      name: DestinationCatalog.candiBorobudur.name,
      category: ExplorationCategory.wisataBudaya,
      latitude: DestinationCatalog.candiBorobudur.latitude,
      longitude: DestinationCatalog.candiBorobudur.longitude,
      rating: DestinationCatalog.candiBorobudur.rating,
      reviewCount: DestinationCatalog.candiBorobudur.reviewCount,
      xpReward: DestinationCatalog.candiBorobudur.xpReward,
      isOpen: true,
      openingHours: DestinationCatalog.candiBorobudur.openingHours,
      ticketPrice: DestinationCatalog.candiBorobudur.ticketPrice,
      isVerified: true,
      trendingRank: 1,
      isVisited: true,
      isHiddenGem: false,
      photosCount: 24,
      address: DestinationCatalog.candiBorobudur.location,
      description: 'Candi Borobudur adalah mahakarya arsitektur Buddha terbesar di dunia yang dibangun pada abad ke-8 dan ke-9 Masehi semasa Dinasti Syailendra. Kompleks candi ini dihiasi ribuan panel relief dan ratusan stupa megah yang memancarkan pesona sejarah dan spiritualitas luhur nusantara.',
      safetyRules: [
        'Gunakan alas kaki yang disediakan',
        'Dilarang menyentuh relief',
        'Jaga jarak di tangga curam',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Rendah (2)',
      bestTimeText: '06:30 – 09:00 WIB',
      hashtags: ['#Sejarah', '#Budaya', '#FotoSpot'],
      assetPath: DestinationCatalog.candiBorobudur.imagePath,
      mission: ExplorationMission(
        id: DestinationCatalog.candiBorobudur.mission!.id,
        title: DestinationCatalog.candiBorobudur.mission!.title,
        xpReward: DestinationCatalog.candiBorobudur.mission!.xpReward,
        waypointCount: DestinationCatalog.candiBorobudur.mission!.waypointCount,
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
      id: DestinationCatalog.candiPawon.id,
      name: DestinationCatalog.candiPawon.name,
      category: ExplorationCategory.wisataBudaya,
      latitude: DestinationCatalog.candiPawon.latitude,
      longitude: DestinationCatalog.candiPawon.longitude,
      rating: DestinationCatalog.candiPawon.rating,
      reviewCount: DestinationCatalog.candiPawon.reviewCount,
      xpReward: DestinationCatalog.candiPawon.xpReward,
      isOpen: true,
      openingHours: DestinationCatalog.candiPawon.openingHours,
      ticketPrice: DestinationCatalog.candiPawon.ticketPrice,
      isVerified: true,
      trendingRank: 3,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: DestinationCatalog.candiPawon.location,
      description: 'Destinasi wisata cagar budaya di kawasan Magelang yang kaya akan nilai sejarah dan arsitektur kuno.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
      assetPath: DestinationCatalog.candiPawon.imagePath,
    ),
    ExplorationDestination(
      id: DestinationCatalog.svargabumiBorobudur.id,
      name: DestinationCatalog.svargabumiBorobudur.name,
      category: ExplorationCategory.gunungAlam,
      latitude: DestinationCatalog.svargabumiBorobudur.latitude,
      longitude: DestinationCatalog.svargabumiBorobudur.longitude,
      rating: DestinationCatalog.svargabumiBorobudur.rating,
      reviewCount: DestinationCatalog.svargabumiBorobudur.reviewCount,
      xpReward: DestinationCatalog.svargabumiBorobudur.xpReward,
      isOpen: false,
      openingHours: DestinationCatalog.svargabumiBorobudur.openingHours,
      ticketPrice: DestinationCatalog.svargabumiBorobudur.ticketPrice,
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: DestinationCatalog.svargabumiBorobudur.location,
      description: 'Destinasi wisata alam di kawasan Magelang yang menyajikan panorama asri dan udara sejuk pegunungan.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#GunungAlam', '#Magelang', '#Eksplorasi'],
      assetPath: DestinationCatalog.svargabumiBorobudur.imagePath,
    ),
    ExplorationDestination(
      id: DestinationCatalog.bukitDagi.id,
      name: DestinationCatalog.bukitDagi.name,
      category: ExplorationCategory.gunungAlam,
      latitude: DestinationCatalog.bukitDagi.latitude,
      longitude: DestinationCatalog.bukitDagi.longitude,
      rating: DestinationCatalog.bukitDagi.rating,
      reviewCount: DestinationCatalog.bukitDagi.reviewCount,
      xpReward: DestinationCatalog.bukitDagi.xpReward,
      isOpen: true,
      openingHours: DestinationCatalog.bukitDagi.openingHours,
      ticketPrice: DestinationCatalog.bukitDagi.ticketPrice,
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: true,
      photosCount: 12,
      address: DestinationCatalog.bukitDagi.location,
      description: 'Destinasi wisata alam di kawasan Magelang yang menyajikan panorama asri dan udara sejuk pegunungan.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#GunungAlam', '#Magelang', '#HiddenGem'],
      assetPath: DestinationCatalog.bukitDagi.imagePath,
    ),
    ExplorationDestination(
      id: DestinationCatalog.desaWisataCandirejo.id,
      name: DestinationCatalog.desaWisataCandirejo.name,
      category: ExplorationCategory.wisataBudaya,
      latitude: DestinationCatalog.desaWisataCandirejo.latitude,
      longitude: DestinationCatalog.desaWisataCandirejo.longitude,
      rating: DestinationCatalog.desaWisataCandirejo.rating,
      reviewCount: DestinationCatalog.desaWisataCandirejo.reviewCount,
      xpReward: DestinationCatalog.desaWisataCandirejo.xpReward,
      isOpen: true,
      openingHours: DestinationCatalog.desaWisataCandirejo.openingHours,
      ticketPrice: DestinationCatalog.desaWisataCandirejo.ticketPrice,
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: DestinationCatalog.desaWisataCandirejo.location,
      description: 'Destinasi wisata cagar budaya di kawasan Magelang yang kaya akan nilai sejarah dan kearifan lokal.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
      assetPath: DestinationCatalog.desaWisataCandirejo.imagePath,
    ),
    ExplorationDestination(
      id: DestinationCatalog.candiMendut.id,
      name: DestinationCatalog.candiMendut.name,
      category: ExplorationCategory.wisataBudaya,
      latitude: DestinationCatalog.candiMendut.latitude,
      longitude: DestinationCatalog.candiMendut.longitude,
      rating: DestinationCatalog.candiMendut.rating,
      reviewCount: DestinationCatalog.candiMendut.reviewCount,
      xpReward: DestinationCatalog.candiMendut.xpReward,
      isOpen: true,
      openingHours: DestinationCatalog.candiMendut.openingHours,
      ticketPrice: DestinationCatalog.candiMendut.ticketPrice,
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: DestinationCatalog.candiMendut.location,
      description: 'Destinasi wisata cagar budaya di kawasan Magelang yang kaya akan nilai sejarah dan arsitektur kuno.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
      assetPath: DestinationCatalog.candiMendut.imagePath,
    ),
    ExplorationDestination(
      id: DestinationCatalog.punthukSetumbu.id,
      name: DestinationCatalog.punthukSetumbu.name,
      category: ExplorationCategory.gunungAlam,
      latitude: DestinationCatalog.punthukSetumbu.latitude,
      longitude: DestinationCatalog.punthukSetumbu.longitude,
      rating: DestinationCatalog.punthukSetumbu.rating,
      reviewCount: DestinationCatalog.punthukSetumbu.reviewCount,
      xpReward: DestinationCatalog.punthukSetumbu.xpReward,
      isOpen: true,
      openingHours: DestinationCatalog.punthukSetumbu.openingHours,
      ticketPrice: DestinationCatalog.punthukSetumbu.ticketPrice,
      isVerified: true,
      trendingRank: 2,
      isVisited: false,
      isHiddenGem: true,
      photosCount: 12,
      address: DestinationCatalog.punthukSetumbu.location,
      description: 'Destinasi wisata alam di kawasan Magelang yang menyajikan panorama asri dan pemandangan perbukitan.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#GunungAlam', '#Magelang', '#HiddenGem'],
      assetPath: DestinationCatalog.punthukSetumbu.imagePath,
    ),
    ExplorationDestination(
      id: DestinationCatalog.bukitRhema.id,
      name: DestinationCatalog.bukitRhema.name,
      category: ExplorationCategory.wisataBudaya,
      latitude: DestinationCatalog.bukitRhema.latitude,
      longitude: DestinationCatalog.bukitRhema.longitude,
      rating: DestinationCatalog.bukitRhema.rating,
      reviewCount: DestinationCatalog.bukitRhema.reviewCount,
      xpReward: DestinationCatalog.bukitRhema.xpReward,
      isOpen: true,
      openingHours: DestinationCatalog.bukitRhema.openingHours,
      ticketPrice: DestinationCatalog.bukitRhema.ticketPrice,
      isVerified: true,
      trendingRank: null,
      isVisited: false,
      isHiddenGem: false,
      photosCount: 12,
      address: DestinationCatalog.bukitRhema.location,
      description: 'Destinasi wisata cagar budaya di kawasan Magelang yang menyajikan pemandangan alam dan bangunan khas.',
      safetyRules: [
        'Patuhi petunjuk petugas di lokasi',
        'Jaga kebersihan dan kelestarian area',
      ],
      weatherText: '26°C · Cerah Berawan',
      uvIndexText: 'Indeks UV Sedang (3)',
      bestTimeText: '08:00 – 16:00 WIB',
      hashtags: ['#WisataBudaya', '#Magelang', '#Eksplorasi'],
      assetPath: DestinationCatalog.bukitRhema.imagePath,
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
      _destinations,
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
    double? centerLatitude,
    double? centerLongitude,
    String? regionId,
  }) {
    final allAttached = _attachComputedProperties(
      _destinations,
      currentTime,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
      checkedInIds: checkedInIds,
    );
    var result = allAttached;

    if (regionId != null &&
        regionId.isNotEmpty &&
        regionId != ExplorationRegions.allRegionId) {
      final idMap = ExplorationRegions.regionIdMap(allAttached);
      result = result.where((d) => idMap[d.id] == regionId).toList();
    }

    final queryTerms = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'[\s,/&]+'))
        .where((term) => term.isNotEmpty)
        .toList();
    if (queryTerms.isNotEmpty) {
      result = result.where((d) {
        final searchable = [
          d.name,
          d.address,
          d.category.label,
          ...d.hashtags,
        ].join(' ').toLowerCase();
        return queryTerms.every(searchable.contains);
      }).toList();
    }

    if (filters.selectedCategories.isNotEmpty) {
      result = result
          .where((d) => filters.selectedCategories.contains(d.category))
          .toList();
    }

    // Distance filtering is optional (null = Bebas across the whole selected
    // region). When set, distances are measured from the search center.
    final maxRadiusKm = filters.maxRadiusKm;
    if (maxRadiusKm != null) {
      result = result.where((d) {
        final meters = centerLatitude != null && centerLongitude != null
            ? HaversineDistanceCalculator.calculateDistanceMeters(
                centerLatitude,
                centerLongitude,
                d.latitude,
                d.longitude,
              )
            : (d.distanceMeters ?? 0.0);
        return meters / 1000.0 <= maxRadiusKm;
      }).toList();
    }

    if (filters.onlyOpenNow) {
      result = result.where((d) => d.isOpen).toList();
    }

    if (filters.minRating > 0.0) {
      result = result.where((d) => d.rating >= filters.minRating).toList();
    }

    final maxTicketPrice = filters.maxTicketPrice;
    if (maxTicketPrice != null) {
      result = result.where((d) {
        final price = d.ticketPriceValue;
        return price != null && price <= maxTicketPrice;
      }).toList();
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
          result.sort(
            (a, b) =>
                (a.distanceMeters ?? 0.0).compareTo(b.distanceMeters ?? 0.0),
          );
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
        case ExplorationSortBy.cheapest:
          // Unknown prices go last, never guessed as cheap.
          result.sort((a, b) {
            final aPrice = a.ticketPriceValue;
            final bPrice = b.ticketPriceValue;
            if (aPrice != bPrice) {
              if (aPrice == null) return 1;
              if (bPrice == null) return -1;
              return aPrice.compareTo(bPrice);
            }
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
    final now = currentTime ?? DateTime.now();
    final effLat = userLatitude ?? this.userLatitude;
    final effLon = userLongitude ?? this.userLongitude;

    return destinations.map((d) {
      final distance = HaversineDistanceCalculator.calculateDistanceMeters(
        effLat,
        effLon,
        d.latitude,
        d.longitude,
      );
      // Unknown hours count as not open, so "Buka sekarang" never guesses.
      final isOpen = d.schedule?.isOpenAt(now) ?? false;
      final isVisited = d.isVisited || checkedInIds.contains(d.id);
      return d.copyWith(
        distanceMeters: distance,
        isOpen: isOpen,
        isVisited: isVisited,
      );
    }).toList();
  }

  @override
  List<ExplorationWaypointTask> getMissionWaypoints(String missionId) {
    // The built-in Borobudur route is sample content; release builds only
    // run missions whose waypoints come from the server.
    if (!SampleData.enabled) return const [];
    if (missionId == 'mgl-borobudur-challenge' || missionId == 'm-borobudur') {
      return borobudurWaypointTasks;
    }
    return const [];
  }
}
