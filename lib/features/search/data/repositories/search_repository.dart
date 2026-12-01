import 'package:viaja_app/core/config/sample_data.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/destination_photo_assets.dart';
import 'package:flutter/material.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';

class SearchRepository {
  final List<DestinationReview> _reviews = [
    const DestinationReview(
      destinationId: DestinationCatalog.candiBorobudurId,
      author: 'Arkancung123',
      avatarPath: 'assets/images/avatar_default.png',
      authorLevel: 'Level 12 Wayfarer',
      dateLabel: '2 hari lalu',
      rating: 5,
      message: 'Check-in GPS sangat mulus lewat Viaja! Misi Karmawibhangga menantang banget tapi seru saat menemukan ukiran tersembunyi. Datanglah pagi hari sekitar 07.00 untuk udara sejuk dan foto terbaik.',
      photos: ['assets/images/foto_gallery_1.png'],
    ),
    const DestinationReview(
      destinationId: DestinationCatalog.candiBorobudurId,
      author: 'Nadia Putri',
      avatarPath: 'assets/images/avatar_default.png',
      authorLevel: 'Level 8 Explorer',
      dateLabel: '5 hari lalu',
      rating: 5,
      message: 'Tempatnya luar biasa indah dan bersejarah. Datang pagi supaya suasananya lebih tenang dan bisa menikmati matahari terbit.',
      photos: ['assets/images/foto_gallery_1.png'],
    ),
    const DestinationReview(
      destinationId: DestinationCatalog.candiBorobudurId,
      author: 'Bahrul Explorer',
      avatarPath: 'assets/images/avatar_default.png',
      authorLevel: 'Level 10 Wanderer',
      dateLabel: '2 minggu lalu',
      rating: 4,
      message: 'Pemandangannya bagus sekali. Sebaiknya memakai alas kaki yang nyaman karena banyak anak tangga.',
    ),
    const DestinationReview(
      destinationId: DestinationCatalog.kawahIjenId,
      author: 'Farel Ramadhan',
      avatarPath: 'assets/images/avatar_default.png',
      authorLevel: 'Level 14 Trailblazer',
      dateLabel: '3 hari lalu',
      rating: 5,
      message: 'Blue fire-nya keren banget. Persiapkan jaket dan stamina untuk pendakian malam.',
    ),
    const DestinationReview(
      destinationId: DestinationCatalog.pantaiPinkId,
      author: 'Rakhuy Explorer',
      avatarPath: 'assets/images/avatar_default.png',
      authorLevel: 'Level 9 Voyager',
      dateLabel: '5 hari lalu',
      rating: 5,
      message: 'Airnya jernih dan pasirnya unik. Jangan lupa membawa perlengkapan snorkeling sendiri.',
    ),
  ];

