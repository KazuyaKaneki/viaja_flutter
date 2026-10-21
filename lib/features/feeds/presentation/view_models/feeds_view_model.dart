import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

final feedsRepositoryProvider = Provider<FeedsRepository>(
  (ref) => const MockFeedsRepository(),
);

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
  final Set<String> bookmarkedDestinationIds;
  final Set<String> blockedUserIds;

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
    this.bookmarkedDestinationIds = const {},
    this.blockedUserIds = const {},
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
    Set<String>? bookmarkedDestinationIds,
    Set<String>? blockedUserIds,
  }) {
    return FeedsState(
      users: users ?? this.users,
      posts: posts ?? this.posts,
      stories: stories ?? this.stories,
      searchHistory: searchHistory ?? this.searchHistory,
      popularHashtags: popularHashtags ?? this.popularHashtags,
      recommendedTravelers: recommendedTravelers ?? this.recommendedTravelers,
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
      bookmarkedDestinationIds:
          bookmarkedDestinationIds ?? this.bookmarkedDestinationIds,
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
    );
  }

  List<FeedStory> get sortedStories {
    if (stories.isEmpty) return const [];
    final yourStory = stories
        .where((s) => s.userId == 'kamu' || s.id == 'your-story')
        .toList();
    final otherStories = stories
        .where((s) => s.userId != 'kamu' && s.id != 'your-story')
        .toList();
    final unviewed = otherStories
        .where((s) => !viewedStoryUserIds.contains(s.userId))
        .toList();
    final viewed = otherStories
        .where((s) => viewedStoryUserIds.contains(s.userId))
        .toList();
    return [...yourStory, ...unviewed, ...viewed];
  }
}

class FeedsViewModel extends Notifier<FeedsState> {
  late FeedsRepository _repository;

  List<FeedStory> get sortedStories => state.sortedStories;

  List<FeedPost> get visiblePosts => state.followingOnly
      ? state.posts
            .where(
              (post) =>
                  state.followedTravelerIds.contains(post.authorId) &&
                  !state.blockedUserIds.contains(post.authorId),
            )
            .toList()
      : state.posts
            .where((post) => !state.blockedUserIds.contains(post.authorId))
            .toList();

