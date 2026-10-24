import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';

abstract class FeedsRepository {
  List<FeedUser> getUsers();
  List<FeedPost> getPosts();
  List<FeedStory> getStories();
  List<String> getSearchHistory();
  List<String> getPopularHashtags();
  List<FeedTraveler> getRecommendedTravelers();
  List<FeedDestination> getPopularDestinations();
  Map<String, List<FeedComment>> getInitialComments();
  List<FeedNotification> getNotifications();
  FeedOtherUserProfile? getTravelerProfile(String id);
  FeedPost createLocalPost(FeedPostDraft draft);
}

class FeedPostDraft {
  final String authorName;
  final String handle;
  final String avatarPath;
  final String level;
  final String location;
  final String caption;
  final String imagePath;
  final List<String> images;
  final List<String> hashtags;
  final CompletedMission? completedMission;
  final FeedBadgeAttachment? badge;

  const FeedPostDraft({
    required this.authorName,
    required this.handle,
    required this.avatarPath,
    required this.level,
    required this.location,
    required this.caption,
    this.imagePath = '',
    this.images = const [],
    this.hashtags = const [],
    this.completedMission,
    this.badge,
  });
}

FeedPost buildFeedPostFromDraft(FeedPostDraft draft) {
  final images = draft.images.where((path) => path.isNotEmpty).toList();
  if (images.isEmpty && draft.imagePath.isNotEmpty) {
    images.add(draft.imagePath);
  }
  final coverImage = draft.imagePath.isNotEmpty
      ? draft.imagePath
      : (images.isNotEmpty ? images.first : '');
  return FeedPost(
    id: 'post-kamu-${DateTime.now().microsecondsSinceEpoch}',
    authorId: 'kamu',
    author: draft.authorName,
    handle: draft.handle,
    location: draft.location,
    level: draft.level,
    avatarPath: draft.avatarPath,
    imagePath: coverImage,
    images: images,
    title: draft.location,
    caption: draft.caption,
    hashtags: draft.hashtags,
    likesCount: 0,
    commentsCount: 0,
    sharesCount: 0,
    timeAgo: 'Baru saja',
    completedMission: draft.completedMission,
    badge: draft.badge,
  );
}

/// The feed without sample content (release builds): only the signed-in
/// user's own entry and an empty "Your Story", so posting and ownership
/// still work; everything else comes from the server.
class EmptyFeedsRepository implements FeedsRepository {
  const EmptyFeedsRepository();

  static const String _defaultAvatar = 'assets/images/avatar_default.png';

  @override
  FeedPost createLocalPost(FeedPostDraft draft) =>
      buildFeedPostFromDraft(draft);

  @override
  List<FeedUser> getUsers() => const [
    FeedUser(
      id: 'kamu',
      name: 'Kamu',
      handle: '@kamu',
      level: '',
      avatarPath: _defaultAvatar,
    ),
  ];

  @override
  List<FeedPost> getPosts() => const [];

  @override
  List<FeedStory> getStories() => const [
    FeedStory(
      id: 'your-story',
      userId: 'kamu',
      name: 'Your Story',
      avatarPath: _defaultAvatar,
      handle: '@kamu',
      items: [],
    ),
  ];

  @override
  List<String> getSearchHistory() => const [];

  @override
  List<String> getPopularHashtags() => const [];

  @override
  List<FeedTraveler> getRecommendedTravelers() => const [];

  @override
  List<FeedDestination> getPopularDestinations() => const [];

  @override
  Map<String, List<FeedComment>> getInitialComments() => const {};

  @override
  List<FeedNotification> getNotifications() => const [];

  @override
  FeedOtherUserProfile? getTravelerProfile(String id) => null;
}

/// The feed for the given sample-content setting.
FeedsRepository defaultFeedsRepository() => SampleData.enabled
    ? const MockFeedsRepository()
    : const EmptyFeedsRepository();

class MockFeedsRepository implements FeedsRepository {
  const MockFeedsRepository();

  @override
  FeedPost createLocalPost(FeedPostDraft draft) =>
      buildFeedPostFromDraft(draft);

  @override
  List<FeedUser> getUsers() => const [
    FeedUser(
      id: 'kamu',
      name: 'Kamu',
      handle: '@kamu',
      level: 'Lvl 14',
      avatarPath: 'assets/images/feeds/avatar_user.png',
    ),
    FeedUser(
      id: 'bahrul',
      name: 'Bahrul Explorer',
      handle: '@bahrululum',
      level: 'Lvl 12',
      avatarPath: 'assets/images/feeds/avatar_bahrul.png',
      shortName: 'Bahrul',
    ),
    FeedUser(
      id: 'nduy',
      name: 'Nduy',
      handle: '@nduytravel',
      level: 'Lvl 9',
      avatarPath: 'assets/images/feeds/avatar_nduy.png',
      shortName: 'Nduy',
    ),
    FeedUser(
      id: 'rudy',
      name: 'Rudy Petualang',
      handle: '@magelangexplore',
      level: 'Lvl 15',
      avatarPath: 'assets/images/feeds/avatar_rudy.png',
      shortName: 'Magelang',
    ),
    FeedUser(
      id: 'farel',
      name: 'Farel',
      handle: '@fareladitya',
      level: 'Lvl 8',
      avatarPath: 'assets/images/feeds/avatar_farel.png',
      shortName: 'Farel',
    ),
    FeedUser(
      id: 'rakhuy',
      name: 'Rakhuy Explorer',
      handle: '@rakhawav',
      level: 'Lvl 12',
      avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
      shortName: 'Rakhuy',
    ),
  ];

