import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';

class ProfileRepository {
  static const String jawaTengahExplorerBadgeId = 'penjelajah-jawa-tengah';

  /// [sampleData] defaults to [SampleData.enabled]. Without sample content
  /// the profile starts blank (no sample person, photos, followers, badges
  /// or visited places) until the server data arrives.
  ProfileRepository({bool? sampleData})
    : _sample = sampleData ?? SampleData.enabled {
    if (!_sample) {
      _userProfile = UserProfile.blank;
      _photos.clear();
      _followers.clear();
    }
  }

  final bool _sample;

  UserProfile _userProfile = const UserProfile(photosCount: 20);

  /// True once GET /api/me/profile was applied: counts and username then
  /// come from the server instead of the sample data.
  bool _hasServerProfile = false;

  /// Gallery of the signed-in user (GET /api/me/photos); null offline.
  List<ProfilePhoto>? _serverPhotos;
  String _currentPassword = 'ViajaDemo123';

  final List<ProfileBadge> _badges = const [
    ProfileBadge(
      id: 'borobudur-master-kuil',
      name: 'Borobudur',
      subtitle: 'Master Kuil',
      location: 'Candi Borobudur, Magelang • Jawa Tengah',
      description: 'Diberikan kepada penjelajah yang berhasil menguak seluruh rahasia mandala agung Borobudur dan memetakan relief tersembunyi.',
      category: BadgeCategory.rareAndEvent,
      xpReward: 1200,
      isUnlocked: true,
      isNew: true,
      difficulty: BadgeDifficulty.hard,
      completionDate: '24 Okt 2026',
      collectorsCount: 1420,
      collectorsRatio: 3.2,
      verificationMethod: 'GPS Presisi & AR Scan',
      requirements: [
        BadgeRequirementItem(
          title: 'Kunjungi & verifikasi 5 Waypoint Utama Candi Borobudur via GPS presisi',
          isCompleted: true,
        ),
        BadgeRequirementItem(
          title: 'Scan AR ukiran Relief Karmawibhangga tersembunyi',
          isCompleted: true,
        ),
      ],
      iconKey: 'star',
      collectorInitials: ['R', 'A', 'Y'],
    ),
    ProfileBadge(
      id: 'suhu-dingin-puncak-es',
      name: 'Suhu Dingin',
      subtitle: 'Puncak Es',
      location: 'Kawah Ijen, Banyuwangi • Jawa Timur',
      description: 'Pencapaian ketahanan fisik di medan bersuhu ekstrem di bawah 10°C dengan api biru legendaris saat dini hari.',
      category: BadgeCategory.rareAndEvent,
      xpReward: 350,
      isUnlocked: true,
      isNew: false,
      difficulty: BadgeDifficulty.medium,
      completionDate: '20 Okt 2026',
      collectorsCount: 2150,
      collectorsRatio: 4.8,
      verificationMethod: 'Sensor Suhu & GPS Elevasi',
      requirements: [
        BadgeRequirementItem(
          title: 'Mencapai bibir kaldera kawah pada suhu di bawah 10°C',
          isCompleted: true,
        ),
        BadgeRequirementItem(
          title: 'Check-in pos pemantauan belerang aktif jalur Paltuding',
          isCompleted: true,
        ),
      ],
      iconKey: 'ice',
      collectorInitials: ['B', 'S', 'D'],
    ),
    ProfileBadge(
      id: 'waypoint-penjejak-30',
      name: 'Waypoint',
      subtitle: 'Penjejak 30',
      location: 'Jalur Ekspedisi Jawa & Bali Loop',
      description: 'Penghargaan dedikasi penjelajah yang konsisten mencatat 30 titik singgah penting di lintas pulau.',
      category: BadgeCategory.rareAndEvent,
      xpReward: 500,
      isUnlocked: true,
      isNew: false,
      difficulty: BadgeDifficulty.medium,
      completionDate: '15 Okt 2026',
      collectorsCount: 3890,
      collectorsRatio: 8.5,
      verificationMethod: 'Multi-GPS Sync System',
      requirements: [
        BadgeRequirementItem(
          title: 'Kunjungi akumulasi 30 waypoint terdaftar dalam satu musim petualangan',
          isCompleted: true,
        ),
        BadgeRequirementItem(
          title: 'Validasi lintasan checkpoint minimal 100 km tanpa jeda',
          isCompleted: true,
        ),
      ],
      iconKey: 'pin',
      collectorInitials: ['F', 'M', 'R'],
    ),
    ProfileBadge(
      id: 'biosphere-konservasi',
      name: 'Biosphere',
      subtitle: 'Konservasi',
      location: 'Taman Nasional Baluran, Situbondo',
      description: 'Kontribusi nyata dalam edukasi kelestarian flora fauna di savana dan hutan musim terakreditasi UNESCO.',
      category: BadgeCategory.unesco,
      xpReward: 400,
      isUnlocked: true,
      isNew: false,
      difficulty: BadgeDifficulty.easy,
      completionDate: '10 Okt 2026',
      collectorsCount: 1820,
      collectorsRatio: 4.1,
      verificationMethod: 'Eco-Tag Verifikasi Lokasi',
      requirements: [
        BadgeRequirementItem(
          title: 'Check-in di zona cagar biosfer terakreditasi Savana Bekol',
          isCompleted: true,
        ),
        BadgeRequirementItem(
          title: 'Selesaikan tantangan identifikasi satwa banteng liar',
          isCompleted: true,
        ),
      ],
      iconKey: 'leaf',
      collectorInitials: ['A', 'K', 'T'],
    ),
    ProfileBadge(
      id: 'sangiran-arkeologi',
      name: 'Sangiran',
      subtitle: 'Arkeologi',
      location: 'Situs Manusia Purba Sangiran, Sragen',
      description: 'Eksplorasi jejak evolusi hominid purba dunia dan lapisan stratigrafi jutaan tahun lalu.',
      category: BadgeCategory.unesco,
      xpReward: 400,
      isUnlocked: false,
      isNew: false,
      difficulty: BadgeDifficulty.hard,
      completionDate: '-',
      collectorsCount: 940,
      collectorsRatio: 2.1,
      verificationMethod: 'Museum AR Check-in',
      requirements: [
        BadgeRequirementItem(
          title: 'Kunjungi klaster Krikilan dan Ngebung Sangiran',
          isCompleted: false,
        ),
        BadgeRequirementItem(
          title: 'Identifikasi 3 fosil prasejarah lewat AR Scanner',
          isCompleted: false,
        ),
      ],
      iconKey: 'museum',
      collectorInitials: ['H', 'Y', 'P'],
    ),
    ProfileBadge(
      id: 'ujung-kulon-habitat-liar',
      name: 'Ujung Kulon',
      subtitle: 'Habitat Liar',
      location: 'Taman Nasional Ujung Kulon, Banten',
      description: 'Petualangan menembus semenanjung paling barat pulau Jawa, suaka terakhir Badak Jawa bercula satu.',
      category: BadgeCategory.unesco,
      xpReward: 800,
      isUnlocked: false,
      isNew: false,
      difficulty: BadgeDifficulty.hard,
      completionDate: '-',
      collectorsCount: 420,
      collectorsRatio: 0.9,
      verificationMethod: 'Satelit GPS Offline',
      requirements: [
        BadgeRequirementItem(
          title: 'Ekspedisi jelajah semenanjung barat selama 24 jam penuh',
          isCompleted: false,
        ),
        BadgeRequirementItem(
          title: 'Check-in pos pengamatan satwa langka Cibunar',
          isCompleted: false,
        ),
      ],
      iconKey: 'forest',
      collectorInitials: ['E', 'Z', 'N'],
    ),
    ProfileBadge(
      id: 'g-merapi-erupsi-api',
      name: 'G. Merapi',
      subtitle: 'Erupsi Api',
      location: 'Gunung Merapi, Sleman • DI Yogyakarta',
      description: 'Menelusuri jejak kedahsyatan awan panas dan sejarah erupsi gunung api paling aktif di Indonesia.',
      category: BadgeCategory.volcanic,
      xpReward: 600,
      isUnlocked: true,
      isNew: false,
      difficulty: BadgeDifficulty.hard,
      completionDate: '05 Okt 2026',
      collectorsCount: 1650,
      collectorsRatio: 3.7,
      verificationMethod: 'Lava Tour Waypoint',
      requirements: [
        BadgeRequirementItem(
          title: 'Lintasi Bunker Kaliadem & Museum Sisa Hartaku',
          isCompleted: true,
        ),
        BadgeRequirementItem(
          title: 'Validasi ketinggian jalur evakuasi Kinahrejo',
          isCompleted: true,
        ),
      ],
      iconKey: 'fire',
      collectorInitials: ['Y', 'W', 'M'],
    ),
    ProfileBadge(
      id: 'g-bromo-lautan-pasir',
      name: 'G. Bromo',
      subtitle: 'Lautan Pasir',
      location: 'Gunung Bromo, Probolinggo • Jawa Timur',
      description: 'Menyeberangi kaldera pasir berbisik dan menaiki tangga suci kawah Bromo saat terbit fajar.',
      category: BadgeCategory.volcanic,
      xpReward: 500,
      isUnlocked: true,
      isNew: false,
      difficulty: BadgeDifficulty.medium,
      completionDate: '28 Sep 2026',
      collectorsCount: 4210,
      collectorsRatio: 9.4,
      verificationMethod: 'Sunrise Spot Geo-Tag',
      requirements: [
        BadgeRequirementItem(
          title: 'Mencapai bibir kawah sebelum pukul 07:00 WIB',
          isCompleted: true,
        ),
        BadgeRequirementItem(
          title: 'Jelajahi Bukit Teletubbies & Pasir Berbisik',
          isCompleted: true,
        ),
      ],
      iconKey: 'mountain',
      collectorInitials: ['O', 'P', 'R'],
    ),
    ProfileBadge(
      id: 'rinjani-segara-anak',
      name: 'Rinjani',
      subtitle: 'Segara Anak',
      location: 'Gunung Rinjani, Lombok • NTB',
      description: 'Pendakian legendaris menembus punggungan savana Sembalun menuju kaldera air biru Segara Anak.',
      category: BadgeCategory.volcanic,
      xpReward: 1000,
      isUnlocked: false,
      isNew: false,
      difficulty: BadgeDifficulty.hard,
      completionDate: '-',
      collectorsCount: 680,
      collectorsRatio: 1.5,
      verificationMethod: 'Jalur Pelawangan GPS',
      requirements: [
        BadgeRequirementItem(
          title: 'Mencapai Danau Segara Anak di ketinggian 2.000 mdpl',
          isCompleted: false,
        ),
        BadgeRequirementItem(
          title: 'Check-in Pos 3 Sembalun & Puncak 3.726 mdpl',
          isCompleted: false,
        ),
      ],
      iconKey: 'mountain_lake',
      collectorInitials: ['L', 'M', 'Q'],
    ),
    ProfileBadge(
      id: 'karimunjawa-terumbu-karang',
      name: 'Karimunjawa',
      subtitle: 'Terumbu Karang',
      location: 'Kepulauan Karimunjawa, Jepara • Jawa Tengah',
      description: 'Eksplorasi ekosistem terumbu karang tropis dan pulau tak berpenghuni di Laut Jawa.',
      category: BadgeCategory.marine,
      xpReward: 450,
      isUnlocked: true,
      isNew: false,
      difficulty: BadgeDifficulty.medium,
      completionDate: '18 Sep 2026',
      collectorsCount: 2840,
      collectorsRatio: 6.3,
      verificationMethod: 'Marine Checkpoint GPS',
      requirements: [
        BadgeRequirementItem(
          title: 'Snorkeling waypoint Gosong Cemara terumbu karang hidup',
          isCompleted: true,
        ),
        BadgeRequirementItem(
          title: 'Check-in Penangkaran Hiu Menjangan Besar',
          isCompleted: true,
        ),
      ],
      iconKey: 'water',
      collectorInitials: ['J', 'K', 'L'],
    ),
    ProfileBadge(
      id: 'raja-ampat-laguna-karst',
      name: 'Raja Ampat',
      subtitle: 'Laguna Karst',
      location: 'Kepulauan Wayag, Raja Ampat • Papua Barat',
      description: 'Puncak ekspedisi bahari menembus labirin gugusan pulau karang karst zamrud di jantung segitiga karang dunia.',
      category: BadgeCategory.marine,
      xpReward: 1500,
      isUnlocked: false,
      isNew: false,
      difficulty: BadgeDifficulty.hard,
      completionDate: '-',
      collectorsCount: 310,
      collectorsRatio: 0.7,
      verificationMethod: 'Wayag Viewpoint GPS',
      requirements: [
        BadgeRequirementItem(
          title: 'Mendaki Puncak Karst Wayag 2 berpasak batu tajam',
          isCompleted: false,
        ),
        BadgeRequirementItem(
          title: 'Check-in perairan Teluk Kabui surga pari manta',
          isCompleted: false,
        ),
      ],
      iconKey: 'island',
      collectorInitials: ['V', 'X', 'Z'],
    ),
    ProfileBadge(
      id: 'banda-neira-b-rempah',
      name: 'Banda Neira',
      subtitle: 'B. Rempah',
      location: 'Kepulauan Banda, Maluku Tengah',
      description: 'Menyusuri episentrum jalur rempah dunia masa lampau di bawah tatapan megah Gunung Api Banda.',
      category: BadgeCategory.marine,
      xpReward: 800,
      isUnlocked: false,
      isNew: false,
      difficulty: BadgeDifficulty.medium,
      completionDate: '-',
      collectorsCount: 520,
      collectorsRatio: 1.1,
      verificationMethod: 'Benteng Belgica AR',
      requirements: [
        BadgeRequirementItem(
          title: 'Check-in Benteng Belgica & Istana Mini peninggalan VOC',
          isCompleted: false,
        ),
        BadgeRequirementItem(
          title: 'Jelajahi Perkebunan Pala Klasik Pulau Banda Besar',
          isCompleted: false,
        ),
      ],
      iconKey: 'sailboat',
      collectorInitials: ['U', 'W', 'Y'],
    ),
    ProfileBadge(
      id: ProfileRepository.jawaTengahExplorerBadgeId,
      name: 'Jawa Tengah',
      subtitle: 'Penjelajah',
      location: 'Provinsi Jawa Tengah',
      description: 'Lencana wilayah bagi penjelajah yang telah mengunjungi 12 destinasi unggulan di seluruh penjuru Jawa Tengah, dari Magelang hingga Semarang.',
      category: BadgeCategory.regional,
      xpReward: 500,
      isUnlocked: false,
      isNew: false,
      difficulty: BadgeDifficulty.medium,
      completionDate: '-',
      collectorsCount: 3120,
      collectorsRatio: 7.4,
      verificationMethod: 'Check-in GPS Destinasi',
      requirements: [
        BadgeRequirementItem(
          title: 'Kunjungi 12 destinasi berbeda di Jawa Tengah (10/12)',
          isCompleted: false,
        ),
        BadgeRequirementItem(
          title: 'Check-in GPS di setiap destinasi yang dikunjungi',
          isCompleted: true,
        ),
      ],
      iconKey: 'map',
      collectorInitials: ['S', 'N', 'D'],
      progressCurrent: 10,
      progressTarget: 12,
    ),
  ];

