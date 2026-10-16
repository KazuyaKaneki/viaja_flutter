import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

final feedsRepositoryProvider =
    Provider<FeedsRepository>((ref) => const MockFeedsRepository());

class FeedsState {
  final List<FeedUser> users;
  final List<FeedPost> posts;
  final List<FeedStory> stories;
  final List<String> searchHistory;
  final List<String> popularHashtags;
  final List<FeedTraveler> recommendedTravelers;
  final List<FeedDestination> popularDestinations;
  final List<FeedNotification> notifications;
  final Map<String, List<FeedComment>> commentsByPost;
  final String searchQuery;
  final bool followingOnly;
  final Set<String> likedPostIds;
  final Set<String> savedPostIds;
  final Set<String> followedTravelerIds;
  final Set<String> selectedShareTargetIds;
  final Set<String> viewedStoryUserIds;

  const FeedsState({
    this.users = const [],
    this.posts = const [],
    this.stories = const [],
    this.searchHistory = const [],
    this.popularHashtags = const [],
    this.recommendedTravelers = const [],
    this.popularDestinations = const [],
    this.notifications = const [],
    this.commentsByPost = const {},
    this.searchQuery = '',
    this.followingOnly = false,
    this.likedPostIds = const {},
    this.savedPostIds = const {},
    this.followedTravelerIds = const {},
    this.selectedShareTargetIds = const {},
    this.viewedStoryUserIds = const {},
  });

  FeedsState copyWith({
    List<FeedUser>? users,
    List<FeedPost>? posts,
    List<FeedStory>? stories,
    List<String>? searchHistory,
    List<String>? popularHashtags,
    List<FeedTraveler>? recommendedTravelers,
    List<FeedDestination>? popularDestinations,
    List<FeedNotification>? notifications,
    Map<String, List<FeedComment>>? commentsByPost,
    String? searchQuery,
    bool? followingOnly,
    Set<String>? likedPostIds,
    Set<String>? savedPostIds,
    Set<String>? followedTravelerIds,
    Set<String>? selectedShareTargetIds,
    Set<String>? viewedStoryUserIds,
  }) {
    return FeedsState(
      users: users ?? this.users,
      posts: posts ?? this.posts,
      stories: stories ?? this.stories,
      searchHistory: searchHistory ?? this.searchHistory,
      popularHashtags: popularHashtags ?? this.popularHashtags,
      recommendedTravelers:
          recommendedTravelers ?? this.recommendedTravelers,
      popularDestinations: popularDestinations ?? this.popularDestinations,
      notifications: notifications ?? this.notifications,
      commentsByPost: commentsByPost ?? this.commentsByPost,
      searchQuery: searchQuery ?? this.searchQuery,
      followingOnly: followingOnly ?? this.followingOnly,
      likedPostIds: likedPostIds ?? this.likedPostIds,
      savedPostIds: savedPostIds ?? this.savedPostIds,
      followedTravelerIds: followedTravelerIds ?? this.followedTravelerIds,
      selectedShareTargetIds:
          selectedShareTargetIds ?? this.selectedShareTargetIds,
      viewedStoryUserIds: viewedStoryUserIds ?? this.viewedStoryUserIds,
    );
  }
}

class FeedsViewModel extends Notifier<FeedsState> {
  late FeedsRepository _repository;

  List<FeedPost> get visiblePosts => state.followingOnly
      ? state.posts
            .where((post) => state.followedTravelerIds.contains(post.authorId))
            .toList()
      : state.posts;

  @override
  FeedsState build() {
    _repository = ref.watch(feedsRepositoryProvider);
    return FeedsState(
      users: _repository.getUsers(),
      posts: _repository.getPosts(),
      stories: _repository.getStories(),
      searchHistory: _repository.getSearchHistory(),
      popularHashtags: _repository.getPopularHashtags(),
      recommendedTravelers: _repository.getRecommendedTravelers(),
      popularDestinations: _repository.getPopularDestinations(),
      commentsByPost: _repository.getInitialComments(),
      notifications: _repository.getNotifications(),
      followingOnly: false,
      followedTravelerIds: const {'rakhuy'},
      viewedStoryUserIds: const {},
    );
  }

  void setFollowingOnly(bool value) {
    state = state.copyWith(followingOnly: value);
  }

  void setTab({required bool followingOnly}) {
    setFollowingOnly(followingOnly);
  }

  void markStoryAsViewed(String userId) {
    if (state.viewedStoryUserIds.contains(userId)) return;
    state = state.copyWith(
      viewedStoryUserIds: {...state.viewedStoryUserIds, userId},
    );
  }