  @override
  List<FeedPost> getPosts() => const [
    FeedPost(
      id: 'danau-toba-rakhuy',
      authorId: 'rakhuy',
      author: 'Rakhuy Explorer',
      handle: '@rakhawav',
      location: 'Danau Toba, Sumatera Utara',
      level: 'Lvl 12',
      avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
      imagePath: 'assets/images/feeds/feed_danau_toba.png',
      title: 'Danau Toba',
      caption: 'Menjelajahi keindahan Danau Toba yang menakjubkan! 🌅',
      hashtags: ['#DanauToba', '#SumateraUtara', '#ViajaMisi'],
      likesCount: 2400,
      commentsCount: 3,
      sharesCount: 85,
      timeAgo: '2 jam yang lalu',
      completedMission: CompletedMission(name: 'Misi Danau Toba', xp: 150),
    ),
    FeedPost(
      id: 'pantai-pink-rakhuy',
      authorId: 'rakhuy',
      author: 'Rakhuy Explorer',
      handle: '@rakhawav',
      location: 'Pantai Pink, Labuan Bajo',
      level: 'Lvl 12',
      avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
      imagePath: 'assets/images/feeds/destination_pantai_pink.png',
      title: 'Pantai Pink',
      caption: 'Pesisir merah muda berpadu air laut jernih Flores. Rute ekspedisi luar biasa! 🌊',
      hashtags: ['#PantaiPink', '#LabuanBajo', '#ViajaTrip'],
      likesCount: 1640,
      commentsCount: 0,
      sharesCount: 42,
      timeAgo: '5 jam yang lalu',
    ),
    FeedPost(
      id: 'danau-toba-bahrul',
      authorId: 'bahrul',
      author: 'Bahrul Explorer',
      handle: '@bahrululum',
      location: 'Pantai Pink, Labuan Bajo',
      level: 'Lvl 12',
      avatarPath: 'assets/images/feeds/avatar_bahrul.png',
      imagePath: 'assets/images/feeds/destination_pantai_pink.png',
      title: 'Pantai Pink',
      caption: 'Pasir merah muda eksotis dan laut toska yang menakjubkan di Pantai Pink! 🌊🪸',
      hashtags: ['#PantaiPink', '#LabuanBajo', '#ViajaQuest'],
      likesCount: 1850,
      commentsCount: 2,
      sharesCount: 64,
      timeAgo: '3 jam yang lalu',
      completedMission: CompletedMission(name: 'Misi Pantai Pink', xp: 120),
    ),
    FeedPost(
      id: 'borobudur-rudy',
      authorId: 'rudy',
      author: 'Rudy Petualang',
      handle: '@magelangexplore',
      location: 'Candi Borobudur, Magelang',
      level: 'Lvl 15',
      avatarPath: 'assets/images/feeds/avatar_rudy.png',
      imagePath: 'assets/images/destination_borobudur.png',
      title: 'Candi Borobudur',
      caption: 'Pagi hari yang syahdu di pelataran Borobudur dengan kabut fajar magis 🏯✨',
      hashtags: ['#Borobudur', '#Magelang', '#ViajaHeritage'],
      likesCount: 3120,
      commentsCount: 2,
      sharesCount: 110,
      timeAgo: '4 jam yang lalu',
      completedMission: CompletedMission(name: 'Misi Candi Borobudur', xp: 200),
    ),
    FeedPost(
      id: 'kawah-ijen-nduy',
      authorId: 'nduy',
      author: 'Nduy',
      handle: '@nduytravel',
      location: 'Kawah Ijen, Banyuwangi',
      level: 'Lvl 9',
      avatarPath: 'assets/images/feeds/avatar_nduy.png',
      imagePath: 'assets/images/destination_kawah_ijen.png',
      title: 'Kawah Ijen',
      caption: 'Tantangan mendaki dini hari terbayar tuntas dengan panorama blue fire Ijen 🌋🔥',
      hashtags: ['#KawahIjen', '#Banyuwangi', '#BlueFire'],
      likesCount: 1420,
      commentsCount: 2,
      sharesCount: 53,
      timeAgo: '5 jam yang lalu',
      completedMission: CompletedMission(name: 'Misi Kawah Ijen', xp: 180),
    ),
    FeedPost(
      id: 'ranu-kumbolo-farel',
      authorId: 'farel',
      author: 'Farel',
      handle: '@fareladitya',
      location: 'Curug Lawe, Ungaran',
      level: 'Lvl 8',
      avatarPath: 'assets/images/feeds/avatar_farel.png',
      imagePath: 'assets/images/curuglawe.jpg',
      title: 'Curug Lawe',
      caption: 'Segarnya gemericik air terjun tersembunyi di lereng Gunung Ungaran 🌿💦',
      hashtags: ['#CurugLawe', '#Ungaran', '#ViajaNature'],
      likesCount: 980,
      commentsCount: 2,
      sharesCount: 29,
      timeAgo: '6 jam yang lalu',
      completedMission: CompletedMission(name: 'Misi Curug Lawe', xp: 100),
    ),
  ];