  final List<BadgeCatalogExtra> _badgeCatalogExtras = const [
    BadgeCatalogExtra(
      category: BadgeCategory.rareAndEvent,
      total: 5,
      unlocked: 0,
    ),
    BadgeCatalogExtra(category: BadgeCategory.unesco, total: 3, unlocked: 0),
    BadgeCatalogExtra(category: null, total: 31, unlocked: 15),
  ];

  final List<ProfilePhoto> _photos = [
    const ProfilePhoto(
      id: 'photo-1',
      title: 'Borobudur Sunrise',
      location: 'Borobudur, Magelang',
      date: '14 Okt 2026',
      likesCount: 248,
      imagePath: '/storage/destinations/borobudur-hd.jpg',
      isMain: true,
      categoryTag: 'Wisata Budaya',
      caption: 'Pemandangan magis Candi Borobudur saat kabut fajar menyelimuti stupa utama, memancarkan kedamaian abadi di lereng Menoreh.',
    ),
    const ProfilePhoto(
      id: 'photo-2',
      title: 'Kawah Ijen Blue Fire',
      location: 'Kawah Ijen, Banyuwangi',
      date: '12 Okt 2026',
      likesCount: 189,
      imagePath: '/storage/destinations/kawah-ijen-hd.jpg',
      isMain: false,
      categoryTag: 'Gunung & Alam',
      caption: 'Pesona fenomena api biru abadi dan danau kawah asam toska terluas di dunia, diselimuti aroma belerang fajar.',
    ),
    const ProfilePhoto(
      id: 'photo-3',
      title: 'Lawang Sewu Heritage',
      location: 'Lawang Sewu, Semarang',
      date: '10 Okt 2026',
      likesCount: 420,
      imagePath: '/storage/destinations/lawang-sewu-hd.jpg',
      isMain: false,
      categoryTag: 'Wisata Budaya',
      caption: 'Lorong-lorong megah berarsitektur kolonial Belanda dengan ribuan pintu dan jendela kaca patri peninggalan NIS.',
    ),
    const ProfilePhoto(
      id: 'photo-4',
      title: 'Pantai Pink Sunset',
      location: 'Pantai Pink, Labuan Bajo',
      date: '05 Okt 2026',
      likesCount: 310,
      imagePath: '/storage/destinations/pantai-pink-hd.jpg',
      isMain: false,
      categoryTag: 'Bahari',
      caption: 'Hamparan pasir berwarna merah muda alami dari serpihan karang merah foraminifera berpadu dengan deburan ombak kristal Flores.',
    ),
    const ProfilePhoto(
      id: 'photo-5',
      title: 'Ranu Kumbolo Camp',
      location: 'Ranu Kumbolo, Semeru',
      date: '28 Sep 2026',
      likesCount: 512,
      imagePath: '/storage/destinations/ranu-kumbolo-hd.jpg',
      isMain: false,
      categoryTag: 'Gunung & Alam',
      caption: 'Danau air tawar di ketinggian 2.400 mdpl lereng Gunung Semeru, tempat terbaik menyambut mentari di celah dua bukit.',
    ),
    const ProfilePhoto(
      id: 'photo-6',
      title: 'Coban Rondo Resto & Alam',
      location: 'Pujon, Malang, Jawa Timur',
      date: '20 Sep 2026',
      likesCount: 395,
      imagePath: '/storage/destinations/coban-rondo-hd.jpg',
      isMain: false,
      categoryTag: 'Kuliner',
      caption: 'Suasana santap nikmat kuliner khas pegunungan di kawasan wisata alam Coban Rondo dengan hawa sejuk pinus.',
    ),
    const ProfilePhoto(
      id: 'photo-7',
      title: 'Curug Lawe Ungaran',
      location: 'Gunung Ungaran, Semarang',
      date: '15 Sep 2026',
      likesCount: 267,
      imagePath: '/storage/destinations/curug-lawe.jpg',
      isMain: false,
      categoryTag: 'Gunung & Alam',
      caption: 'Gemercik air terjun alami di tengah rimbunnya hutan tropis lereng Ungaran, menyajikan kesejukan alami penenang jiwa.',
    ),
    const ProfilePhoto(
      id: 'photo-8',
      title: 'Candi Gedong Songo',
      location: 'Bandungan, Kabupaten Semarang',
      date: '02 Sep 2026',
      likesCount: 618,
      imagePath: '/storage/destinations/gedong-songo.jpg',
      isMain: false,
      categoryTag: 'Wisata Budaya',
      caption: 'Kompleks candi Hindu peninggalan Wangsa Sanjaya di ketinggian 1.200 mdpl yang dibalut kabut tipis dan sumber air panas alami.',
    ),
    const ProfilePhoto(
      id: 'photo-9',
      title: 'Pantai Pink Golden Hour',
      location: 'Pulau Komodo, Manggarai Barat',
      date: '25 Agu 2026',
      likesCount: 472,
      imagePath: '/storage/destinations/pantai-pink.jpg',
      isMain: false,
      categoryTag: 'Bahari',
      caption: 'Cahaya keemasan mentari tenggelam memantul lembut di atas pasir merah muda dan formasi batu karang eksotis.',
    ),
    const ProfilePhoto(
      id: 'photo-10',
      title: 'Puncak Gunung Prau',
      location: 'Dataran Tinggi Dieng, Jawa Tengah',
      date: '18 Agu 2026',
      likesCount: 531,
      imagePath: 'assets/images/feeds/feed_danau_toba.png',
      isMain: false,
      categoryTag: 'Gunung & Alam',
      caption: 'Savana luas bunga daisy dan panorama memukau deretan puncak Sindoro-Sumbing menyambut hangat para pendaki.',
    ),
    const ProfilePhoto(
      id: 'photo-11',
      title: 'Kawah Ijen Vulkanik',
      location: 'Banyuwangi, Jawa Timur',
      date: '10 Agu 2026',
      likesCount: 384,
      imagePath: '/storage/destinations/kawah-ijen.jpg',
      isMain: false,
      categoryTag: 'Gunung & Alam',
      caption: 'Kawasan penambangan belerang tradisional dan lanskap kawah vulkanik megah di perbatasan Bondowoso-Banyuwangi.',
    ),
    const ProfilePhoto(
      id: 'photo-12',
      title: 'Kota Tua Semarang',
      location: 'Semarang Utara, Kota Semarang',
      date: '05 Agu 2026',
      likesCount: 456,
      imagePath: '/storage/destinations/kota-lama.jpg',
      isMain: false,
      categoryTag: 'Wisata Budaya',
      caption: 'Kawasan cagar budaya bernilai sejarah tinggi dengan arsitektur kolonial abad ke-17 yang terawat megah dan menawan.',
    ),
    const ProfilePhoto(
      id: 'photo-13',
      title: 'Kawasan Cagar Budaya',
      location: 'Semarang, Jawa Tengah',
      date: '28 Jul 2026',
      likesCount: 329,
      imagePath: '/storage/destinations/kota-lama.jpg',
      isMain: false,
      categoryTag: 'Wisata Budaya',
      caption: 'Sudut jalanan batu klasik dan bangunan cagar budaya bernuansa masa lampau yang menyimpan jejak peradaban Nusantara.',
    ),
    const ProfilePhoto(
      id: 'photo-14',
      title: 'Panorama Pesisir Bahari',
      location: 'Kepulauan Karimunjawa, Jepara',
      date: '20 Jul 2026',
      likesCount: 412,
      imagePath: 'assets/images/foto_gallery_1.png',
      isMain: false,
      categoryTag: 'Bahari',
      caption: 'Fajar menyingsing di atas pesisir bahari kepulauan tropis dengan deburan ombak jernih dan pasir putih lembut.',
    ),
    const ProfilePhoto(
      id: 'photo-15',
      title: 'Pesona Karang Laut Flores',
      location: 'Taman Nasional Komodo, NTT',
      date: '15 Jul 2026',
      likesCount: 498,
      imagePath: '/storage/destinations/pantai-pink.jpg',
      isMain: false,
      categoryTag: 'Bahari',
      caption: 'Ketenangan senja di tepi laut biru jernih dengan siluet perahu pinisi dan terumbu karang yang menawan.',
    ),
    const ProfilePhoto(
      id: 'photo-16',
      title: 'Gugusan Laut Tropis',
      location: 'Labuan Bajo, NTT',
      date: '08 Jul 2026',
      likesCount: 367,
      imagePath: '/storage/destinations/pantai-pink-hd.jpg',
      isMain: false,
      categoryTag: 'Bahari',
      caption: 'Hamparan laut toska bening membasahi bibir pantai pasir merah muda dengan pemandangan gugusan bukit eksotis.',
    ),
    const ProfilePhoto(
      id: 'photo-17',
      title: 'Cita Rasa Nusantara Magelang',
      location: 'Magelang, Jawa Tengah',
      date: '02 Jul 2026',
      likesCount: 421,
      imagePath: '/storage/missions/rasa-magelang.jpg',
      isMain: false,
      categoryTag: 'Kuliner',
      caption: 'Eksplorasi hidangan legendaris khas Jawa Tengah dengan kelezatan bumbu rempah autentik warisan turun-temurun.',
    ),
    const ProfilePhoto(
      id: 'photo-18',
      title: 'Kedai Klasik Kota Lama',
      location: 'Kota Lama, Semarang',
      date: '25 Jun 2026',
      likesCount: 388,
      imagePath: '/storage/destinations/kota-lama.jpg',
      isMain: false,
      categoryTag: 'Kuliner',
      caption: 'Menikmati seduhan kopi lokal dan kudapan tradisional di sudut bangunan bergaya kolonial Kota Lama.',
    ),
    const ProfilePhoto(
      id: 'photo-19',
      title: 'Santap Hangat Lereng Ungaran',
      location: 'Ungaran, Semarang',
      date: '18 Jun 2026',
      likesCount: 295,
      imagePath: '/storage/destinations/curug-lawe.jpg',
      isMain: false,
      categoryTag: 'Kuliner',
      caption: 'Kudapan hangat pisang goreng aren dan teh poci melati selepas menjelajahi rute jalur curug pegunungan.',
    ),
    const ProfilePhoto(
      id: 'photo-20',
      title: 'Kuliner Tradisional Semeru',
      location: 'Senduro, Lumajang',
      date: '10 Jun 2026',
      likesCount: 342,
      imagePath: '/storage/destinations/ranu-kumbolo-hd.jpg',
      isMain: false,
      categoryTag: 'Kuliner',
      caption: 'Sajian hangat khas masyarakat lereng Semeru penyemangat para penjelajah jalur pendakian.',
    ),
  ];