  void addStory({
    required String imagePath,
    required String caption,
    String location = 'Labuan Bajo',
    bool isVideo = false,
    int videoDurationSeconds = 15,
  }) {
    final newItem = FeedStoryItem(
      id: 's-kamu-${DateTime.now().microsecondsSinceEpoch}',
      imagePath: imagePath,
      caption: caption,
      location: location,
      timeAgo: 'Baru saja',
      isVideo: isVideo,
      videoDurationSeconds: videoDurationSeconds,
    );

    final updatedStories = state.stories.map((story) {
      if (story.userId == 'kamu' || story.id == 'your-story') {
        return FeedStory(
          id: story.id,
          userId: story.userId,
          name: story.name,
          avatarPath: story.avatarPath,
          handle: story.handle,
          level: story.level,
          items: [newItem, ...story.items],
        );
      }
      return story;
    }).toList();

    ref.read(userProgressProvider.notifier).addXp(50);
    state = state.copyWith(stories: updatedStories);
  }

  void addPost({
    required String imagePath,
    required String caption,
    required String location,
    List<String> images = const [],
    List<String> hashtags = const [],
    CompletedMission? completedMission,
  }) {
    final effectiveImages = images.isNotEmpty ? images : [imagePath];
    final newPost = FeedPost(
      id: 'post-kamu-${DateTime.now().microsecondsSinceEpoch}',
      authorId: 'kamu',
      author: 'ArkansasPP',
      handle: '@arkansaspp',
      location: location,
      level: 'Lv.14',
      avatarPath: 'assets/images/feeds/avatar_user.png',
      imagePath: imagePath,
      images: effectiveImages,
      title: location,
      caption: caption,
      hashtags: hashtags,
      likesCount: 0,
      commentsCount: 0,
      timeAgo: 'Baru saja',
      completedMission: completedMission,
    );
    state = state.copyWith(posts: [newPost, ...state.posts]);
    ref.read(userProgressProvider.notifier).addXp(150);
  }

  FeedOtherUserProfile? getTravelerProfile(String id) {
    return _repository.getTravelerProfile(id);
  }

  void setSearchQuery(String value) {
    state = state.copyWith(searchQuery: value);
  }

  void clearSearchQuery() {
    state = state.copyWith(searchQuery: '');
  }

  void addSearchHistory(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    final history = state.searchHistory
        .where((item) => item.toLowerCase() != query.toLowerCase())
        .toList();
    state = state.copyWith(searchHistory: [query, ...history].take(6).toList());
  }

  void removeSearchHistory(String value) {
    state = state.copyWith(
      searchHistory:
          state.searchHistory.where((item) => item != value).toList(),
    );
  }

  void clearSearchHistory() {
    state = state.copyWith(searchHistory: const []);
  }

  void toggleLike(String postId) {
    final liked = {...state.likedPostIds};
    final isCurrentlyLiked = liked.contains(postId);
    if (isCurrentlyLiked) {
      liked.remove(postId);
    } else {
      liked.add(postId);
    }

    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(
          likesCount: isCurrentlyLiked ? post.likesCount - 1 : post.likesCount + 1,
        );
      }
      return post;
    }).toList();

    state = state.copyWith(
      likedPostIds: liked,
      posts: updatedPosts,
    );
  }

  void toggleSaved(String postId) {
    final saved = {...state.savedPostIds};
    if (!saved.add(postId)) saved.remove(postId);
    state = state.copyWith(savedPostIds: saved);
  }

  void toggleFollow(String travelerId) {
    final followed = {...state.followedTravelerIds};
    if (!followed.add(travelerId)) followed.remove(travelerId);
    state = state.copyWith(followedTravelerIds: followed);
  }

  void addComment(String postId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userProgress = ref.read(userProgressProvider);
    final comment = FeedComment(
      id: 'c-user-${DateTime.now().microsecondsSinceEpoch}',
      authorId: 'kamu',
      author: 'Kamu',
      avatarPath: 'assets/images/feeds/avatar_user.png',
      timeAgo: 'Baru saja',
      text: trimmed,
      level: 'Lvl ${userProgress.level}',
    );

    final comments = Map<String, List<FeedComment>>.from(state.commentsByPost);
    comments[postId] = [comment, ...?comments[postId]];

    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(commentsCount: post.commentsCount + 1);
      }
      return post;
    }).toList();

    state = state.copyWith(
      commentsByPost: comments,
      posts: updatedPosts,
    );
  }

  void toggleShareTarget(String targetId) {
    final selected = {...state.selectedShareTargetIds};
    if (!selected.add(targetId)) selected.remove(targetId);
    state = state.copyWith(selectedShareTargetIds: selected);
  }

  void clearShareTargets() {
    state = state.copyWith(selectedShareTargetIds: const {});
  }

  List<FeedDestination> searchDestinations(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return state.popularDestinations;
    return state.popularDestinations.where((destination) {
      return '${destination.name} ${destination.location}'
          .toLowerCase()
          .contains(normalizedQuery);
    }).toList();
  }
}

final feedsViewModelProvider =
    NotifierProvider<FeedsViewModel, FeedsState>(FeedsViewModel.new);