  @override
  List<FeedStory> getStories() => const [
    FeedStory(
      id: 'your-story',
      userId: 'kamu',
      name: 'Your Story',
      avatarPath: 'assets/images/feeds/avatar_user.png',
      handle: '@kamu',
      level: 'Lvl 14',
      items: [
        FeedStoryItem(
          id: 's-kamu-1',
          imagePath: 'assets/images/feeds/story_background.png',
          caption: 'Perjalanan hari ini 🎒 #ViajaMisi',
          location: 'Lokasi kamu',
          timeAgo: '1j',
          viewers: [
            FeedStoryViewer(
              id: 'rakhuy',
              name: 'Rakhuy Explorer',
              handle: '@rakhawav',
              avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
              timeAgo: '5m yang lalu',
            ),
            FeedStoryViewer(
              id: 'bahrul',
              name: 'Bahrul Explorer',
              handle: '@bahrululum',
              avatarPath: 'assets/images/feeds/avatar_bahrul.png',
              timeAgo: '12m yang lalu',
            ),
            FeedStoryViewer(
              id: 'nduy',
              name: 'Nduy',
              handle: '@nduytravel',
              avatarPath: 'assets/images/feeds/avatar_nduy.png',
              timeAgo: '20m yang lalu',
            ),
            FeedStoryViewer(
              id: 'rudy',
              name: 'Rudy Petualang',
              handle: '@magelangexplore',
              avatarPath: 'assets/images/feeds/avatar_rudy.png',
              timeAgo: '45m yang lalu',
            ),
          ],
        ),
      ],
    ),
    FeedStory(
      id: 'bahrul',
      userId: 'bahrul',
      name: 'Bahrul',
      avatarPath: 'assets/images/feeds/avatar_bahrul.png',
      handle: '@bahrululum',
      level: 'Lvl 12',
      items: [
        FeedStoryItem(
          id: 's-bahrul-1',
          imagePath: 'assets/images/feeds/story_background.png',
          caption: 'Menikmati perjalanan 🌅 #LabuanBajo #ViajaMisi',
          location: 'Pantai Pink, Labuan Bajo',
          timeAgo: '3j',
        ),
        FeedStoryItem(
          id: 's-bahrul-2',
          imagePath: 'assets/images/feeds/destination_pantai_pink.png',
          caption: 'Sunset terindah di Labuan Bajo ✨',
          location: 'Pantai Pink, Labuan Bajo',
          timeAgo: '2j',
        ),
      ],
    ),
    FeedStory(
      id: 'nduy',
      userId: 'nduy',
      name: 'Nduy',
      avatarPath: 'assets/images/feeds/avatar_nduy.png',
      handle: '@nduytravel',
      level: 'Lvl 9',
      items: [
        FeedStoryItem(
          id: 's-nduy-1',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
          caption: 'Pemandangan hari ini 📸 #DanauToba #ViajaMisi',
          location: 'Danau Toba, Sumatera Utara',
          timeAgo: '5j',
        ),
      ],
    ),
    FeedStory(
      id: 'rudy',
      userId: 'rudy',
      name: 'Magelang',
      avatarPath: 'assets/images/feeds/avatar_rudy.png',
      handle: '@magelangexplore',
      level: 'Lvl 15',
      items: [
        FeedStoryItem(
          id: 's-rudy-1',
          imagePath: 'assets/images/feeds/story_background.png',
          caption: 'Cerita perjalanan seru nih! 🔥 #ViajaMisi',
          location: 'Pantai Pink, Labuan Bajo',
          timeAgo: '3j',
        ),
        FeedStoryItem(
          id: 's-rudy-2',
          imagePath: 'assets/images/destination_borobudur.png',
          caption: 'Pagi hari di pelataran Borobudur 🏯',
          location: 'Magelang, Jawa Tengah',
          timeAgo: '1j',
        ),
      ],
    ),
    FeedStory(
      id: 'farel',
      userId: 'farel',
      name: 'Farel',
      avatarPath: 'assets/images/feeds/avatar_farel.png',
      handle: '@fareladitya',
      level: 'Lvl 8',
      items: [
        FeedStoryItem(
          id: 's-farel-1',
          imagePath: 'assets/images/feeds/destination_pantai_pink.png',
          caption: 'Jelajah bareng yuk! 🚀 #LabuanBajo #ViajaMisi',
          location: 'Pantai Komodo, NTT',
          timeAgo: '6j',
        ),
      ],
    ),
    FeedStory(
      id: 'rakhuy',
      userId: 'rakhuy',
      name: 'Rakhuy',
      avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
      handle: '@rakhawav',
      level: 'Lvl 12',
      items: [
        FeedStoryItem(
          id: 's-rakhuy-1',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
          caption: 'Ekspedisi Danau Toba dimulai 🌄 #ViajaMisi',
          location: 'Danau Toba, Sumatera Utara',
          timeAgo: '4j',
        ),
        FeedStoryItem(
          id: 's-rakhuy-2',
          imagePath: 'assets/images/destination_kawah_ijen.png',
          caption: 'Rute berikutnya siap dijelajahi ⛰️ #ViajaMisi',
          location: 'Kawah Ijen, Banyuwangi',
          timeAgo: '2j',
        ),
      ],
    ),
  ];

