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
}

class MockFeedsRepository implements FeedsRepository {
  const MockFeedsRepository();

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
          timeAgo: '2 jam yang lalu',
          completedMission: CompletedMission(
            name: 'Misi Danau Toba',
            xp: 150,
          ),
        ),
        FeedPost(
          id: 'danau-toba-bahrul',
          authorId: 'bahrul',
          author: 'Bahrul Explorer',
          handle: '@bahrululum',
          location: 'Danau Toba, Sumatera Utara',
          level: 'Lvl 12',
          avatarPath: 'assets/images/feeds/avatar_bahrul.png',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
          title: 'Danau Toba',
          caption: 'Eksplorasi Danau Toba bersama teman-teman! 🏞️',
          hashtags: ['#DanauToba', '#SumateraUtara', '#ViajaMisi'],
          likesCount: 1850,
          commentsCount: 2,
          timeAgo: '3 jam yang lalu',
          completedMission: CompletedMission(
            name: 'Misi Danau Toba',
            xp: 150,
          ),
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
            text: 'Keren fotonya Rul, anginnya kenceng ga di sana?',
            level: 'Lvl 9',
          ),
          FeedComment(
            id: 'c-bahrul-2',
            authorId: 'bahrul',
            author: 'Bahrul Explorer',
            avatarPath: 'assets/images/feeds/avatar_bahrul.png',
            timeAgo: '30m lalu',
            text: 'Lumayan kenceng Nduy, tapi seru banget!',
            level: 'Lvl 12',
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
}
