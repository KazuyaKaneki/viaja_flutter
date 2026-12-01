import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_info.dart';

class CatalogMission {
  final String id;
  final String title;
  final int xpReward;
  final int waypointCount;

  const CatalogMission({
    required this.id,
    required this.title,
    required this.xpReward,
    required this.waypointCount,
  });
}

class CatalogDestination {
  final String id;
  final String name;
  final String location;
  final String category;
  final double latitude;
  final double longitude;
  final double _rating;
  final int _reviewCount;

  /// True once [rating] and [reviewCount] come from the server's reviews.
  final bool hasServerStats;
  final int xpReward;
  final String openingHours;
  final String ticketPrice;
  final int ticketPriceValue;
  final String imagePath;
  final CatalogMission? mission;

  /// Structured hours, prices and access from the server, when known.
  final DestinationInfo? info;

  const CatalogDestination({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this._rating,
    required this._reviewCount,
    this.hasServerStats = false,
    required this.xpReward,
    required this.openingHours,
    required this.ticketPrice,
    this.ticketPriceValue = 0,
    required this.imagePath,
    this.mission,
    this.info,
  });

  /// The catalogue's own rating is sample content: shown only while sample
  /// content is allowed (debug), otherwise 0 until server reviews arrive.
  double get rating => hasServerStats || SampleData.enabled ? _rating : 0;

  int get reviewCount =>
      hasServerStats || SampleData.enabled ? _reviewCount : 0;

  CatalogDestination copyWith({
    String? name,
    String? location,
    String? category,
    double? latitude,
    double? longitude,
    int? xpReward,
    double? rating,
    int? reviewCount,
    String? openingHours,
    String? ticketPrice,
    int? ticketPriceValue,
    String? imagePath,
    DestinationInfo? info,
  }) {
    return CatalogDestination(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? _rating,
      reviewCount: reviewCount ?? _reviewCount,
      hasServerStats: hasServerStats || rating != null || reviewCount != null,
      xpReward: xpReward ?? this.xpReward,
      openingHours: openingHours ?? this.openingHours,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      ticketPriceValue: ticketPriceValue ?? this.ticketPriceValue,
      imagePath: imagePath ?? this.imagePath,
      mission: mission,
      info: info ?? this.info,
    );
  }
}

class DestinationCatalog {
  DestinationCatalog._();

  static const double simulatedUserLatitude = -7.609500;
  static const double simulatedUserLongitude = 110.206500;

  static const String candiBorobudurId = 'candi-borobudur';
  static const String candiPawonId = 'candi-pawon';
  static const String svargabumiBorobudurId = 'svargabumi-borobudur';
  static const String bukitDagiId = 'bukit-dagi';
  static const String desaWisataCandirejoId = 'desa-wisata-candirejo';
  static const String candiMendutId = 'candi-mendut';
  static const String punthukSetumbuId = 'punthuk-setumbu';
  static const String bukitRhemaId = 'bukit-rhema';
  static const String ranuKumboloId = 'ranu-kumbolo';
  static const String kawahIjenId = 'ijen';
  static const String pantaiPinkId = 'pink-beach';
  static const String cobanRondoId = 'coban-rondo';
  static const String lawangSewuId = 'lawang-sewu';
  static const String kotaLamaSemarangId = 'kota-lama-semarang';
  static const String curugLaweBenowoId = 'curug-lawe-benowo';
  static const String candiGedongSongoId = 'candi-gedong-songo';

  static const String categoryBudaya = 'Wisata Budaya';
  static const String categoryAlam = 'Alam';
  static const String categoryBahari = 'Bahari & Pantai';

  static const CatalogDestination candiBorobudur = CatalogDestination(
    id: candiBorobudurId,
    name: 'Candi Borobudur',
    location: 'Magelang, Jawa Tengah',
    category: categoryBudaya,
    latitude: -7.607874,
    longitude: 110.203751,
    rating: 4.9,
    reviewCount: 1200,
    xpReward: 350,
    openingHours: '06:30–17:00',
    ticketPrice: 'Rp 50.000',
    ticketPriceValue: 50000,
    imagePath: 'assets/images/destinations/candi_borobudur.jpg',
    mission: CatalogMission(
      id: 'mgl-borobudur-challenge',
      title: 'Tantangan Borobudur',
      xpReward: 1200,
      waypointCount: 5,
    ),
  );

  static const CatalogDestination candiPawon = CatalogDestination(
    id: candiPawonId,
    name: 'Candi Pawon',
    location: 'Kab. Magelang, Jawa Tengah',
    category: categoryBudaya,
    latitude: -7.603400,
    longitude: 110.219600,
    rating: 4.5,
    reviewCount: 340,
    xpReward: 200,
    openingHours: '08:00–17:00',
    ticketPrice: 'Belum ada info',
    imagePath: 'assets/images/destinations/candi_pawon.jpg',
  );