  @override
  List<String> getSearchHistory() => const [
    'Danau Toba',
    'Rakhuy Explorer',
    'Sumatera Utara',
  ];

  @override
  List<String> getPopularHashtags() => const [
    '#DanauToba',
    '#SumateraUtara',
    '#ViajaMisi',
  ];

  @override
  List<FeedTraveler> getRecommendedTravelers() => const [
    FeedTraveler(
      id: 'rakhuy',
      name: 'Rakhuy Explorer',
      handle: '@rakhawav',
      level: 'Lvl 12',
      avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
      isVerified: true,
    ),
    FeedTraveler(
      id: 'bahrul',
      name: 'Bahrul Explorer',
      handle: '@bahrululum',
      level: 'Lvl 12',
      avatarPath: 'assets/images/feeds/avatar_bahrul.png',
      isVerified: true,
    ),
  ];

  @override
  List<FeedDestination> getPopularDestinations() => const [
    FeedDestination(
      id: 'danau-toba',
      name: 'Danau Toba',
      location: 'Sumatera Utara',
      imagePath: 'assets/images/feeds/feed_danau_toba.png',
      rating: '4.9',
      distance: '12 km',
      category: 'Alam & Danau',
      postsCount: '1.2k Post Traveler',
      isBookmarked: false,
    ),
    FeedDestination(
      id: 'pantai-pink',
      name: 'Pantai Pink',
      location: 'Nusa Tenggara Timur',
      imagePath: 'assets/images/feeds/destination_pantai_pink.png',
      rating: '4.9',
      distance: '24 km',
      category: 'Pegunungan',
      postsCount: '2.4k Post Traveler',
      isBookmarked: false,
    ),
  ];

  @override
  Map<String, List<FeedComment>> getInitialComments() => const {
    'danau-toba-rakhuy': [
      FeedComment(
        id: 'c-rakhuy-1',
        authorId: 'farel',
        author: 'Farel',
        avatarPath: 'assets/images/feeds/avatar_farel.png',
        timeAgo: '15m lalu',
        text: 'Keren banget view Danau Toba dari angle ini!\nMisinya susah ga bro?',
        level: 'Lvl 8',
      ),
      FeedComment(
        id: 'c-rakhuy-2',
        authorId: 'rudy',
        author: 'Rudy Petualang',
        avatarPath: 'assets/images/feeds/avatar_rudy.png',
        timeAgo: '42m lalu',
        text: 'Mantap +150 XP nya! Gua minggu depan rencana mau ambil misi Danau Toba juga nih\n🚀',
        level: 'Lvl 15',
      ),
      FeedComment(
        id: 'c-rakhuy-3',
        authorId: 'rakhuy',
        author: 'Rakhuy Explorer',
        avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
        timeAgo: '10m lalu',
        text: '@David_H Gas bro! Coba check-in pagi pas sunrise, keren parah viewnya!',
        level: 'Lvl 12',
      ),
    ],
    'danau-toba-bahrul': [
      FeedComment(
        id: 'c-bahrul-1',
        authorId: 'nduy',
        author: 'Nduy',
        avatarPath: 'assets/images/feeds/avatar_nduy.png',
        timeAgo: '1j lalu',
        text: 'Keren fotonya Rul, ombaknya tenang ga di Pantai Pink?',
        level: 'Lvl 9',
      ),
      FeedComment(
        id: 'c-bahrul-2',
        authorId: 'bahrul',
        author: 'Bahrul Explorer',
        avatarPath: 'assets/images/feeds/avatar_bahrul.png',
        timeAgo: '30m lalu',
        text: 'Tenang banget Nduy, airnya jernih toska keliatan karangnya!',
        level: 'Lvl 12',
      ),
    ],
    'borobudur-rudy': [
      FeedComment(
        id: 'c-borobudur-1',
        authorId: 'farel',
        author: 'Farel',
        avatarPath: 'assets/images/feeds/avatar_farel.png',
        timeAgo: '2j lalu',
        text: 'MasyaAllah syahdu banget Borobudur pagi hari. Ambil paket sunrise ya?',
        level: 'Lvl 8',
      ),
      FeedComment(
        id: 'c-borobudur-2',
        authorId: 'rudy',
        author: 'Rudy Petualang',
        avatarPath: 'assets/images/feeds/avatar_rudy.png',
        timeAgo: '1j lalu',
        text: 'Iya Rel, masuk sebelum jam 6 pagi udaranya segar banget!',
        level: 'Lvl 15',
      ),
    ],
    'kawah-ijen-nduy': [
      FeedComment(
        id: 'c-ijen-1',
        authorId: 'rakhuy',
        author: 'Rakhuy Explorer',
        avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
        timeAgo: '3j lalu',
        text: 'Blue fire nya dapet ga Nduy? Bau belerangnya pekat?',
        level: 'Lvl 12',
      ),
      FeedComment(
        id: 'c-ijen-2',
        authorId: 'nduy',
        author: 'Nduy',
        avatarPath: 'assets/images/feeds/avatar_nduy.png',
        timeAgo: '2j lalu',
        text: 'Dapet banget Huy! Wajib sewa masker gas sebelum turun ke kawah.',
        level: 'Lvl 9',
      ),
    ],
    'ranu-kumbolo-farel': [
      FeedComment(
        id: 'c-kumbolo-1',
        authorId: 'bahrul',
        author: 'Bahrul Explorer',
        avatarPath: 'assets/images/feeds/avatar_bahrul.png',
        timeAgo: '5j lalu',
        text: 'Tanjakan Cinta kuat ga lewat tanpa noleh ke belakang haha?',
        level: 'Lvl 12',
      ),
      FeedComment(
        id: 'c-kumbolo-2',
        authorId: 'farel',
        author: 'Farel',
        avatarPath: 'assets/images/feeds/avatar_farel.png',
        timeAgo: '4j lalu',
        text: 'Aman Rul, fokus langkah kaki aja biar ga kepeleset kerikil!',
        level: 'Lvl 8',
      ),
    ],
  };