  final List<FollowerUser> _followers = [
    const FollowerUser(
      id: 'user-nadia',
      name: 'Nadia Salsabila',
      handle: '@nadia_salsabila',
      level: 14,
      avatarPath: '',
      visitedSpotsCount: 22,
      isFollowing: false,
      isFollower: true,
      isVerified: false,
      bio: 'Pemburu sunrise dan kuliner lokal. Baru mulai menapaki jejak petualangan bersama Viaja.',
      title: 'Penjelajah Aktif • Level 14',
    ),
    const FollowerUser(
      id: 'user-bayu',
      name: 'Bayu Pradana',
      handle: '@bayu_explore',
      level: 24,
      avatarPath: 'assets/images/avatar_default.png',
      visitedSpotsCount: 48,
      isFollowing: true,
      isFollower: true,
      isVerified: true,
      bio: 'Pencinta alam bebas dan fotografi lanskap. Menjelajahi setiap jengkal pulau Jawa dan Nusa Tenggara.',
      title: 'Penjelajah Ahli • Level 24',
    ),
    const FollowerUser(
      id: 'user-siti',
      name: 'Siti Alawiyah',
      handle: '@siti_ala',
      level: 18,
      avatarPath: 'assets/images/avatar_default.png',
      visitedSpotsCount: 32,
      isFollowing: true,
      isFollower: true,
      isVerified: false,
      bio: 'Travel blogger dan pegiat wisata sejarah. Menikmati cerita di balik setiap candi dan situs cagar budaya.',
      title: 'Pencari Jejak • Level 18',
    ),
    const FollowerUser(
      id: 'user-reza',
      name: 'Reza Firmansyah',
      handle: '@reza_firm',
      level: 21,
      avatarPath: 'assets/images/avatar_default.png',
      visitedSpotsCount: 40,
      isFollowing: false,
      isFollower: true,
      isVerified: true,
      bio: 'Pendaki gunung dan pelari trail Nusantara. Target: 7 Summits Indonesia.',
      title: 'Penakluk Puncak • Level 21',
    ),
    const FollowerUser(
      id: 'user-dimas',
      name: 'Dimas Runner',
      handle: '@dimas_run',
      level: 16,
      avatarPath: 'assets/images/avatar_default.png',
      visitedSpotsCount: 25,
      isFollowing: true,
      isFollower: true,
      isVerified: false,
      bio: 'Eksplorasi kota dan rute lari pesisir pantai. Melangkah bersama Viaja Expedition.',
      title: 'Penjelajah Muda • Level 16',
    ),
    const FollowerUser(
      id: 'user-maya',
      name: 'Maya Indah',
      handle: '@maya_indah',
      level: 19,
      avatarPath: 'assets/images/avatar_default.png',
      visitedSpotsCount: 36,
      isFollowing: true,
      isFollower: true,
      isVerified: true,
      bio: 'Penyelam laut dalam dan pelindung terumbu karang. Raja Ampat & Banda Neira adalah rumah kedua.',
      title: 'Penjelajah Bahari • Level 19',
    ),
    const FollowerUser(
      id: 'user-bahrul',
      name: 'Bahrul Ulum',
      handle: '@bahrul_u',
      level: 28,
      avatarPath: 'assets/images/avatar_default.png',
      visitedSpotsCount: 64,
      isFollowing: false,
      isFollower: true,
      isVerified: false,
      bio: 'Petualang lintas pulau dengan motor custom. 64 spot tercatat di aplikasi Viaja.',
      title: 'Legenda Penjelajah • Level 28',
    ),
  ];

