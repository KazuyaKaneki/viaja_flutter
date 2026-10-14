import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class ProfileRepository {
  UserProfile _userProfile = const UserProfile();
  String _currentPassword = 'Arkansukangaji123';

  final List<ProfileBadge> _badges = const [
    ProfileBadge(
      id: 'borobudur-master-kuil',
      name: 'Borobudur',
      subtitle: 'Master Kuil',
      location: 'Candi Borobudur, Magelang • Jawa Tengah',
      description:
          'Diberikan kepada penjelajah yang berhasil menguak seluruh rahasia mandala agung Borobudur dan memetakan relief tersembunyi.',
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
      description:
          'Pencapaian ketahanan fisik di medan bersuhu ekstrem di bawah 10°C dengan api biru legendaris saat dini hari.',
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
      description:
          'Penghargaan dedikasi penjelajah yang konsisten mencatat 30 titik singgah penting di lintas pulau.',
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
      description:
          'Kontribusi nyata dalam edukasi kelestarian flora fauna di savana dan hutan musim terakreditasi UNESCO.',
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
      description:
          'Eksplorasi jejak evolusi hominid purba dunia dan lapisan stratigrafi jutaan tahun lalu.',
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
      description:
          'Petualangan menembus semenanjung paling barat pulau Jawa, suaka terakhir Badak Jawa bercula satu.',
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
      description:
          'Menelusuri jejak kedahsyatan awan panas dan sejarah erupsi gunung api paling aktif di Indonesia.',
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
      description:
          'Menyeberangi kaldera pasir berbisik dan menaiki tangga suci kawah Bromo saat terbit fajar.',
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
      description:
          'Pendakian legendaris menembus punggungan savana Sembalun menuju kaldera air biru Segara Anak.',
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
      description:
          'Eksplorasi ekosistem terumbu karang tropis dan pulau tak berpenghuni di Laut Jawa.',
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
      description:
          'Puncak ekspedisi bahari menembus labirin gugusan pulau karang karst zamrud di jantung segitiga karang dunia.',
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
      description:
          'Menyusuri episentrum jalur rempah dunia masa lampau di bawah tatapan megah Gunung Api Banda.',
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
  ];

  final List<ProfilePhoto> _photos = [
    const ProfilePhoto(
      id: 'photo-1',
      title: 'Borobudur Sunrise',
      location: 'Borobudur, Magelang',
      date: '14 Okt 2026',
      likesCount: 248,
      imagePath: 'assets/images/search/borobudur_hd.jpg',
      isMain: true,
      categoryTag: 'Destinasi & Candi',
      caption:
          'Pemandangan magis Candi Borobudur saat kabut fajar menyelimuti stupa utama, memancarkan kedamaian abadi di lereng Menoreh.',
    ),
    const ProfilePhoto(
      id: 'photo-2',
      title: 'Kawah Ijen Blue Fire',
      location: 'Kawah Ijen, Banyuwangi',
      date: '12 Okt 2026',
      likesCount: 189,
      imagePath: 'assets/images/search/kawah_ijen_hd.jpg',
      isMain: false,
      categoryTag: 'Gunung & Trekking',
      caption:
          'Pesona fenomena api biru abadi dan danau kawah asam toska terluas di dunia, diselimuti aroma belerang fajar.',
    ),
    const ProfilePhoto(
      id: 'photo-3',
      title: 'Lawang Sewu Heritage',
      location: 'Lawang Sewu, Semarang',
      date: '10 Okt 2026',
      likesCount: 420,
      imagePath: 'assets/images/search/lawang_sewu_hd.jpg',
      isMain: false,
      categoryTag: 'Destinasi & Candi',
      caption:
          'Lorong-lorong megah berarsitektur kolonial Belanda dengan ribuan pintu dan jendela kaca patri peninggalan NIS.',
    ),
    const ProfilePhoto(
      id: 'photo-4',
      title: 'Pantai Pink Sunset',
      location: 'Pantai Pink, Labuan Bajo',
      date: '05 Okt 2026',
      likesCount: 310,
      imagePath: 'assets/images/search/pantai_pink_hd.jpg',
      isMain: false,
      categoryTag: 'Sunset/Sunrise',
      caption:
          'Hamparan pasir berwarna merah muda alami dari serpihan karang merah foraminifera berpadu dengan deburan ombak kristal Flores.',
    ),
    const ProfilePhoto(
      id: 'photo-5',
      title: 'Ranu Kumbolo Camp',
      location: 'Ranu Kumbolo, Semeru',
      date: '28 Sep 2026',
      likesCount: 512,
      imagePath: 'assets/images/search/ranu_kumbolo_hd.jpg',
      isMain: false,
      categoryTag: 'Gunung & Trekking',
      caption:
          'Danau air tawar di ketinggian 2.400 mdpl lereng Gunung Semeru, tempat terbaik menyambut mentari di celah dua bukit.',
    ),
    const ProfilePhoto(
      id: 'photo-6',
      title: 'Gunung Bromo Sea of Sand',
      location: 'Gunung Bromo, Probolinggo',
      date: '20 Sep 2026',
      likesCount: 395,
      imagePath: 'assets/images/search/coban_rondo_hd.jpg',
      isMain: false,
      categoryTag: 'Sunset/Sunrise',
      caption:
          'Lautan pasir kaldera Tengger membentang luas diterpa kabut dingin pagi hari sebelum menaiki tangga menuju bibir kawah aktif.',
    ),
    const ProfilePhoto(
      id: 'photo-7',
      title: 'Curug Lawe Benowo',
      location: 'Gunung Ungaran, Semarang',
      date: '15 Sep 2026',
      likesCount: 267,
      imagePath: 'assets/images/destination_curug_lawe.png',
      isMain: false,
      categoryTag: 'Destinasi & Candi',
      caption:
          'Gemercik air terjun kembar di tengah rimbunnya hutan tropis lereng Ungaran, menyajikan kesejukan alami penenang jiwa.',
    ),
    const ProfilePhoto(
      id: 'photo-8',
      title: 'Candi Gedong Songo',
      location: 'Bandungan, Kabupaten Semarang',
      date: '02 Sep 2026',
      likesCount: 618,
      imagePath: 'assets/images/destination_gedong_songo.png',
      isMain: false,
      categoryTag: 'Sunset/Sunrise',
      caption:
          'Kompleks candi Hindu peninggalan Wangsa Sanjaya di ketinggian 1.200 mdpl yang dibalut kabut tipis dan sumber air panas alami.',
    ),
  ];

  final List<FollowerUser> _followers = [
    const FollowerUser(
      id: 'user-bayu',
      name: 'Bayu Pradana',
      handle: '@bayu_explore',
      level: 24,
      avatarPath: 'assets/images/feeds/avatar_farel.png',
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
      avatarPath: 'assets/images/avatar_magelang.png',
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
      avatarPath: 'assets/images/feeds/avatar_bahrul.png',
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
      avatarPath: 'assets/images/feeds/avatar_nduy.png',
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
      avatarPath: 'assets/images/feeds/avatar_rudy.png',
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
      avatarPath: 'assets/images/feeds/avatar_bahrul.png',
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
      imagePath: 'assets/images/search/borobudur_hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Kawah Ijen',
      region: 'Banyuwangi, Jawa Timur',
      date: '12 Okt 2026',
      category: 'Gunung Berapi',
      imagePath: 'assets/images/search/kawah_ijen_hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Lawang Sewu',
      region: 'Semarang, Jawa Tengah',
      date: '10 Okt 2026',
      category: 'Warisan Budaya',
      imagePath: 'assets/images/search/lawang_sewu_hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Pantai Pink',
      region: 'Labuan Bajo, NTT',
      date: '05 Okt 2026',
      category: 'Bahari',
      imagePath: 'assets/images/search/pantai_pink_hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Ranu Kumbolo',
      region: 'Lumajang, Jawa Timur',
      date: '28 Sep 2026',
      category: 'Gunung & Danau',
      imagePath: 'assets/images/search/ranu_kumbolo_hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Gunung Bromo',
      region: 'Probolinggo, Jawa Timur',
      date: '20 Sep 2026',
      category: 'Kaldera Vulkanik',
      imagePath: 'assets/images/search/coban_rondo_hd.jpg',
    ),
    VisitedDestinationItem(
      name: 'Curug Lawe Benowo',
      region: 'Semarang, Jawa Tengah',
      date: '15 Sep 2026',
      category: 'Air Terjun',
      imagePath: 'assets/images/destination_curug_lawe.png',
    ),
    VisitedDestinationItem(
      name: 'Candi Gedong Songo',
      region: 'Bandungan, Jawa Tengah',
      date: '02 Sep 2026',
      category: 'Candi Pegunungan',
      imagePath: 'assets/images/destination_gedong_songo.png',
    ),
  ];

  UserProfile getUserProfile() => _userProfile;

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

  List<ProfileBadge> getBadges() => List.unmodifiable(_badges);

  List<ProfilePhoto> getPhotos() {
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
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx != -1) {
      final photo = _photos[idx];
      final newLiked = !photo.isLikedByUser;
      final newLikes = newLiked ? photo.likesCount + 1 : (photo.likesCount - 1).clamp(0, 999999);
      _photos[idx] = photo.copyWith(
        isLikedByUser: newLiked,
        likesCount: newLikes,
      );
    }
  }

  List<FollowerUser> getFollowers() =>
      List.unmodifiable(_followers.where((u) => u.isFollower).toList());

  List<FollowerUser> getFollowing() =>
      List.unmodifiable(_followers.where((u) => u.isFollowing).toList());

  List<VisitedDestinationItem> getVisitedDestinations() =>
      List.unmodifiable(_destinations);

  void toggleFollow(String userId) {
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