  @override
  List<FeedNotification> getNotifications() => const [
    FeedNotification(
      id: 'like-bahrul',
      actor: 'Bahrul Ulum',
      action: 'menyukai postinganmu di',
      destination: 'Danau Toba',
      timeAgo: '10 mnt lalu',
      avatarPath: 'assets/images/feeds/avatar_bahrul.png',
      thumbnailPath: 'assets/images/feeds/feed_danau_toba.png',
      level: 'Lv.14',
      type: FeedNotificationType.like,
      isUnread: true,
    ),
    FeedNotification(
      id: 'comment-farel',
      actor: 'Farel Aditya',
      action: ': “Keren banget view Danau Toba dari angle ini!”',
      timeAgo: '25 mnt lalu',
      avatarPath: 'assets/images/feeds/avatar_farel.png',
      thumbnailPath: 'assets/images/feeds/feed_danau_toba.png',
      level: 'Lv.12',
      type: FeedNotificationType.comment,
      isUnread: true,
    ),
    FeedNotification(
      id: 'share-siti',
      actor: 'Siti Alawiyah',
      action: 'membagikan jurnal petualanganmu ke Story',
      timeAgo: '2 jam lalu',
      avatarPath: 'assets/images/feeds/avatar_nduy.png',
      thumbnailPath: 'assets/images/destination_borobudur.png',
      level: 'Lv.18',
      type: FeedNotificationType.share,
      isUnread: true,
    ),
    FeedNotification(
      id: 'mention-bayu',
      actor: 'Bayu Pradana',
      action: 'menandai kamu dalam komentar di',
      destination: 'Candi Borobudur',
      timeAgo: 'Kemarin, 16:40 WIB',
      avatarPath: 'assets/images/feeds/avatar_rudy.png',
      level: 'Lv.24',
      type: FeedNotificationType.mention,
      isYesterday: true,
    ),
    FeedNotification(
      id: 'like-reza',
      actor: 'Reza Firmansyah',
      extraActor: ' dan 14 lainnya',
      action: 'menyukai foto ekspedisimu di',
      destination: 'Kawah Ijen',
      timeAgo: 'Kemarin, 09:15 WIB',
      avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
      thumbnailPath: 'assets/images/destination_kawah_ijen.png',
      level: 'Lv.31',
      type: FeedNotificationType.like,
      isYesterday: true,
    ),
  ];