  final List<VisitedDestinationItem> _destinations = const [
    VisitedDestinationItem(
      name: 'Candi Borobudur',
      region: 'Magelang, Jawa Tengah',
      date: '14 Okt 2026',
      category: 'Candi & Sejarah',
      imagePath: '/storage/destinations/borobudur-hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Kawah Ijen',
      region: 'Banyuwangi, Jawa Timur',
      date: '12 Okt 2026',
      category: 'Gunung Berapi',
      imagePath: '/storage/destinations/kawah-ijen-hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Lawang Sewu',
      region: 'Semarang, Jawa Tengah',
      date: '10 Okt 2026',
      category: 'Warisan Budaya',
      imagePath: '/storage/destinations/lawang-sewu-hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Pantai Pink',
      region: 'Labuan Bajo, NTT',
      date: '05 Okt 2026',
      category: 'Bahari',
      imagePath: '/storage/destinations/pantai-pink-hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Ranu Kumbolo',
      region: 'Lumajang, Jawa Timur',
      date: '28 Sep 2026',
      category: 'Gunung & Danau',
      imagePath: '/storage/destinations/ranu-kumbolo-hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Gunung Bromo',
      region: 'Probolinggo, Jawa Timur',
      date: '20 Sep 2026',
      category: 'Kaldera Vulkanik',
      imagePath: '/storage/destinations/coban-rondo-hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Curug Lawe Benowo',
      region: 'Semarang, Jawa Tengah',
      date: '15 Sep 2026',
      category: 'Air Terjun',
      imagePath: '/storage/destinations/curug-lawe.jpg',
    ),
    VisitedDestinationItem(
      name: 'Candi Gedong Songo',
      region: 'Bandungan, Jawa Tengah',
      date: '02 Sep 2026',
      category: 'Candi Pegunungan',
      imagePath: '/storage/destinations/gedong-songo.jpg',
    ),
  ];