  static const CatalogDestination svargabumiBorobudur = CatalogDestination(
    id: svargabumiBorobudurId,
    name: 'Svargabumi Borobudur',
    location: 'Kab. Magelang, Jawa Tengah',
    category: categoryAlam,
    latitude: -7.591000,
    longitude: 110.202500,
    rating: 4.5,
    reviewCount: 520,
    xpReward: 150,
    openingHours: '14:00–20:00',
    ticketPrice: 'Belum ada info',
    imagePath: 'assets/images/destinations/svargabumi_borobudur.jpg',
  );

  static const CatalogDestination bukitDagi = CatalogDestination(
    id: bukitDagiId,
    name: 'Bukit Dagi',
    location: 'Kab. Magelang, Jawa Tengah',
    category: categoryAlam,
    latitude: -7.588000,
    longitude: 110.199800,
    rating: 4.7,
    reviewCount: 280,
    xpReward: 200,
    openingHours: '06:00–18:00',
    ticketPrice: 'Belum ada info',
    imagePath: 'assets/images/destinations/bukit_dagi.jpg',
  );

  static const CatalogDestination desaWisataCandirejo = CatalogDestination(
    id: desaWisataCandirejoId,
    name: 'Desa Wisata Candirejo',
    location: 'Kab. Magelang, Jawa Tengah',
    category: categoryBudaya,
    latitude: -7.618000,
    longitude: 110.233300,
    rating: 4.6,
    reviewCount: 410,
    xpReward: 200,
    openingHours: '08:00–17:00',
    ticketPrice: 'Belum ada info',
    imagePath: 'assets/images/destinations/desa_wisata_candirejo.jpg',
  );

  static const CatalogDestination candiMendut = CatalogDestination(
    id: candiMendutId,
    name: 'Candi Mendut',
    location: 'Kab. Magelang, Jawa Tengah',
    category: categoryBudaya,
    latitude: -7.604500,
    longitude: 110.237800,
    rating: 4.6,
    reviewCount: 310,
    xpReward: 200,
    openingHours: '07:00–17:00',
    ticketPrice: 'Belum ada info',
    imagePath: 'assets/images/destinations/candi_mendut.jpg',
  );

  static const CatalogDestination punthukSetumbu = CatalogDestination(
    id: punthukSetumbuId,
    name: 'Punthuk Setumbu',
    location: 'Kab. Magelang, Jawa Tengah',
    category: categoryAlam,
    latitude: -7.606200,
    longitude: 110.172200,
    rating: 4.8,
    reviewCount: 850,
    xpReward: 250,
    openingHours: '04:00–17:00',
    ticketPrice: 'Belum ada info',
    imagePath: 'assets/images/destinations/punthuk_setumbu.jpg',
  );

  static const CatalogDestination bukitRhema = CatalogDestination(
    id: bukitRhemaId,
    name: 'Bukit Rhema (Gereja Ayam)',
    location: 'Kab. Magelang, Jawa Tengah',
    category: categoryBudaya,
    latitude: -7.606000,
    longitude: 110.165800,
    rating: 4.7,
    reviewCount: 640,
    xpReward: 250,
    openingHours: '06:00–17:00',
    ticketPrice: 'Belum ada info',
    imagePath: 'assets/images/destinations/bukit_rhema.jpg',
  );

  static const CatalogDestination ranuKumbolo = CatalogDestination(
    id: ranuKumboloId,
    name: 'Ranu Kumbolo / Gunung Semeru',
    location: 'Taman Nasional Bromo Tengger Semeru',
    category: categoryAlam,
    latitude: -8.027222,
    longitude: 112.923056,
    rating: 4.9,
    reviewCount: 120,
    xpReward: 250,
    openingHours: 'Setiap hari, 06.00–17.00',
    ticketPrice: 'Mulai Rp 19.000',
    ticketPriceValue: 19000,
    imagePath: 'assets/images/destinations/ranu_kumbolo.jpg',
    mission: CatalogMission(
      id: 'ranu-kumbolo-sunrise',
      title: 'Matahari Terbit Tanjakan Cinta',
      xpReward: 250,
      waypointCount: 3,
    ),
  );

  static const CatalogDestination kawahIjen = CatalogDestination(
    id: kawahIjenId,
    name: 'Kawah Ijen & Blue Fire',
    location: 'Banyuwangi, Jawa Timur',
    category: categoryAlam,
    latitude: -8.058333,
    longitude: 114.241667,
    rating: 4.8,
    reviewCount: 945,
    xpReward: 300,
    openingHours: 'Setiap hari, 01.00–12.00',
    ticketPrice: 'Mulai Rp 5.000',
    ticketPriceValue: 5000,
    imagePath: 'assets/images/destinations/kawah_ijen.jpg',
    mission: CatalogMission(
      id: 'ijen-blue-fire',
      title: 'Eksplorasi Api Biru Kawah Ijen',
      xpReward: 300,
      waypointCount: 4,
    ),
  );