  @override
  FeedOtherUserProfile? getTravelerProfile(String id) {
    final profiles = <String, FeedOtherUserProfile>{
      'rakhuy': const FeedOtherUserProfile(
        id: 'rakhuy',
        name: 'Rakhuy Explorer',
        handle: '@rakhawav',
        level: 'Lvl 12',
        levelTitle: 'Level 12 Wanderer',
        rankBadge: 'Penjelajah Tangguh',
        bio: 'Menjelajahi keindahan Danau Toba, Kawah Ijen, dan puncak-puncak eksotis Indonesia. Selalu mencari rute baru!',
        avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
        coverPath: 'assets/images/backgrounduser.png',
        destinationsCount: 36,
        followersCount: 2450,
        followingCount: 310,
        distanceKm: 1120.4,
        photos: [
          FeedOtherUserPhoto(
            id: 'ph-rakhuy-1',
            title: 'Pesona Danau Toba',
            location: 'Danau Toba, Sumatera Utara',
            date: '20 Okt 2026',
            likesCount: 142,
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Pemandangan spektakuler perairan Danau Toba dari ketinggian bukit.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rakhuy-2',
            title: 'Kawah Ijen Blue Fire',
            location: 'Banyuwangi, Jawa Timur',
            date: '18 Okt 2026',
            likesCount: 189,
            imagePath: 'assets/images/destination_kawah_ijen.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Dingin menusuk tapi panorama api biru sungguh magis.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rakhuy-3',
            title: 'Matahari Terbit Borobudur',
            location: 'Magelang, Jawa Tengah',
            date: '15 Okt 2026',
            likesCount: 220,
            imagePath: 'assets/images/destination_borobudur.png',
            categoryTag: 'Wisata Budaya',
            caption: 'Kabut fajar yang menyelimuti stupa megah candi peninggalan Mataram Kuno.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rakhuy-4',
            title: 'Trekking Curug Lawe',
            location: 'Ungaran, Jawa Tengah',
            date: '12 Okt 2026',
            likesCount: 95,
            imagePath: 'assets/images/curuglawe.jpg',
            categoryTag: 'Gunung & Alam',
            caption: 'Jalur sungai berbatu menuju air terjun tersembunyi lereng Gunung Ungaran.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rakhuy-5',
            title: 'Gereja Blenduk Kota Lama',
            location: 'Kota Lama, Semarang',
            date: '08 Okt 2026',
            likesCount: 115,
            imagePath: 'assets/images/kotatuasemarang.jpg',
            categoryTag: 'Wisata Budaya',
            caption: 'Menikmati arsitektur kolonial peninggalan masa lampau di jantung kota.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rakhuy-6',
            title: 'Eksotika Pantai Pink',
            location: 'Labuan Bajo, NTT',
            date: '05 Okt 2026',
            likesCount: 260,
            imagePath: 'assets/images/feeds/destination_pantai_pink.png',
            categoryTag: 'Bahari',
            caption: 'Warna pasir merah muda berpadu dengan jernihnya air laut Flores.',
          ),
        ],
      ),
      'bahrul': const FeedOtherUserProfile(
        id: 'bahrul',
        name: 'Bahrul Explorer',
        handle: '@bahrululum',
        level: 'Lvl 12',
        levelTitle: 'Level 12 Adventurer',
        rankBadge: 'Pemandu Jalur',
        bio: 'Solo backpacker & pegiat alam terbuka. Berbagi jejak setiap langkah penjelajahan Nusantara.',
        avatarPath: 'assets/images/feeds/avatar_bahrul.png',
        coverPath: 'assets/images/backgrounduser.png',
        destinationsCount: 28,
        followersCount: 1980,
        followingCount: 240,
        distanceKm: 890.5,
        photos: [
          FeedOtherUserPhoto(
            id: 'ph-bahrul-1',
            title: 'Danau Toba Sore',
            location: 'Sumatera Utara',
            date: '21 Okt 2026',
            likesCount: 164,
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Hembusan angin sejuk menemani senja di tepian kaldera.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-bahrul-2',
            title: 'Borobudur Heritage',
            location: 'Magelang, Jawa Tengah',
            date: '17 Okt 2026',
            likesCount: 130,
            imagePath: 'assets/images/destination_borobudur.png',
            categoryTag: 'Wisata Budaya',
            caption: 'Eksplorasi warisan dunia penuh nilai sejarah luhur.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-bahrul-3',
            title: 'Pesona Laut Pink',
            location: 'NTT',
            date: '14 Okt 2026',
            likesCount: 210,
            imagePath: 'assets/images/feeds/destination_pantai_pink.png',
            categoryTag: 'Bahari',
            caption: 'Surga bahari Indonesia timur yang tiada duanya.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-bahrul-4',
            title: 'Kawah Ijen Sunrise',
            location: 'Banyuwangi',
            date: '10 Okt 2026',
            likesCount: 175,
            imagePath: 'assets/images/destination_kawah_ijen.png',
            categoryTag: 'Gunung & Alam',
            caption:
                'Mentari pagi menyinari danau kawah asam terbesar di dunia.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-bahrul-5',
            title: 'Susur Air Terjun',
            location: 'Ungaran',
            date: '06 Okt 2026',
            likesCount: 88,
            imagePath: 'assets/images/curuglawe.jpg',
            categoryTag: 'Gunung & Alam',
            caption: 'Suasana asri nan damai di pedalaman hutan Jawa Tengah.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-bahrul-6',
            title: 'Lorong Kota Lama',
            location: 'Semarang',
            date: '02 Okt 2026',
            likesCount: 104,
            imagePath: 'assets/images/kotatuasemarang.jpg',
            categoryTag: 'Wisata Budaya',
            caption: 'Sudut estetik bangunan kuno penuh kenangan.',
          ),
        ],
      ),
      'nduy': const FeedOtherUserProfile(
        id: 'nduy',
        name: 'Nduy',
        handle: '@nduytravel',
        level: 'Lvl 9',
        levelTitle: 'Level 9 Explorer',
        rankBadge: 'Penjelajah Muda',
        bio: 'Pecinta fotografi alam & wisata budaya. Selalu siap mengabadikan momen terindah perjalanan.',
        avatarPath: 'assets/images/feeds/avatar_nduy.png',
        coverPath: 'assets/images/backgrounduser.png',
        destinationsCount: 19,
        followersCount: 890,
        followingCount: 180,
        distanceKm: 520.0,
        photos: [
          FeedOtherUserPhoto(
            id: 'ph-nduy-1',
            title: 'Kawah Ijen Pagi',
            location: 'Banyuwangi',
            date: '22 Okt 2026',
            likesCount: 95,
            imagePath: 'assets/images/destination_kawah_ijen.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Tantangan tanjakan berpasir terbayar tuntas saat tiba di bibir kawah.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-nduy-2',
            title: 'Pantai Pink Seru',
            location: 'Labuan Bajo',
            date: '16 Okt 2026',
            likesCount: 140,
            imagePath: 'assets/images/feeds/destination_pantai_pink.png',
            categoryTag: 'Bahari',
            caption:
                'Bermain air jernih dan berburu foto sunset di pantai pink.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-nduy-3',
            title: 'Danau Toba Indah',
            location: 'Sumatera Utara',
            date: '11 Okt 2026',
            likesCount: 120,
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Panorama perbukitan hijau mengelilingi danau vulkanik raksasa.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-nduy-4',
            title: 'Relief Borobudur',
            location: 'Magelang',
            date: '07 Okt 2026',
            likesCount: 88,
            imagePath: 'assets/images/destination_borobudur.png',
            categoryTag: 'Wisata Budaya',
            caption:
                'Detail pahatan batu relief yang menyimpan filosofi mendalam.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-nduy-5',
            title: 'Gemericik Curug Lawe',
            location: 'Ungaran',
            date: '03 Okt 2026',
            likesCount: 65,
            imagePath: 'assets/images/curuglawe.jpg',
            categoryTag: 'Gunung & Alam',
            caption: 'Air segar pegunungan menyejukkan hati penjelajah.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-nduy-6',
            title: 'Pusat Kota Lama',
            location: 'Semarang',
            date: '28 Sep 2026',
            likesCount: 79,
            imagePath: 'assets/images/kotatuasemarang.jpg',
            categoryTag: 'Wisata Budaya',
            caption: 'Gedung tua bergaya Eropa di sore hari yang syahdu.',
          ),
        ],
      ),
      'rudy': const FeedOtherUserProfile(
        id: 'rudy',
        name: 'Rudy Petualang',
        handle: '@magelangexplore',
        level: 'Lvl 15',
        levelTitle: 'Level 15 Trail Master',
        rankBadge: 'Master Ekspedisi',
        bio: 'Explorer Magelang & Jawa Tengah. Spesialis rute tersembunyi candi, air terjun, dan pegunungan.',
        avatarPath: 'assets/images/feeds/avatar_rudy.png',
        coverPath: 'assets/images/backgrounduser.png',
        destinationsCount: 52,
        followersCount: 3890,
        followingCount: 410,
        distanceKm: 1840.5,
        photos: [
          FeedOtherUserPhoto(
            id: 'ph-rudy-1',
            title: 'Mandala Agung Borobudur',
            location: 'Magelang, Jawa Tengah',
            date: '23 Okt 2026',
            likesCount: 310,
            imagePath: 'assets/images/destination_borobudur.png',
            categoryTag: 'Wisata Budaya',
            caption: 'Keheningan pagi di candi termegah dunia.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rudy-2',
            title: 'Hulu Curug Lawe',
            location: 'Ungaran, Jawa Tengah',
            date: '19 Okt 2026',
            likesCount: 180,
            imagePath: 'assets/images/curuglawe.jpg',
            categoryTag: 'Gunung & Alam',
            caption:
                'Titik temu aliran air pegunungan yang masih sangat alami.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rudy-3',
            title: 'Danau Toba View',
            location: 'Sumatera Utara',
            date: '15 Okt 2026',
            likesCount: 225,
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Bentang alam kaldera vulkanik terluas di Asia Tenggara.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rudy-4',
            title: 'Api Biru Ijen',
            location: 'Banyuwangi',
            date: '11 Okt 2026',
            likesCount: 195,
            imagePath: 'assets/images/destination_kawah_ijen.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Fenomena langka alam dunia di lereng Gunung Ijen.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rudy-5',
            title: 'Sudut Kota Tua',
            location: 'Semarang',
            date: '07 Okt 2026',
            likesCount: 140,
            imagePath: 'assets/images/kotatuasemarang.jpg',
            categoryTag: 'Wisata Budaya',
            caption: 'Koleksi bangunan cagar budaya bernilai sejarah tinggi.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-rudy-6',
            title: 'Karang Pantai Pink',
            location: 'Labuan Bajo',
            date: '02 Okt 2026',
            likesCount: 280,
            imagePath: 'assets/images/feeds/destination_pantai_pink.png',
            categoryTag: 'Bahari',
            caption: 'Formasi karang tepi pantai berpasir merah muda.',
          ),
        ],
      ),
      'farel': const FeedOtherUserProfile(
        id: 'farel',
        name: 'Farel',
        handle: '@fareladitya',
        level: 'Lvl 8',
        levelTitle: 'Level 8 Explorer',
        rankBadge: 'Penjelajah Alam',
        bio: 'Menikmati setiap langkah perjalanan dan berbagi keindahan alam Nusantara lewat bidikan kamera.',
        avatarPath: 'assets/images/feeds/avatar_farel.png',
        coverPath: 'assets/images/backgrounduser.png',
        destinationsCount: 16,
        followersCount: 760,
        followingCount: 190,
        distanceKm: 430.0,
        photos: [
          FeedOtherUserPhoto(
            id: 'ph-farel-1',
            title: 'Pantai Pink Indah',
            location: 'Labuan Bajo, NTT',
            date: '22 Okt 2026',
            likesCount: 135,
            imagePath: 'assets/images/feeds/destination_pantai_pink.png',
            categoryTag: 'Bahari',
            caption: 'Petualangan bahari seru di gugusan pulau Komodo.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-farel-2',
            title: 'Danau Toba Eksotis',
            location: 'Sumatera Utara',
            date: '18 Okt 2026',
            likesCount: 110,
            imagePath: 'assets/images/feeds/feed_danau_toba.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Danau vulkanik legendaris dengan pesona magis.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-farel-3',
            title: 'Stupa Borobudur',
            location: 'Magelang',
            date: '14 Okt 2026',
            likesCount: 125,
            imagePath: 'assets/images/destination_borobudur.png',
            categoryTag: 'Wisata Budaya',
            caption: 'Kekayaan budaya nusantara yang mendunia.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-farel-4',
            title: 'Kawah Ijen Misterius',
            location: 'Banyuwangi',
            date: '09 Okt 2026',
            likesCount: 145,
            imagePath: 'assets/images/destination_kawah_ijen.png',
            categoryTag: 'Gunung & Alam',
            caption: 'Danau kawah toska dengan latar belerang alami.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-farel-5',
            title: 'Jalur Curug Lawe',
            location: 'Ungaran',
            date: '04 Okt 2026',
            likesCount: 72,
            imagePath: 'assets/images/curuglawe.jpg',
            categoryTag: 'Gunung & Alam',
            caption: 'Trekking sejuk di sela rerimbunan pepohonan hutan rimba.',
          ),
          FeedOtherUserPhoto(
            id: 'ph-farel-6',
            title: 'Gereja Blenduk Sore',
            location: 'Semarang',
            date: '29 Sep 2026',
            likesCount: 98,
            imagePath: 'assets/images/kotatuasemarang.jpg',
            categoryTag: 'Wisata Budaya',
            caption: 'Ikon wisata sejarah kota lumpia yang selalu memesona.',
          ),
        ],
      ),
    };

    if (profiles.containsKey(id)) {
      return profiles[id];
    }

    final user = getUsers().cast<FeedUser?>().firstWhere(
      (u) => u?.id == id,
      orElse: () => null,
    );
    if (user == null) return null;

    return FeedOtherUserProfile(
      id: user.id,
      name: user.name,
      handle: user.handle,
      level: user.level,
      levelTitle: '${user.level} Penjelajah',
      rankBadge: 'Penjelajah Viaja',
      bio: 'Penjelajah aktif di Viaja! Berbagi momen seru perjalanan dan eksplorasi destinasi eksotis Indonesia.',
      avatarPath: user.avatarPath,
      coverPath: 'assets/images/backgrounduser.png',
      destinationsCount: 20,
      followersCount: 1200,
      followingCount: 250,
      distanceKm: 650.0,
      photos: const [
        FeedOtherUserPhoto(
          id: 'ph-def-1',
          title: 'Danau Toba',
          location: 'Sumatera Utara',
          date: '20 Okt 2026',
          likesCount: 120,
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
          categoryTag: 'Gunung & Alam',
          caption: 'Pemandangan alam luar biasa di Danau Toba.',
        ),
        FeedOtherUserPhoto(
          id: 'ph-def-2',
          title: 'Candi Borobudur',
          location: 'Magelang',
          date: '16 Okt 2026',
          likesCount: 140,
          imagePath: 'assets/images/destination_borobudur.png',
          categoryTag: 'Wisata Budaya',
          caption: 'Keindahan seni arsitektur candi warisan dunia.',
        ),
        FeedOtherUserPhoto(
          id: 'ph-def-3',
          title: 'Pantai Pink',
          location: 'Labuan Bajo',
          date: '12 Okt 2026',
          likesCount: 160,
          imagePath: 'assets/images/feeds/destination_pantai_pink.png',
          categoryTag: 'Bahari',
          caption: 'Eksotika pantai berpasir merah muda di timur Nusantara.',
        ),
        FeedOtherUserPhoto(
          id: 'ph-def-4',
          title: 'Kawah Ijen',
          location: 'Banyuwangi',
          date: '08 Okt 2026',
          likesCount: 110,
          imagePath: 'assets/images/destination_kawah_ijen.png',
          categoryTag: 'Gunung & Alam',
          caption: 'Keindahan kawah belerang dan danau asam alami.',
        ),
        FeedOtherUserPhoto(
          id: 'ph-def-5',
          title: 'Curug Lawe',
          location: 'Ungaran',
          date: '04 Okt 2026',
          likesCount: 75,
          imagePath: 'assets/images/curuglawe.jpg',
          categoryTag: 'Gunung & Alam',
          caption: 'Air terjun sejuk di pedalaman pegunungan.',
        ),
        FeedOtherUserPhoto(
          id: 'ph-def-6',
          title: 'Kota Lama',
          location: 'Semarang',
          date: '01 Okt 2026',
          likesCount: 95,
          imagePath: 'assets/images/kotatuasemarang.jpg',
          categoryTag: 'Wisata Budaya',
          caption: 'Jejak sejarah tempo dulu di kawasan cagar budaya.',
        ),
      ],
    );
  }
}
