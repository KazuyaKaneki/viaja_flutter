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

/// Feed data is empty until the server returns real records.
class EmptyFeedsRepository implements FeedsRepository {
  const EmptyFeedsRepository();

  @override
  FeedPost createLocalPost(FeedPostDraft draft) =>
      buildFeedPostFromDraft(draft);

  @override
  List<FeedUser> getUsers() => const [];

  @override
  List<FeedPost> getPosts() => const [];

  @override
  List<FeedStory> getStories() => const [];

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
FeedsRepository defaultFeedsRepository() => const EmptyFeedsRepository();

class MockFeedsRepository extends EmptyFeedsRepository {
  const MockFeedsRepository();
}