  bool get hasServerProfile => _hasServerProfile;

  bool get hasServerPhotos => _serverPhotos != null;

  UserProfile getUserProfile() => _hasServerProfile
      ? _userProfile
      : _userProfile.copyWith(photosCount: _photos.length);

  void applySessionIdentity({String? name, String? email}) {
    final trimmedName = name?.trim();
    final trimmedEmail = email?.trim();
    final handle = (trimmedEmail != null && trimmedEmail.contains('@'))
        ? trimmedEmail.split('@').first
        : null;
    _userProfile = _userProfile.copyWith(
      name: (trimmedName != null && trimmedName.isNotEmpty)
          ? trimmedName
          : null,
      email: (trimmedEmail != null && trimmedEmail.isNotEmpty)
          ? trimmedEmail
          : null,
      username: (!_hasServerProfile && handle != null && handle.isNotEmpty)
          ? handle
          : null,
    );
  }

  void applyRemoteProfile(RemoteProfile remote) {
    String? nonEmpty(String? value) =>
        (value == null || value.trim().isEmpty) ? null : value.trim();
    _userProfile = _userProfile.copyWith(
      id: nonEmpty(remote.id),
      name: nonEmpty(remote.name),
      username: nonEmpty(remote.username),
      email: nonEmpty(remote.email),
      bio: nonEmpty(remote.bio),
      phone: nonEmpty(remote.phone),
      domicile: nonEmpty(remote.domicile),
      level: remote.level > 0 ? remote.level : null,
      levelTitle: nonEmpty(remote.levelTitle),
      rankBadge: nonEmpty(remote.rankBadge),
      xp: remote.xp,
      destinationsCount: remote.destinationsCount,
      followersCount: remote.followersCount,
      followingCount: remote.followingCount,
      isContributor: remote.isContributor,
      distanceKm: remote.distanceKm,
      photosCount: remote.photosCount ?? _serverPhotos?.length,
    );
    // The server is the source of truth: empty fields stay empty instead
    // of falling back to the sample values.
    const defaults = UserProfile();
    _userProfile = _userProfile.copyWith(
      bio: remote.bio ?? '',
      phone: remote.phone ?? '',
      domicile: remote.domicile ?? '',
      avatarPath: AvatarPaths.of(remote.avatarPath),
      coverPath: remote.coverPath ?? defaults.coverPath,
    );
    _hasServerProfile = true;
  }

