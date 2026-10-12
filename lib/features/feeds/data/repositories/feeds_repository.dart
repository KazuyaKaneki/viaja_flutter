import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';

class FeedsRepository {
  const FeedsRepository();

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
          caption: 'Menjelajahi keindahan Danau Toba yang menakjubkan! 🌄',
          hashtags: ['#DanauToba', '#SumateraUtara', '#ViajaQuest'],
          likesCount: 2400,
          commentsCount: 18,
          timeAgo: '2 jam yang lalu',
          questLabel: 'Quest Completed +150 XP',
        ),
        FeedPost(
          id: 'danau-toba-bahrul',
          authorId: 'bahrul',
          author: 'Bahrul Explorer',
          handle: '@masalbi',
          location: 'Danau Toba, Sumatera Utara',
          level: 'Lvl 12',
          avatarPath: 'assets/images/feeds/avatar_bahrul.png',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
          title: 'Danau Toba',
          caption: 'Menjelajahi keindahan Danau Toba yang menakjubkan! 🌄',
          hashtags: ['#DanauToba', '#SumateraUtara', '#ViajaQuest'],
          likesCount: 2400,
          commentsCount: 18,
          timeAgo: '2 jam yang lalu',
          questLabel: 'Quest Completed +150 XP',
        ),
      ];

  List<FeedStory> getStories() => const [
        FeedStory(
          id: 'your-story',
          name: 'Your Story',
          avatarPath: 'assets/images/feeds/avatar_user.png',
          caption: 'Perjalanan hari ini',
          handle: '@kamu',
          level: 'Lvl 5',
          location: 'Lokasi kamu',
          timeAgo: '1j',
          imagePath: 'assets/images/feeds/story_background.png',
        ),
        FeedStory(
          id: 'bahrul',
          name: 'Bahrul',
          avatarPath: 'assets/images/feeds/avatar_bahrul.png',
          caption: 'Menikmati perjalanan 🌅 #LabouanBajo #ViajaQuest',
          handle: '@bahrululum',
          level: 'Lvl 12',
          location: 'Pantai Pink, Labuan Bajo',
          timeAgo: '3j',
          imagePath: 'assets/images/feeds/story_background.png',
        ),
        FeedStory(
          id: 'nduy',
          name: 'Nduy',
          avatarPath: 'assets/images/feeds/avatar_nduy.png',
          caption: 'Pemandangan hari ini 📸 #DanauToba',
          handle: '@nduytravel',
          level: 'Lvl 9',
          location: 'Danau Toba, Sumatera Utara',
          timeAgo: '5j',
          imagePath: 'assets/images/feeds/feed_danau_toba.png',
        ),
        FeedStory(
          id: 'rudy',
          name: 'Magelang',
          avatarPath: 'assets/images/feeds/avatar_rudy.png',
          caption: 'Cerita perjalanan seru nih! 🔥 #ViajaQuest',
          handle: '@magelangexplore',
          level: 'Lvl 8',
          location: 'Pantai Pink, Labuan Bajo',
          timeAgo: '3j',
          imagePath: 'assets/images/feeds/story_background.png',
        ),
        FeedStory(
          id: 'farel',
          name: 'Farel',
          avatarPath: 'assets/images/feeds/avatar_farel.png',
          caption: 'Jelajah bareng yuk! 🚀 #LabouanBajo #ViajaQuest',
          handle: '@fareladitya',
          level: 'Lvl 8',
          location: 'Pantai Komodo, NTT',
          timeAgo: '6j',
          imagePath: 'assets/images/feeds/destination_pantai_pink.png',
        ),
      ];

  List<String> getSearchHistory() => const [
        'Danau Toba',
        'Rakhuy Explorer',
        'Sumatera Utara',
      ];

  List<String> getPopularHashtags() => const [
        '#DanauToba',
        '#SumateraUtara',
        '#ViajaQuest',
      ];

  List<FeedTraveler> getRecommendedTravelers() => const [
        FeedTraveler(
          id: 'rakhuy',
          name: 'Rakhuy Explorer',
          handle: '@rakhayav',
          level: 'Lvl 12',
          avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
          isVerified: true,
        ),
        FeedTraveler(
          id: 'bahrul',
          name: 'Bahrul Explorer',
          handle: '@masalbi',
          level: 'Lvl 12',
          avatarPath: 'assets/images/feeds/avatar_bahrul.png',
          isVerified: true,
        ),
      ];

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

  Map<String, List<FeedComment>> getInitialComments() => const {
        'danau-toba-rakhuy': [
          FeedComment(
            author: 'Farel',
            avatarPath: 'assets/images/feeds/avatar_farel.png',
            timeAgo: '15m lalu',
            text: 'Keren banget view Danau Toba dari angle ini!\nQuest nya susah ga bro?',
            level: 'Lvl 8',
          ),
          FeedComment(
            author: 'Rudy Petualang',
            avatarPath: 'assets/images/feeds/avatar_rudy.png',
            timeAgo: '42m lalu',
            text: 'Mantap +150 XP nya! Gua minggu depan rencana mau ambil quest Danau Toba juga nih\n🚀',
            level: 'Lvl 15',
          ),
          FeedComment(
            author: 'Rakhuy Explorer',
            avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
            timeAgo: '10m lalu',
            text: '@David_H Gas bro! Coba check-in pagi pas sunrise, keren parah viewnya!',
            isOwner: true,
          ),
        ],
        'danau-toba-bahrul': [
          FeedComment(
            author: 'Farel',
            avatarPath: 'assets/images/feeds/avatar_farel.png',
            timeAgo: '15m lalu',
            text: 'Keren banget view Danau Toba dari angle ini!\nQuest nya susah ga bro?',
            level: 'Lvl 8',
          ),
          FeedComment(
            author: 'Rudy Petualang',
            avatarPath: 'assets/images/feeds/avatar_rudy.png',
            timeAgo: '42m lalu',
            text: 'Mantap +150 XP nya! Gua minggu depan rencana mau ambil quest Danau Toba juga nih\n🚀',
            level: 'Lvl 15',
          ),
          FeedComment(
            author: 'Rakhuy Explorer',
            avatarPath: 'assets/images/feeds/avatar_rakhuy_explorer.png',
            timeAgo: '10m lalu',
            text: '@David_H Gas bro! Coba check-in pagi pas sunrise, keren parah viewnya!',
            isOwner: true,
          ),
        ],
      };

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