  @override
  FeedsState build() {
    _repository = ref.watch(feedsRepositoryProvider);
    final profileState = ref.watch(profileViewModelProvider);
    final userProfile = profileState.userProfile;

    ref.listen<ProfileState>(profileViewModelProvider, (previous, next) {
      if (previous?.userProfile.avatarPath != next.userProfile.avatarPath ||
          previous?.userProfile.name != next.userProfile.name ||
          previous?.userProfile.username != next.userProfile.username) {
        _syncUserProfile(next.userProfile);
      }
    });

    final baseUsers = _repository.getUsers().map((u) {
      if (u.id == 'kamu') {
        return u.copyWith(
          name: userProfile.name,
          handle: '@${userProfile.username}',
          avatarPath: userProfile.avatarPath,
        );
      }
      return u;
    }).toList();

    final baseStories = _repository.getStories().map((s) {
      if (s.userId == 'kamu' || s.id == 'your-story') {
        return s.copyWith(
          name: 'Your Story',
          handle: '@${userProfile.username}',
          avatarPath: userProfile.avatarPath,
        );
      }
      return s;
    }).toList();

    final basePosts = _repository.getPosts().map((p) {
      if (p.authorId == 'kamu') {
        return p.copyWith(
          author: userProfile.name,
          handle: '@${userProfile.username}',
          avatarPath: userProfile.avatarPath,
        );
      }
      return p;
    }).toList();

    return FeedsState(
      users: baseUsers,
      posts: basePosts,
      stories: baseStories,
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

  void _syncUserProfile(UserProfile profile) {
    final updatedUsers = state.users.map((u) {
      if (u.id == 'kamu') {
        return u.copyWith(
          name: profile.name,
          handle: '@${profile.username}',
          avatarPath: profile.avatarPath,
        );
      }
      return u;
    }).toList();

    final updatedStories = state.stories.map((s) {
      if (s.userId == 'kamu' || s.id == 'your-story') {
        return s.copyWith(
          avatarPath: profile.avatarPath,
          handle: '@${profile.username}',
        );
      }
      return s;
    }).toList();

    final updatedPosts = state.posts.map((p) {
      if (p.authorId == 'kamu') {
        return p.copyWith(
          author: profile.name,
          handle: '@${profile.username}',
          avatarPath: profile.avatarPath,
        );
      }
      return p;
    }).toList();

    final updatedComments = state.commentsByPost.map((postId, commentList) {
      final updatedList = commentList.map((c) {
        if (c.authorId == 'kamu') {
          return c.copyWith(
            author: profile.name,
            avatarPath: profile.avatarPath,
          );
        }
        return c;
      }).toList();
      return MapEntry(postId, updatedList);
    });

    state = state.copyWith(
      users: updatedUsers,
      stories: updatedStories,
      posts: updatedPosts,
      commentsByPost: updatedComments,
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
    final profile = ref.read(profileViewModelProvider).userProfile;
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
          avatarPath: profile.avatarPath,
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

  void deleteStoryItem(String storyId, String itemId) {
    final updatedStories = state.stories.map((story) {
      if (story.id == storyId || story.userId == storyId) {
        final updatedItems = story.items
            .where((it) => it.id != itemId)
            .toList();
        return FeedStory(
          id: story.id,
          userId: story.userId,
          name: story.name,
          avatarPath: story.avatarPath,
          handle: story.handle,
          level: story.level,
          items: updatedItems,
        );
      }
      return story;
    }).toList();
    state = state.copyWith(stories: updatedStories);
  }

  FeedPost addPost({
    String imagePath = '',
    required String caption,
    required String location,
    List<String> images = const [],
    List<String> hashtags = const [],
    CompletedMission? completedMission,
    FeedBadgeAttachment? badge,
    bool awardXp = true,
  }) {
    final profile = ref.read(profileViewModelProvider).userProfile;
    final newPost = _repository.createLocalPost(
      FeedPostDraft(
        authorName: profile.name,
        handle: '@${profile.username}',
        avatarPath: profile.avatarPath,
        level: 'Lv.${profile.level}',
        location: location,
        caption: caption,
        imagePath: imagePath,
        images: images,
        hashtags: hashtags,
        completedMission: completedMission,
        badge: badge,
      ),
    );
    state = state.copyWith(posts: [newPost, ...state.posts]);
    if (awardXp) {
      ref.read(userProgressProvider.notifier).addXp(150);
    }
    return newPost;
  }

  void deletePost(String postId) {
    final updatedPosts = state.posts.where((p) => p.id != postId).toList();
    final updatedLiked = {...state.likedPostIds}..remove(postId);
    final updatedSaved = {...state.savedPostIds}..remove(postId);
    final updatedComments = Map<String, List<FeedComment>>.from(
      state.commentsByPost,
    )..remove(postId);
    state = state.copyWith(
      posts: updatedPosts,
      likedPostIds: updatedLiked,
      savedPostIds: updatedSaved,
      commentsByPost: updatedComments,
    );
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
      searchHistory: state.searchHistory
          .where((item) => item != value)
          .toList(),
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
          likesCount: isCurrentlyLiked
              ? post.likesCount - 1
              : post.likesCount + 1,
        );
      }
      return post;
    }).toList();

    state = state.copyWith(likedPostIds: liked, posts: updatedPosts);
  }

  void toggleSaved(String postId) {
    final saved = {...state.savedPostIds};
    if (!saved.add(postId)) saved.remove(postId);
    state = state.copyWith(savedPostIds: saved);
  }

  void toggleSave(String postId) => toggleSaved(postId);

  void toggleFollow(String travelerId) {
    final followed = {...state.followedTravelerIds};
    if (!followed.add(travelerId)) followed.remove(travelerId);
    state = state.copyWith(followedTravelerIds: followed);
  }