  /// Gallery from GET /api/me/photos; the photo count follows it.
  void applyServerPhotos(List<ProfilePhoto> photos) {
    _serverPhotos = List.of(photos);
    _userProfile = _userProfile.copyWith(photosCount: photos.length);
  }

  /// Back to the sample data after signing out.
  void clearServerData() {
    _hasServerProfile = false;
    _serverPhotos = null;
    _userProfile = _sample
        ? const UserProfile(photosCount: 20)
        : UserProfile.blank;
  }

  Future<bool> updateUserProfile(UserProfile updated) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _userProfile = updated;
    return true;
  }

  Future<bool> changePassword(String currentPw, String newPw) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (currentPw != _currentPassword) {
      return false;
    }
    if (newPw.length < 8) {
      return false;
    }
    _currentPassword = newPw;
    return true;
  }

  List<ProfileBadge> getBadges() =>
      _sample ? List.unmodifiable(_badges) : const [];

  List<BadgeCatalogExtra> getBadgeCatalogExtras() =>
      List.unmodifiable(_badgeCatalogExtras);

  List<ProfilePhoto> getPhotos() {
    final server = _serverPhotos;
    if (server != null) return List.unmodifiable(server);
    _photos.removeWhere((p) => p.title == 'Borobudur Sunrise Spot');
    return List.unmodifiable(_photos);
  }

  Future<void> addPhoto(ProfilePhoto photo) async {
    _photos.insert(0, photo);
    _userProfile = _userProfile.copyWith(
      photosCount: _userProfile.photosCount + 1,
    );
  }

  void deletePhoto(String photoId) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx != -1) {
      _photos.removeAt(idx);
      _userProfile = _userProfile.copyWith(
        photosCount: (_userProfile.photosCount - 1).clamp(0, 999999),
      );
    }
  }

  void togglePhotoLike(String photoId) {
    final photos = _serverPhotos ?? _photos;
    final idx = photos.indexWhere((p) => p.id == photoId);
    if (idx != -1) {
      final photo = photos[idx];
      final newLiked = !photo.isLikedByUser;
      final newLikes = newLiked
          ? photo.likesCount + 1
          : (photo.likesCount - 1).clamp(0, 999999);
      photos[idx] = photo.copyWith(
        isLikedByUser: newLiked,
        likesCount: newLikes,
      );
    }
  }

  /// Signed in: the follow lists from the server replace the sample ones.
  List<FollowerUser>? _serverFollowers;
  List<FollowerUser>? _serverFollowing;

  bool get hasServerFollowLists => _serverFollowers != null;

  List<FollowerUser> getFollowers() {
    final server = _serverFollowers;
    if (server != null) return List.unmodifiable(server);
    return List.unmodifiable(_followers.where((u) => u.isFollower).toList());
  }

  List<FollowerUser> getFollowing() {
    final server = _serverFollowing;
    if (server != null) return List.unmodifiable(server);
    return List.unmodifiable(_followers.where((u) => u.isFollowing).toList());
  }

  void setServerFollowLists({
    required List<FollowerUser> followers,
    required List<FollowerUser> following,
  }) {
    _serverFollowers = List.of(followers);
    _serverFollowing = List.of(following);
  }

  /// Back to the sample lists (signed out).
  void clearServerFollowLists() {
    _serverFollowers = null;
    _serverFollowing = null;
  }

  /// Applies a follow change confirmed (or optimistically made) elsewhere.
  /// [user] fills the following list when the traveler is not listed yet.
  void applyFollowState(String userId, bool isFollowing, {FollowerUser? user}) {
    final followers = _serverFollowers;
    final following = _serverFollowing;
    if (followers == null || following == null) {
      final index = _followers.indexWhere((u) => u.id == userId);
      if (index != -1 && _followers[index].isFollowing != isFollowing) {
        toggleFollow(userId);
      }
      return;
    }
    final wasFollowing = following.any((u) => u.id == userId);
    for (var i = 0; i < followers.length; i++) {
      if (followers[i].id == userId) {
        followers[i] = followers[i].copyWith(isFollowing: isFollowing);
      }
    }
    if (isFollowing && !wasFollowing) {
      final known = [
        ...followers,
        ?user,
        ..._followers,
      ].where((u) => u.id == userId).firstOrNull;
      if (known != null) following.insert(0, known.copyWith(isFollowing: true));
    } else if (!isFollowing && wasFollowing) {
      following.removeWhere((u) => u.id == userId);
    }
    if (wasFollowing != isFollowing) {
      _userProfile = _userProfile.copyWith(
        followingCount: isFollowing
            ? _userProfile.followingCount + 1
            : (_userProfile.followingCount - 1).clamp(0, 999999),
      );
    }
  }

  List<VisitedDestinationItem> getVisitedDestinations() =>
      _sample ? List.unmodifiable(_destinations) : const [];

  void toggleFollow(String userId) {
    final following = _serverFollowing;
    if (following != null) {
      applyFollowState(userId, !following.any((u) => u.id == userId));
      return;
    }
    final index = _followers.indexWhere((u) => u.id == userId);
    if (index != -1) {
      final user = _followers[index];
      final newFollowing = !user.isFollowing;
      _followers[index] = user.copyWith(isFollowing: newFollowing);
      _userProfile = _userProfile.copyWith(
        followingCount: newFollowing
            ? _userProfile.followingCount + 1
            : (_userProfile.followingCount - 1).clamp(0, 999999),
      );
    }
  }
}