  late final List<Destination> _destinations = [
    _build(
      DestinationCatalog.ranuKumbolo,
      description: 'Danau air tawar eksotis berketinggian 2.400 mdpl di jalur pendakian Gunung Semeru yang terkenal dengan panorama matahari terbitnya.',
      about: 'Ranu Kumbolo adalah danau alami di jalur pendakian Gunung Semeru. Dikelilingi perbukitan hijau, tempat ini menjadi lokasi istirahat favorit pendaki dan dikenal dengan panorama matahari terbitnya.',
      tags: const ['Level Sedang', 'Camping Ground'],
      trekDuration: '~4.5 Jam Trek',
      adventureCategory: 'Gunung & Alam',
      difficulty: 'Sedang',
      facilities: const [
        'Area istirahat',
        'Pos pendakian',
        'Sumber air',
        'Toilet umum',
        'Shelter tenda',
        'Pos medis',
      ],
      tagline: 'DANAU SURGA SEMERU',
      fullAddress: 'Kawasan TN Bromo Tengger Semeru, Lumajang, Jawa Timur',
      missionDescription: 'Abadikan kabut pagi di bibir danau dan selesaikan tantangan waypoint Tanjakan Cinta.',
      weatherTemperature: 15,
      weatherCondition: 'Kabut Sejuk',
      bestVisitTime: '05:00 - 07:30 WIB',
      uvIndex: 'Rendah (1)',
      facilityStatus: 'Standar Pendakian',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Area Istirahat',
          icon: Icons.chair_alt_outlined,
        ),
        DestinationFacilityItem(
          name: 'Pos Pendakian',
          icon: Icons.flag_outlined,
        ),
        DestinationFacilityItem(
          name: 'Sumber Air',
          icon: Icons.water_drop_outlined,
        ),
        DestinationFacilityItem(name: 'Toilet Umum', icon: Icons.wc_rounded),
        DestinationFacilityItem(
          name: 'Shelter Tenda',
          icon: Icons.cottage_outlined,
        ),
        DestinationFacilityItem(
          name: 'Pos Medis',
          icon: Icons.medical_services_outlined,
        ),
      ],
    ),
    _build(
      DestinationCatalog.kawahIjen,
      description: 'Saksikan fenomena api biru dan danau kawah berwarna toska dari puncak Ijen.',
      about: 'Kawah Ijen terkenal dengan fenomena blue fire yang langka dan danau kawah berwarna biru kehijauan. Pendakian malam memberi kesempatan untuk melihat api biru sebelum matahari terbit.',
      tags: const ['Pendakian', 'Blue Fire', 'Populer'],
      trekDuration: '~2.5 Jam Trek',
      adventureCategory: 'Gunung & Alam',
      difficulty: 'Sulit',
      facilities: const [
        'Pos pendakian',
        'Pemandu lokal',
        'Sewa masker',
        'Parkir luas',
        'Warung makan',
        'Mushola',
      ],
      tagline: 'API BIRU ABADI',
      fullAddress: 'Kec. Licin, Kabupaten Banyuwangi, Jawa Timur',
      missionDescription: 'Jelajahi jalur kawah dan temukan fenomena api biru langka sebelum fajar menyingsing.',
      weatherTemperature: 18,
      weatherCondition: 'Cerah Berangin',
      bestVisitTime: '02:00 - 05:30 WIB',
      uvIndex: 'Sedang (3)',
      facilityStatus: 'Lengkap & Terawat',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Pos Pendakian',
          icon: Icons.flag_outlined,
        ),
        DestinationFacilityItem(
          name: 'Pemandu Lokal',
          icon: Icons.person_outline_rounded,
        ),
        DestinationFacilityItem(
          name: 'Sewa Masker',
          icon: Icons.masks_outlined,
        ),
        DestinationFacilityItem(
          name: 'Parkir Luas',
          icon: Icons.local_parking_outlined,
        ),
        DestinationFacilityItem(
          name: 'Warung Makan',
          icon: Icons.restaurant_outlined,
        ),
        DestinationFacilityItem(name: 'Mushola', icon: Icons.mosque_outlined),
      ],
    ),
    _build(
      DestinationCatalog.candiBorobudur,
      description: 'Jelajahi warisan dunia dengan relief bersejarah dan pemandangan perbukitan.',
      about: 'Candi Borobudur adalah mahakarya arsitektur Buddha terbesar di dunia yang dibangun pada abad ke-8 dan ke-9 Masehi semasa Dinasti Syailendra. Bangunan ini dihiasi ribuan panel relief naratif dan stupa berlubang yang mengelilingi stupa induk agung di puncak monumen.',
      tags: const ['Warisan Dunia', 'Sejarah', 'Favorit'],
      trekDuration: '~1 Jam Jelajah',
      adventureCategory: 'Wisata Budaya',
      difficulty: 'Santai',
      facilities: const [
        'Parkir Luas',
        'Mushola',
        'Pemandu Resmi',
        'Akses Difabel',
        'Kafe & Kuliner',
        'Pusat Oleh-oleh',
      ],
      tagline: 'IKON NUSANTARA',
      fullAddress: 'Jl. Badrawati, Kw. Candi Borobudur, Magelang, Jawa Tengah',
      missionDescription: 'Selesaikan 5 waypoint di kompleks candi, termasuk Relief Karmawibhangga dan Stupa Utama, untuk membuka lencana Penjelajah Sejarah.',
      weatherTemperature: 26,
      weatherCondition: 'Cerah Berawan',
      bestVisitTime: '06:30 - 09:00 WIB',
      uvIndex: 'Rendah (2)',
      facilityStatus: 'Lengkap & Terawat',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Parkir Luas',
          icon: Icons.local_parking_outlined,
        ),
        DestinationFacilityItem(name: 'Mushola', icon: Icons.mosque_outlined),
        DestinationFacilityItem(
          name: 'Pemandu Resmi',
          icon: Icons.person_outline_rounded,
        ),
        DestinationFacilityItem(
          name: 'Akses Difabel',
          icon: Icons.accessible_rounded,
        ),
        DestinationFacilityItem(
          name: 'Kafe & Kuliner',
          icon: Icons.local_cafe_outlined,
        ),
        DestinationFacilityItem(
          name: 'Pusat Oleh-oleh',
          icon: Icons.shopping_bag_outlined,
        ),
      ],
    ),
    _build(
      DestinationCatalog.pantaiPink,
      description: 'Nikmati pantai berpasir merah muda dan jelajahi keindahan laut Komodo.',
      about: 'Pantai Pink memiliki warna pasir khas yang berasal dari campuran pasir putih dan organisme laut merah. Lokasinya berada di kawasan Taman Nasional Komodo dengan air jernih dan terumbu karang.',
      tags: const ['Snorkeling', 'Pulau', 'Favorit'],
      trekDuration: '~30 mnt Jelajah',
      adventureCategory: 'Bahari & Pantai',
      difficulty: 'Santai',
      facilities: const [
        'Dermaga',
        'Pemandu lokal',
        'Area snorkeling',
        'Spot Foto',
        'Gazebo Pantai',
        'Penyewaan Alat',
      ],
      tagline: 'PESONA PASIR MERAH MUDA',
      fullAddress: 'Taman Nasional Komodo, Manggarai Barat, NTT',
      missionDescription: null,
      weatherTemperature: 29,
      weatherCondition: 'Cerah Tropis',
      bestVisitTime: '08:00 - 11:00 WITA',
      uvIndex: 'Tinggi (6)',
      facilityStatus: 'Kawasan Alami',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Titik Snorkeling',
          icon: Icons.scuba_diving_outlined,
        ),
        DestinationFacilityItem(
          name: 'Dermaga Perahu',
          icon: Icons.directions_boat_outlined,
        ),
        DestinationFacilityItem(
          name: 'Spot Foto',
          icon: Icons.camera_alt_outlined,
        ),
        DestinationFacilityItem(
          name: 'Pemandu Taman',
          icon: Icons.person_outline_rounded,
        ),
        DestinationFacilityItem(
          name: 'Gazebo Pantai',
          icon: Icons.beach_access_outlined,
        ),
        DestinationFacilityItem(
          name: 'Penyewaan Alat',
          icon: Icons.shopping_bag_outlined,
        ),
      ],
    ),
    _build(
      DestinationCatalog.cobanRondo,
      description: 'Susuri jalur hijau menuju air terjun dan udara sejuk di kawasan Pujon.',
      about: 'Coban Rondo menawarkan air terjun dengan akses trekking yang dikelilingi hutan pinus. Tersedia beberapa jalur jalan kaki untuk pengunjung dengan tingkat pengalaman berbeda.',
      tags: const ['Trekking', 'Air Terjun', 'Keluarga'],
      trekDuration: '~45 mnt Trek',
      adventureCategory: 'Gunung & Alam',
      difficulty: 'Santai',
      facilities: const [
        'Toilet',
        'Area piknik',
        'Parkir',
        'Wahana Labirin',
        'Warung Kuliner',
        'Mushola',
      ],
      tagline: 'KESEJUKAN PINUS PUJON',
      fullAddress: 'Jl. Coban Rondo, Pandesari, Pujon, Malang, Jawa Timur',
      missionDescription: null,
      weatherTemperature: 21,
      weatherCondition: 'Sejuk Rindang',
      bestVisitTime: '08:30 - 12:00 WIB',
      uvIndex: 'Rendah (2)',
      facilityStatus: 'Lengkap & Nyaman',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Parkir Luas',
          icon: Icons.local_parking_outlined,
        ),
        DestinationFacilityItem(
          name: 'Area Piknik',
          icon: Icons.outdoor_grill_outlined,
        ),
        DestinationFacilityItem(
          name: 'Wahana Labirin',
          icon: Icons.nature_people_outlined,
        ),
        DestinationFacilityItem(name: 'Toilet Bersih', icon: Icons.wc_rounded),
        DestinationFacilityItem(
          name: 'Warung Kuliner',
          icon: Icons.restaurant_outlined,
        ),
        DestinationFacilityItem(name: 'Mushola', icon: Icons.mosque_outlined),
      ],
    ),
    _build(
      DestinationCatalog.lawangSewu,
      description: 'Kenali sejarah perkeretaapian Indonesia di bangunan ikonik Semarang.',
      about: 'Lawang Sewu adalah bangunan bersejarah peninggalan perusahaan kereta api Hindia Belanda. Arsitektur kolonial dan cerita sejarahnya menjadikannya salah satu ikon Kota Semarang.',
      tags: const ['Sejarah', 'Kota', 'Arsitektur'],
      trekDuration: '~1 Jam Jelajah',
      adventureCategory: 'Wisata Budaya',
      difficulty: 'Santai',
      facilities: const [
        'Museum Edukasi',
        'Pemandu Resmi',
        'Akses Difabel',
        'Mushola',
        'Spot Foto',
        'Pusat Suvenir',
      ],
      tagline: 'IKON SEJARAH KERETA',
      fullAddress: 'Jl. Pemuda No. 160, Sekayu, Semarang Tengah, Jawa Tengah',
      missionDescription: 'Jelajahi lorong bersejarah dan temukan titik waypoint kaca patri legendaris.',
      weatherTemperature: 30,
      weatherCondition: 'Cerah Berawan',
      bestVisitTime: '08:30 - 11:30 WIB',
      uvIndex: 'Sedang (4)',
      facilityStatus: 'Terawat & Bersejarah',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Museum Edukasi',
          icon: Icons.museum_outlined,
        ),
        DestinationFacilityItem(
          name: 'Pemandu Resmi',
          icon: Icons.person_outline_rounded,
        ),
        DestinationFacilityItem(
          name: 'Akses Difabel',
          icon: Icons.accessible_rounded,
        ),
        DestinationFacilityItem(name: 'Mushola', icon: Icons.mosque_outlined),
        DestinationFacilityItem(
          name: 'Spot Foto',
          icon: Icons.camera_alt_outlined,
        ),
        DestinationFacilityItem(
          name: 'Pusat Suvenir',
          icon: Icons.shopping_bag_outlined,
        ),
      ],
    ),
    _build(
      DestinationCatalog.kotaLamaSemarang,
      description: 'Susuri kawasan kolonial bersejarah dengan gedung tua, gereja ikonik, dan kafe estetik.',
      about: 'Kota Lama Semarang adalah kawasan peninggalan era kolonial Belanda yang dijuluki Little Netherland. Gereja Blenduk, Taman Srigunting, dan deretan gedung tua menjadikannya destinasi jalan kaki favorit di Semarang.',
      tags: const ['Sejarah', 'Kota', 'Arsitektur'],
      trekDuration: '~1.5 Jam Jelajah',
      adventureCategory: 'Wisata Budaya',
      difficulty: 'Santai',
      facilities: const ['Spot Foto', 'Kafe & Kuliner', 'Parkir', 'Mushola'],
      tagline: 'LITTLE NETHERLAND',
      fullAddress:
          'Jl. Letjen Suprapto, Tanjung Mas, Semarang Utara, Jawa Tengah',
      weatherTemperature: 31,
      weatherCondition: 'Cerah Berawan',
      bestVisitTime: '15:30 - 18:00 WIB',
      uvIndex: 'Sedang (4)',
      facilityStatus: 'Terawat & Ramai',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Spot Foto',
          icon: Icons.camera_alt_outlined,
        ),
        DestinationFacilityItem(
          name: 'Kafe & Kuliner',
          icon: Icons.local_cafe_outlined,
        ),
        DestinationFacilityItem(
          name: 'Parkir',
          icon: Icons.local_parking_outlined,
        ),
        DestinationFacilityItem(name: 'Mushola', icon: Icons.mosque_outlined),
      ],
    ),
    _build(
      DestinationCatalog.curugLaweBenowo,
      description: 'Trekking menyusuri hutan tropis menuju air terjun bertingkat di lereng Ungaran.',
      about: 'Curug Lawe Benowo berada di Desa Kalisidi, lereng Gunung Ungaran. Jalur trekking melewati hutan lebat dan aliran sungai jernih sebelum tiba di air terjun yang sejuk.',
      tags: const ['Trekking', 'Air Terjun', 'Hutan'],
      trekDuration: '~1 Jam Trek',
      adventureCategory: 'Gunung & Alam',
      difficulty: 'Sedang',
      facilities: const ['Parkir', 'Toilet', 'Warung Makan', 'Pos Jaga'],
      tagline: 'SEJUKNYA LERENG UNGARAN',
      fullAddress:
          'Desa Kalisidi, Kec. Ungaran Barat, Kab. Semarang, Jawa Tengah',
      weatherTemperature: 22,
      weatherCondition: 'Sejuk Berkabut',
      bestVisitTime: '08:00 - 11:00 WIB',
      uvIndex: 'Rendah (2)',
      facilityStatus: 'Kawasan Alami',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Parkir',
          icon: Icons.local_parking_outlined,
        ),
        DestinationFacilityItem(name: 'Toilet', icon: Icons.wc_rounded),
        DestinationFacilityItem(
          name: 'Warung Makan',
          icon: Icons.restaurant_outlined,
        ),
        DestinationFacilityItem(name: 'Pos Jaga', icon: Icons.flag_outlined),
      ],
    ),
    _build(
      DestinationCatalog.candiGedongSongo,
      description: 'Jelajahi sembilan kelompok candi Hindu di lereng Gunung Ungaran dengan udara pegunungan.',
      about: 'Candi Gedong Songo adalah kompleks candi Hindu peninggalan abad ke-8 yang tersebar di perbukitan Bandungan. Jalur antar candi menawarkan panorama pegunungan dan sumber air panas alami.',
      tags: const ['Sejarah', 'Pegunungan', 'Candi'],
      trekDuration: '~2 Jam Jelajah',
      adventureCategory: 'Wisata Budaya',
      difficulty: 'Sedang',
      facilities: const [
        'Parkir',
        'Sewa Kuda',
        'Pemandian Air Panas',
        'Warung Makan',
      ],
      tagline: 'SEMBILAN CANDI DI AWAN',
      fullAddress: 'Candi, Kec. Bandungan, Kab. Semarang, Jawa Tengah',
      weatherTemperature: 20,
      weatherCondition: 'Sejuk Berawan',
      bestVisitTime: '07:00 - 10:00 WIB',
      uvIndex: 'Rendah (2)',
      facilityStatus: 'Lengkap & Terawat',
      facilityItems: const [
        DestinationFacilityItem(
          name: 'Parkir',
          icon: Icons.local_parking_outlined,
        ),
        DestinationFacilityItem(name: 'Sewa Kuda', icon: Icons.pets_outlined),
        DestinationFacilityItem(
          name: 'Air Panas',
          icon: Icons.hot_tub_outlined,
        ),
        DestinationFacilityItem(
          name: 'Warung Makan',
          icon: Icons.restaurant_outlined,
        ),
      ],
    ),
  ];

  final DestinationOverlay overlay;

  /// Position distances are measured from (simulated spot by default).
  final LatLng origin;
  final ApiClient? apiClient;

  SearchRepository({
    this.overlay = const DestinationOverlay.empty(),
    this.origin = const LatLng(
      DestinationCatalog.simulatedUserLatitude,
      DestinationCatalog.simulatedUserLongitude,
    ),
    this.apiClient,
  });

  Destination _build(
    CatalogDestination source, {
    required String description,
    required String about,
    required List<String> tags,
    String trekDuration = '',
    String adventureCategory = 'Gunung & Alam',
    String difficulty = 'Sedang',
    required List<String> facilities,
    String tagline = '',
    String fullAddress = '',
    String? missionDescription,
    int weatherTemperature = 26,
    String weatherCondition = 'Cerah Berawan',
    String bestVisitTime = '06:30 - 09:00 WIB',
    String uvIndex = 'Rendah (2)',
    String facilityStatus = 'Lengkap & Terawat',
    List<DestinationFacilityItem> facilityItems = const [],
  }) {
    final catalog = overlay.apply(source);
    final mission = catalog.mission;
    return Destination(
      id: catalog.id,
      name: catalog.name,
      location: catalog.location,
      description: description,
      about: about,
      rating: catalog.rating,
      reviewCount: catalog.reviewCount,
      distanceKm: HaversineDistanceCalculator.calculateDistanceKm(
        origin.latitude,
        origin.longitude,
        catalog.latitude,
        catalog.longitude,
      ),
      imagePath: catalog.imagePath,
      category: catalog.category,
      tags: tags,
      xpReward: catalog.xpReward,
      coordinates: _formatCoordinates(catalog.latitude, catalog.longitude),
      trekDuration: trekDuration,
      adventureCategory: adventureCategory,
      difficulty: difficulty,
      ticketPriceValue: catalog.ticketPriceValue,
      openingHours: catalog.openingHours,
      ticketPrice: catalog.ticketPrice,
      facilities: facilities,
      tagline: tagline,
      fullAddress: fullAddress,
      missionTitle: mission?.title,
      missionDescription: mission == null ? null : missionDescription,
      missionXp: mission?.xpReward,
      missionWaypointCount: mission?.waypointCount,
      weatherTemperature: weatherTemperature,
      weatherCondition: weatherCondition,
      bestVisitTime: bestVisitTime,
      uvIndex: uvIndex,
      facilityStatus: facilityStatus,
      facilityItems: facilityItems,
    );
  }

  static String _formatCoordinates(double latitude, double longitude) {
    final latHemisphere = latitude < 0 ? 'S' : 'N';
    final lonHemisphere = longitude < 0 ? 'W' : 'E';
    return '${_formatDms(latitude.abs())}$latHemisphere '
        '${_formatDms(longitude.abs())}$lonHemisphere';
  }

  static String _formatDms(double value) {
    final totalSeconds = (value * 3600).round();
    final degrees = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return "$degrees°$mm'$ss\"";
  }

  /// Sample builds list the whole bundled catalog. Release builds list only
  /// catalog entries the server knows, plus server-only destinations.
  List<Destination> getDestinations() {
    final curatedIds = {for (final d in _destinations) d.id};
    final catalogSupplements = <Destination>[
      for (final raw in DestinationCatalog.all)
        if (!curatedIds.contains(raw.id) &&
            (SampleData.enabled || overlay.forCatalogId(raw.id) != null))
          _buildFromCatalog(raw),
    ];
    return List.unmodifiable([
      if (SampleData.enabled)
        ..._destinations
      else
        ..._destinations.where(
          (destination) => overlay.forCatalogId(destination.id) != null,
        ),
      ...catalogSupplements,
      ...overlay.extras.map(_buildRemote),
    ]);
  }

  Destination _buildFromCatalog(CatalogDestination raw) {
    final catalog = overlay.apply(raw);
    final cover = DestinationPhotoAssets.resolveCover(
      remoteUrl: catalog.imagePath,
      existingPath: raw.imagePath,
      id: catalog.id,
      name: catalog.name,
    );
    return _build(
      raw.copyWith(imagePath: cover),
      description:
          catalog.mission?.title ??
          'Jelajahi ${catalog.name} di ${catalog.location}.',
      about:
          '${catalog.name} merupakan destinasi ${catalog.category.toLowerCase()} di ${catalog.location}.',
      tags: [catalog.category],
      adventureCategory: catalog.category,
      facilities: const ['Area Parkir', 'Spot Foto'],
      fullAddress: catalog.location,
    );
  }

  Destination _buildRemote(RemoteDestination remote) {
    final latitude = remote.latitude!;
    final longitude = remote.longitude!;
    final description = remote.description ?? '';
    final coverImage = DestinationPhotoAssets.resolveCover(
      remoteUrl: remote.coverImageUrl,
      id: remote.catalogStyleId,
      slug: remote.slug,
      name: remote.name,
    );
    return Destination(
      id: remote.catalogStyleId,
      name: remote.name,
      location: remote.locationLabel,
      description: description,
      about: description,
      rating: remote.rating ?? 0,
      reviewCount: remote.reviewCount ?? 0,
      distanceKm: HaversineDistanceCalculator.calculateDistanceKm(
        origin.latitude,
        origin.longitude,
        latitude,
        longitude,
      ),
      imagePath: coverImage,
      category: remote.categoryName.isEmpty ? 'Destinasi' : remote.categoryName,
      tags: [remote.categoryName].where((tag) => tag.isNotEmpty).toList(),
      xpReward: remote.xpReward,
      coordinates: _formatCoordinates(latitude, longitude),
      ticketPriceValue: remote.info?.ticketPriceMin ?? 0,
      openingHours: remote.info?.hoursText(DateTime.now()) ?? '',
      ticketPrice: remote.info?.ticketSummary ?? 'Belum ada info',
      facilities: const [],
      fullAddress: remote.address ?? remote.locationLabel,
    );
  }

  static const String remoteImagePlaceholder =
      'assets/images/destinations/candi_borobudur.jpg';

  /// Bundled sample reviews in debug; release builds only show reviews the
  /// user wrote here and the server's reviews.
  List<DestinationReview> getReviews() => List.unmodifiable(
    SampleData.enabled
        ? _reviews
        : _reviews.where((review) => review.isCurrentUser),
  );

  Destination? findDestination(String id) {
    for (final destination in getDestinations()) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  void addReview(DestinationReview review) {
    _reviews.insert(0, review);
  }

  int? serverIdFor(String destinationId) =>
      overlay.serverIdForLocalId(destinationId);

  Future<List<Destination>> searchOnline(String query) async {
    final client = apiClient;
    if (client == null || query.trim().isEmpty) return const [];
    try {
      final response = await client.get(
        ApiConstants.searchDestinations,
        queryParameters: {
          'q': query.trim(),
          'latitude': origin.latitude,
          'longitude': origin.longitude,
        },
      );
      if (response is Map<String, dynamic> && response['data'] is List) {
        return (response['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map((json) {
              final remote = RemoteDestination.fromJson(json);
              return _buildRemote(remote);
            })
            .toList();
      }
    } catch (_) {}
    return const [];
  }
}