  void addComment(String postId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userProgress = ref.read(userProgressProvider);
    final profile = ref.read(profileViewModelProvider).userProfile;
    final comment = FeedComment(
      id: 'c-user-${DateTime.now().microsecondsSinceEpoch}',
      authorId: 'kamu',
      author: profile.name,
      avatarPath: profile.avatarPath,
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

    state = state.copyWith(commentsByPost: comments, posts: updatedPosts);
  }

  void toggleShareTarget(String targetId) {
    final selected = {...state.selectedShareTargetIds};
    if (!selected.add(targetId)) selected.remove(targetId);
    state = state.copyWith(selectedShareTargetIds: selected);
  }

  void clearShareTargets() {
    state = state.copyWith(selectedShareTargetIds: const {});
  }

  void incrementShareCount(String postId) {
    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(sharesCount: post.sharesCount + 1);
      }
      return post;
    }).toList();
    state = state.copyWith(posts: updatedPosts);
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

  List<FeedPost> searchPosts(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    final cleanTag = normalized.startsWith('#')
        ? normalized.substring(1)
        : normalized;
    return state.posts.where((post) {
      final matchCaption =
          post.caption.toLowerCase().contains(normalized) ||
          post.caption.toLowerCase().contains(cleanTag);
      final matchLocation =
          post.location.toLowerCase().contains(normalized) ||
          post.location.toLowerCase().contains(cleanTag);
      final matchAuthor = post.author.toLowerCase().contains(normalized);
      final matchHandle = post.handle.toLowerCase().contains(normalized);
      final matchTitle = post.title.toLowerCase().contains(normalized);
      final matchHashtag = post.hashtags.any((h) {
        final lower = h.toLowerCase();
        final raw = lower.startsWith('#') ? lower.substring(1) : lower;
        return lower.contains(normalized) || raw.contains(cleanTag);
      });
      return matchCaption ||
          matchLocation ||
          matchAuthor ||
          matchHandle ||
          matchTitle ||
          matchHashtag;
    }).toList();
  }

  void deleteComment(String postId, String commentId) {
    final comments = Map<String, List<FeedComment>>.from(state.commentsByPost);
    final postComments = comments[postId];
    if (postComments != null) {
      comments[postId] = postComments.where((c) => c.id != commentId).toList();
    }
    final updatedPosts = state.posts.map((post) {
      if (post.id == postId && post.commentsCount > 0) {
        return post.copyWith(commentsCount: post.commentsCount - 1);
      }
      return post;
    }).toList();
    state = state.copyWith(commentsByPost: comments, posts: updatedPosts);
  }

  void markAllNotificationsAsRead() {
    final updated = state.notifications
        .map((n) => n.copyWith(isUnread: false))
        .toList();
    state = state.copyWith(notifications: updated);
  }

  void markNotificationAsRead(String notificationId) {
    final updated = state.notifications.map((n) {
      if (n.id == notificationId) {
        return n.copyWith(isUnread: false);
      }
      return n;
    }).toList();
    state = state.copyWith(notifications: updated);
  }

  void blockUser(String userId) {
    state = state.copyWith(
      blockedUserIds: {...state.blockedUserIds, userId},
      followedTravelerIds: {...state.followedTravelerIds}..remove(userId),
    );
  }

  void unblockUser(String userId) {
    final updated = {...state.blockedUserIds}..remove(userId);
    state = state.copyWith(blockedUserIds: updated);
  }

  void toggleBookmarkDestination(String destinationId) {
    final bookmarked = {...state.bookmarkedDestinationIds};
    if (!bookmarked.add(destinationId)) bookmarked.remove(destinationId);
    state = state.copyWith(bookmarkedDestinationIds: bookmarked);
  }
}

final feedsViewModelProvider = NotifierProvider<FeedsViewModel, FeedsState>(
  FeedsViewModel.new,
);