  static const CatalogDestination pantaiPink = CatalogDestination(
    id: pantaiPinkId,
    name: 'Pantai Pink & Pulau Komodo',
    location: 'Manggarai Barat, Nusa Tenggara Timur',
    category: categoryBahari,
    latitude: -8.631944,
    longitude: 119.552500,
    rating: 4.8,
    reviewCount: 876,
    xpReward: 300,
    openingHours: 'Setiap hari, 07.00–17.00',
    ticketPrice: 'Mulai Rp 25.000',
    ticketPriceValue: 25000,
    imagePath: 'assets/images/destinations/pantai_pink.jpg',
  );

  static const CatalogDestination cobanRondo = CatalogDestination(
    id: cobanRondoId,
    name: 'Coban Rondo Trekking',
    location: 'Malang, Jawa Timur',
    category: categoryAlam,
    latitude: -7.889167,
    longitude: 112.470278,
    rating: 4.7,
    reviewCount: 530,
    xpReward: 200,
    openingHours: 'Setiap hari, 08.00–16.00',
    ticketPrice: 'Mulai Rp 15.000',
    ticketPriceValue: 15000,
    imagePath: 'assets/images/destinations/coban_rondo.jpg',
  );

  static const CatalogDestination lawangSewu = CatalogDestination(
    id: lawangSewuId,
    name: 'Lawang Sewu',
    location: 'Semarang, Jawa Tengah',
    category: categoryBudaya,
    latitude: -6.984722,
    longitude: 110.410833,
    rating: 4.8,
    reviewCount: 693,
    xpReward: 180,
    openingHours: 'Setiap hari, 08.00–20.00',
    ticketPrice: 'Mulai Rp 10.000',
    ticketPriceValue: 10000,
    imagePath: 'assets/images/destinations/lawang_sewu.jpg',
    mission: CatalogMission(
      id: 'lawang-sewu-pintu-seribu',
      title: 'Misteri Pintu Seribu',
      xpReward: 180,
      waypointCount: 4,
    ),
  );

  static const CatalogDestination kotaLamaSemarang = CatalogDestination(
    id: kotaLamaSemarangId,
    name: 'Kota Lama Semarang',
    location: 'Semarang, Jawa Tengah',
    category: categoryBudaya,
    latitude: -6.968056,
    longitude: 110.427778,
    rating: 4.7,
    reviewCount: 812,
    xpReward: 120,
    openingHours: 'Setiap hari, 24 jam',
    ticketPrice: 'Gratis',
    imagePath: 'assets/images/destinations/kota_lama_semarang.jpg',
  );

  static const CatalogDestination curugLaweBenowo = CatalogDestination(
    id: curugLaweBenowoId,
    name: 'Curug Lawe Benowo',
    location: 'Ungaran, Jawa Tengah',
    category: categoryAlam,
    latitude: -7.187800,
    longitude: 110.345600,
    rating: 4.9,
    reviewCount: 356,
    xpReward: 200,
    openingHours: 'Setiap hari, 07.00–16.00',
    ticketPrice: 'Mulai Rp 10.000',
    ticketPriceValue: 10000,
    imagePath: 'assets/images/destinations/curug_lawe_benowo.jpg',
  );

  static const CatalogDestination candiGedongSongo = CatalogDestination(
    id: candiGedongSongoId,
    name: 'Candi Gedong Songo',
    location: 'Bandungan, Jawa Tengah',
    category: categoryBudaya,
    latitude: -7.209700,
    longitude: 110.342500,
    rating: 4.8,
    reviewCount: 587,
    xpReward: 250,
    openingHours: 'Setiap hari, 06.30–17.00',
    ticketPrice: 'Mulai Rp 15.000',
    ticketPriceValue: 15000,
    imagePath: 'assets/images/destinations/candi_gedong_songo.jpg',
  );

  static const List<CatalogDestination> all = [
    candiBorobudur,
    candiPawon,
    svargabumiBorobudur,
    bukitDagi,
    desaWisataCandirejo,
    candiMendut,
    punthukSetumbu,
    bukitRhema,
    ranuKumbolo,
    kawahIjen,
    pantaiPink,
    cobanRondo,
    lawangSewu,
    kotaLamaSemarang,
    curugLaweBenowo,
    candiGedongSongo,
  ];

  static const List<String> nearbyRecommendationIds = [
    lawangSewuId,
    kotaLamaSemarangId,
    curugLaweBenowoId,
    candiGedongSongoId,
  ];

  static const List<String> nationalRecommendationIds = [
    candiBorobudurId,
    pantaiPinkId,
    kawahIjenId,
  ];

  static CatalogDestination? byId(String id) {
    for (final destination in all) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  static CatalogDestination require(String id) {
    final destination = byId(id);
    if (destination == null) {
      throw ArgumentError.value(id, 'id', 'Destinasi tidak ada di katalog');
    }
    return destination;
  }
}
