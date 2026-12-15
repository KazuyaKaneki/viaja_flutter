import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';

import 'dart:async';

import 'package:viaja_app/features/profile/presentation/view_models/account_sync_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/providers/feed_destinations_provider.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

final feedsRepositoryProvider = Provider<FeedsRepository>(
  (ref) => defaultFeedsRepository(),
);

/// Outcome of publishing a post or story.
class FeedPublishResult {
  final bool isSuccess;
  final bool isOnline;
  final int xpGained;
  final String? error;

  const FeedPublishResult.online(this.xpGained)
    : isSuccess = true,
      isOnline = true,
      error = null;

  const FeedPublishResult.offline()
    : isSuccess = true,
      isOnline = false,
      xpGained = 0,
      error = null;

  const FeedPublishResult.failure(String this.error)
    : isSuccess = false,
      isOnline = true,
      xpGained = 0;

  /// Message for the success dialog, with the XP the server gave.
  String xpMessage({required String limitNote}) {
    if (!isOnline) return 'Tersimpan di perangkat. XP diberikan saat online.';
    if (xpGained > 0) return 'Kamu mendapatkan +$xpGained XP!';
    return limitNote;
  }
}

class FeedsState {
  final List<FeedUser> users;
  final List<FeedPost> posts;
  final List<FeedStory> stories;
  final List<String> searchHistory;
  final List<String> popularHashtags;
  final List<FeedTraveler> recommendedTravelers;
  final List<FeedNotification> notifications;
  final Map<String, List<FeedComment>> commentsByPost;
  final String searchQuery;
  final bool followingOnly;
  final Set<String> likedPostIds;
  final Set<String> savedPostIds;
  final Set<String> followedTravelerIds;
  final Set<String> selectedShareTargetIds;
  final Set<String> viewedStoryUserIds;
  final Set<String> blockedUserIds;

  /// Signed in: posts of followed travelers from the server (Following tab);
  /// null until loaded, then the tab no longer filters [posts].
  final List<FeedPost>? followingPosts;

  /// Signed in: server results for [serverSearchQuery], merged with the
  /// local search results.
  final String serverSearchQuery;
  final List<FeedPost> serverSearchPosts;
  final List<FeedTraveler> serverSearchTravelers;

  /// Signed in: posts of other travelers loaded for their profile page.
  final Map<String, List<FeedPost>> authorPosts;

  /// Per-source fetch error messages (kept independent so failing stories
  /// do not clear posts and vice versa).
  final String? postsError;
  final String? followingPostsError;
  final String? storiesError;
  final bool hasMorePosts;
  final bool isLoadingMorePosts;
  final int nextPostsPage;
  final bool hasMoreFollowingPosts;
  final bool isLoadingMoreFollowingPosts;
  final int nextFollowingPostsPage;

  const FeedsState({
    this.users = const [],
    this.posts = const [],
    this.stories = const [],
    this.searchHistory = const [],
    this.popularHashtags = const [],
    this.recommendedTravelers = const [],
    this.notifications = const [],
    this.commentsByPost = const {},
    this.searchQuery = '',
    this.followingOnly = false,
    this.likedPostIds = const {},
    this.savedPostIds = const {},
    this.followedTravelerIds = const {},
    this.selectedShareTargetIds = const {},
    this.viewedStoryUserIds = const {},
    this.blockedUserIds = const {},
    this.followingPosts,
    this.serverSearchQuery = '',
    this.serverSearchPosts = const [],
    this.serverSearchTravelers = const [],
    this.authorPosts = const {},
    this.postsError,
    this.followingPostsError,
    this.storiesError,
    this.hasMorePosts = false,
    this.isLoadingMorePosts = false,
    this.nextPostsPage = 2,
    this.hasMoreFollowingPosts = false,
    this.isLoadingMoreFollowingPosts = false,
    this.nextFollowingPostsPage = 2,
  });

  FeedsState copyWith({
    List<FeedUser>? users,
    List<FeedPost>? posts,
    List<FeedStory>? stories,
    List<String>? searchHistory,
    List<String>? popularHashtags,
    List<FeedTraveler>? recommendedTravelers,
    List<FeedNotification>? notifications,
    Map<String, List<FeedComment>>? commentsByPost,
    String? searchQuery,
    bool? followingOnly,
    Set<String>? likedPostIds,
    Set<String>? savedPostIds,
    Set<String>? followedTravelerIds,
    Set<String>? selectedShareTargetIds,
    Set<String>? viewedStoryUserIds,
    Set<String>? blockedUserIds,
    List<FeedPost>? followingPosts,
    bool clearFollowingPosts = false,
    String? serverSearchQuery,
    List<FeedPost>? serverSearchPosts,
    List<FeedTraveler>? serverSearchTravelers,
    Map<String, List<FeedPost>>? authorPosts,
    String? postsError,
    bool clearPostsError = false,
    String? followingPostsError,
    bool clearFollowingPostsError = false,
    String? storiesError,
    bool clearStoriesError = false,
    bool? hasMorePosts,
    bool? isLoadingMorePosts,
    int? nextPostsPage,
    bool? hasMoreFollowingPosts,
    bool? isLoadingMoreFollowingPosts,
    int? nextFollowingPostsPage,
  }) {
    return FeedsState(
      users: users ?? this.users,
      posts: posts ?? this.posts,
      stories: stories ?? this.stories,
      searchHistory: searchHistory ?? this.searchHistory,
      popularHashtags: popularHashtags ?? this.popularHashtags,
      recommendedTravelers: recommendedTravelers ?? this.recommendedTravelers,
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
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
      followingPosts: clearFollowingPosts
          ? null
          : (followingPosts ?? this.followingPosts),
      serverSearchQuery: serverSearchQuery ?? this.serverSearchQuery,
      serverSearchPosts: serverSearchPosts ?? this.serverSearchPosts,
      serverSearchTravelers:
          serverSearchTravelers ?? this.serverSearchTravelers,
      authorPosts: authorPosts ?? this.authorPosts,
      postsError: clearPostsError ? null : (postsError ?? this.postsError),
      followingPostsError: clearFollowingPostsError
          ? null
          : (followingPostsError ?? this.followingPostsError),
      storiesError: clearStoriesError
          ? null
          : (storiesError ?? this.storiesError),
      hasMorePosts: hasMorePosts ?? this.hasMorePosts,
      isLoadingMorePosts: isLoadingMorePosts ?? this.isLoadingMorePosts,
      nextPostsPage: nextPostsPage ?? this.nextPostsPage,
      hasMoreFollowingPosts:
          hasMoreFollowingPosts ?? this.hasMoreFollowingPosts,
      isLoadingMoreFollowingPosts:
          isLoadingMoreFollowingPosts ?? this.isLoadingMoreFollowingPosts,
      nextFollowingPostsPage:
          nextFollowingPostsPage ?? this.nextFollowingPostsPage,
    );
  }

  static bool _isAddStorySlot(FeedStory story) =>
      story.userId == 'kamu' || story.id == 'your-story';

  static List<FeedStory> filterActiveStories(
    List<FeedStory> stories, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final active = <FeedStory>[];
    for (final story in stories) {
      final items = story.items
          .where((item) => !item.isExpiredAt(currentTime))
          .toList();
      if (items.isEmpty && !_isAddStorySlot(story)) continue;
      active.add(
        items.length == story.items.length
            ? story
            : story.copyWith(items: items),
      );
    }
    return active;
  }

  List<FeedStory> get sortedStories {
    final activeStories = filterActiveStories(stories);
    if (activeStories.isEmpty) return const [];
    final yourStory = activeStories.where(_isAddStorySlot).toList();
    final otherStories = activeStories
        .where((s) => !_isAddStorySlot(s))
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

  List<FeedPost> get visiblePosts {
    bool notBlocked(FeedPost post) =>
        !state.blockedUserIds.contains(post.authorId);
    if (!state.followingOnly) return state.posts.where(notBlocked).toList();
    final serverFollowing = state.followingPosts;
    if (serverFollowing != null) {
      return serverFollowing.where(notBlocked).toList();
    }
    return state.posts
        .where(
          (post) =>
              state.followedTravelerIds.contains(post.authorId) &&
              notBlocked(post),
        )
        .toList();
  }

  UserSession? get _session => ref.read(sessionProvider).value;

  bool get _isOnline {
    final session = _session;
    return session != null && session.isLoggedIn && session.hasAccessToken;
  }

  FeedsRemoteRepository get _remote => ref.read(feedsRemoteRepositoryProvider);

  /// Server posts use numeric ids; sample posts do not exist on the server.
  static bool isServerPostId(String id) => int.tryParse(id) != null;

  /// Server travelers use numeric ids; sample travelers ('rakhuy', ...) are
  /// local only.
  static bool isServerUserId(String id) => int.tryParse(id) != null;

  /// Signed in with a token: follows, search and profiles use the server.
  bool get isOnline => _isOnline;

  Timer? _searchDebounce;

  /// Bumped whenever the query changes; an answer with an older number is
  /// stale and must not replace newer results.
  int _searchGeneration = 0;

  static const Duration searchDebounce = Duration(milliseconds: 350);

  @override
  FeedsState build() {
    _repository = ref.watch(feedsRepositoryProvider);
    ref.onDispose(() => _searchDebounce?.cancel());
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasOnline = previous?.value?.hasAccessToken ?? false;
      final isOnline = next.value?.hasAccessToken ?? false;
      if (previous?.value?.userId != next.value?.userId) {
        state = state.copyWith(
          viewedStoryUserIds: const {},
          clearFollowingPosts: true,
          followedTravelerIds: const {},
          hasMorePosts: false,
          hasMoreFollowingPosts: false,
          nextPostsPage: 1,
          nextFollowingPostsPage: 1,
          clearPostsError: true,
          clearFollowingPostsError: true,
          clearStoriesError: true,
        );
      }
      if (isOnline && !wasOnline) Future.microtask(refreshFromServer);
    });
    if (_isOnline) Future.microtask(refreshFromServer);
    // Read, not watch: follow list or count changes in the profile must not
    // reset the feed; name/avatar changes are synced by the listener below.
    final profileState = ref.read(profileViewModelProvider);
    final userProfile = profileState.userProfile;

    ref.listen<ProfileState>(profileViewModelProvider, (previous, next) {
      if (previous?.userProfile.avatarPath != next.userProfile.avatarPath ||
          previous?.userProfile.name != next.userProfile.name ||
          previous?.userProfile.username != next.userProfile.username) {
        _syncUserProfile(next.userProfile);
      }
      _mirrorProfileFollows(previous?.following, next.following);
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

    final baseStories = FeedsState.filterActiveStories(
      _repository.getStories().map((s) {
        if (s.userId == 'kamu' || s.id == 'your-story') {
          return s.copyWith(
            name: 'Ceritamu',
            handle: '@${userProfile.username}',
            avatarPath: userProfile.avatarPath,
          );
        }
        return s;
      }).toList(),
    );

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

    ref.listen<ServerNotificationFeed?>(serverNotificationsProvider, (
      previous,
      next,
    ) {
      final notifications = _serverNotifications(next, state.posts);
      if (notifications != null) {
        state = state.copyWith(notifications: notifications);
      }
    });

    return FeedsState(
      users: baseUsers,
      posts: basePosts,
      stories: baseStories,
      searchHistory: _repository.getSearchHistory(),
      popularHashtags: _repository.getPopularHashtags(),
      recommendedTravelers: _repository.getRecommendedTravelers(),
      commentsByPost: _repository.getInitialComments(),
      notifications:
          _serverNotifications(
            ref.read(serverNotificationsProvider),
            basePosts,
          ) ??
          _repository.getNotifications(),
      followingOnly: false,
      followedTravelerIds: const {},
      viewedStoryUserIds: const {},
    );
  }

  /// Loads posts and stories independently from the server; keeps existing
  /// feed items when a request fails so one failure does not clear the other.
  Future<void> refreshFromServer() async {
    if (!_isOnline) return;
    await Future.wait([refreshPosts(), refreshStories()]);
    if (!ref.mounted) return;
    await _refreshSocial();
  }

  /// Loads main feed posts independently from stories.
  Future<void> refreshPosts() async {
    if (!_isOnline) return;
    final myId = _session?.userId;
    try {
      final page = await _remote.fetchPostPage();
      if (!ref.mounted) return;
      final profile = ref.read(profileViewModelProvider).userProfile;
      final mappedPosts = [
        for (final post in page.posts)
          post.authorId == myId
              ? post.copyWith(
                  authorId: 'kamu',
                  author: profile.name,
                  handle: '@${profile.username}',
                  avatarPath: profile.avatarPath,
                )
              : post,
      ];
      state = state.copyWith(
        posts: mappedPosts,
        likedPostIds: _remote.likedPostIds,
        savedPostIds: _remote.savedPostIds,
        hasMorePosts: page.hasNextPage,
        nextPostsPage: 2,
        isLoadingMorePosts: false,
        clearPostsError: true,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(postsError: _errorText(error));
    }
  }

  /// Appends the next server page to the main feed.
  Future<void> loadMorePosts() async {
    if (!_isOnline || !state.hasMorePosts || state.isLoadingMorePosts) return;
    state = state.copyWith(isLoadingMorePosts: true);
    try {
      final page = await _remote.fetchPostPage(page: state.nextPostsPage);
      if (!ref.mounted) return;
      _mergePostFlags(page);
      final knownIds = state.posts.map((post) => post.id).toSet();
      state = state.copyWith(
        posts: [
          ...state.posts,
          ..._mapOwnPosts(page.posts).where((post) => knownIds.add(post.id)),
        ],
        hasMorePosts: page.hasNextPage,
        nextPostsPage: state.nextPostsPage + 1,
        isLoadingMorePosts: false,
        clearPostsError: true,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingMorePosts: false,
        postsError: _errorText(error),
      );
    }
  }

  /// Loads stories independently from posts.
  Future<void> refreshStories() async {
    if (!_isOnline) return;
    final myId = _session?.userId;
    try {
      final stories = FeedsState.filterActiveStories(
        await _remote.fetchStories(),
      );
      if (!ref.mounted) return;
      final profile = ref.read(profileViewModelProvider).userProfile;
      final ownItems = [
        for (final story in stories)
          if (story.userId == myId) ...story.items,
      ];
      final serverViewedUserIds = stories
          .where((story) => story.isViewed)
          .map((story) => story.userId == myId ? 'kamu' : story.userId)
          .toSet();
      final serverStoryUserIds = stories
          .map((story) => story.userId == myId ? 'kamu' : story.userId)
          .where(isServerUserId)
          .toSet();
      final existingOwn = state.stories
          .where((story) => story.userId == 'kamu' || story.id == 'your-story')
          .firstOrNull;
      final ownServerStory = stories
          .where((story) => story.userId == myId)
          .firstOrNull;
      final ownEntry = FeedStory(
        id: existingOwn?.id ?? 'your-story',
        userId: 'kamu',
        name: existingOwn?.name ?? 'Ceritamu',
        avatarPath: profile.avatarPath,
        handle: ownServerStory?.handle.isNotEmpty == true
            ? ownServerStory!.handle
            : (existingOwn?.handle ?? profile.username),
        level: ownServerStory?.level.isNotEmpty == true
            ? ownServerStory!.level
            : (existingOwn?.level ?? profile.levelTitle),
        isViewed: ownServerStory?.isViewed ?? false,
        items: ownItems,
      );
      state = state.copyWith(
        viewedStoryUserIds: {
          ...state.viewedStoryUserIds.difference(serverStoryUserIds),
          ...serverViewedUserIds,
        },
        stories: [ownEntry, ...stories.where((story) => story.userId != myId)],
        clearStoriesError: true,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(storiesError: _errorText(error));
    }
  }

  /// Signed in: who I follow, discovery and (on the Following tab) the
  /// followed travelers' posts. Each part keeps its current data on error.
  Future<void> _refreshSocial() async {
    final myId = _session?.userId;
    final followVersion = _followVersion;
    await Future.wait([
      if (myId != null)
        _remote
            .fetchFollowingIds(myId)
            .then((ids) {
              // A follow change made meanwhile is newer than this list.
              if (ref.mounted && followVersion == _followVersion) {
                state = state.copyWith(followedTravelerIds: ids);
              }
            })
            .catchError((Object _) {}),
      _remote
          .fetchDiscovery()
          .then((discovery) {
            if (!ref.mounted) return;
            state = state.copyWith(
              popularHashtags: discovery.hashtags.isEmpty
                  ? null
                  : discovery.hashtags,
              recommendedTravelers: discovery.travelers.isEmpty
                  ? null
                  : [for (final (traveler, _) in discovery.travelers) traveler],
            );
          })
          .catchError((Object _) {}),
    ]);
    if (ref.mounted && state.followingOnly) await loadFollowingPosts();
  }

  /// Own server posts map to the local "kamu" author.
  List<FeedPost> _mapOwnPosts(List<FeedPost> posts) {
    final myId = _session?.userId;
    final profile = ref.read(profileViewModelProvider).userProfile;
    return [
      for (final post in posts)
        post.authorId == myId
            ? post.copyWith(
                authorId: 'kamu',
                author: profile.name,
                handle: '@${profile.username}',
                avatarPath: profile.avatarPath,
              )
            : post,
    ];
  }

  /// Adds server like/save flags of a filtered fetch to the current ones.
  void _mergePostFlags(FeedPostPage page) {
    state = state.copyWith(
      likedPostIds: {...state.likedPostIds, ...page.likedIds},
      savedPostIds: {...state.savedPostIds, ...page.savedIds},
    );
  }

  /// Following tab: posts of the travelers I follow, from the server.
  Future<void> loadFollowingPosts() async {
    if (!_isOnline) return;
    try {
      final page = await _remote.fetchPostPage(following: true);
      if (!ref.mounted) return;
      _mergePostFlags(page);
      state = state.copyWith(
        followingPosts: _mapOwnPosts(page.posts),
        hasMoreFollowingPosts: page.hasNextPage,
        nextFollowingPostsPage: 2,
        isLoadingMoreFollowingPosts: false,
        clearFollowingPostsError: true,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(followingPostsError: _errorText(error));
    }
  }

  /// Appends the next server page for the Following tab.
  Future<void> loadMoreFollowingPosts() async {
    if (!_isOnline ||
        !state.hasMoreFollowingPosts ||
        state.isLoadingMoreFollowingPosts) {
      return;
    }
    state = state.copyWith(isLoadingMoreFollowingPosts: true);
    try {
      final page = await _remote.fetchPostPage(
        page: state.nextFollowingPostsPage,
        following: true,
      );
      if (!ref.mounted) return;
      _mergePostFlags(page);
      final existing = state.followingPosts ?? const <FeedPost>[];
      final knownIds = existing.map((post) => post.id).toSet();
      state = state.copyWith(
        followingPosts: [
          ...existing,
          ..._mapOwnPosts(page.posts).where((post) => knownIds.add(post.id)),
        ],
        hasMoreFollowingPosts: page.hasNextPage,
        nextFollowingPostsPage: state.nextFollowingPostsPage + 1,
        isLoadingMoreFollowingPosts: false,
        clearFollowingPostsError: true,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingMoreFollowingPosts: false,
        followingPostsError: _errorText(error),
      );
    }
  }

  final Map<String, ({int currentPage, bool hasMore, bool isLoading})>
  _authorPostPages = {};

  bool hasMoreAuthorPosts(String userId) =>
      _authorPostPages[userId]?.hasMore ?? false;

  bool isLoadingMoreAuthorPosts(String userId) =>
      _authorPostPages[userId]?.isLoading ?? false;

  /// Another traveler's posts for their profile page (server ids only).
  Future<void> loadAuthorPosts(String userId) async {
    if (!_isOnline || !isServerUserId(userId)) return;
    try {
      final page = await _remote.fetchPostPage(
        userId: userId,
        page: 1,
        perPage: 10,
      );
      if (!ref.mounted) return;
      _authorPostPages[userId] = (
        currentPage: 1,
        hasMore: page.hasNextPage,
        isLoading: false,
      );
      _mergePostFlags(page);
      state = state.copyWith(
        authorPosts: {...state.authorPosts, userId: page.posts},
      );
    } catch (_) {
      // Keep what the feed already has for this author.
    }
  }

  Future<void> loadMoreAuthorPosts(String userId) async {
    if (!_isOnline || !isServerUserId(userId)) return;
    final meta = _authorPostPages[userId];
    if (meta == null || meta.isLoading || !meta.hasMore) return;
    _authorPostPages[userId] = (
      currentPage: meta.currentPage,
      hasMore: meta.hasMore,
      isLoading: true,
    );
    try {
      final nextPage = meta.currentPage + 1;
      final page = await _remote.fetchPostPage(
        userId: userId,
        page: nextPage,
        perPage: 10,
      );
      if (!ref.mounted) return;
      _authorPostPages[userId] = (
        currentPage: nextPage,
        hasMore: page.hasNextPage,
        isLoading: false,
      );
      _mergePostFlags(page);
      final existing = state.authorPosts[userId] ?? const <FeedPost>[];
      final existingIds = existing.map((p) => p.id).toSet();
      final appended = page.posts.where((p) => !existingIds.contains(p.id));
      state = state.copyWith(
        authorPosts: {
          ...state.authorPosts,
          userId: [...existing, ...appended],
        },
      );
    } catch (_) {
      _authorPostPages[userId] = (
        currentPage: meta.currentPage,
        hasMore: meta.hasMore,
        isLoading: false,
      );
    }
  }

  /// Posts of [userId]: the server list when loaded, else the loaded feed.
  List<FeedPost> postsByAuthor(String userId) =>
      state.authorPosts[userId] ??
      state.posts.where((p) => p.authorId == userId).toList();

  /// Applies [update] to a post wherever it is listed.
  void _updatePost(String postId, FeedPost Function(FeedPost) update) {
    List<FeedPost> apply(List<FeedPost> posts) => [
      for (final post in posts) post.id == postId ? update(post) : post,
    ];
    final following = state.followingPosts;
    state = state.copyWith(
      posts: apply(state.posts),
      followingPosts: following == null ? null : apply(following),
      serverSearchPosts: apply(state.serverSearchPosts),
      authorPosts: {
        for (final entry in state.authorPosts.entries)
          entry.key: apply(entry.value),
      },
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
    if (value && _isOnline) loadFollowingPosts();
  }

  void setTab({required bool followingOnly}) {
    setFollowingOnly(followingOnly);
  }

  void markStoryAsViewed(String userId) {
    if (state.viewedStoryUserIds.contains(userId)) return;
    state = state.copyWith(
      viewedStoryUserIds: {...state.viewedStoryUserIds, userId},
    );

    if (!_isOnline || !isServerUserId(userId)) return;
    final story = state.stories
        .where((item) => item.userId == userId)
        .firstOrNull;
    if (story == null) return;
    for (final item in story.items) {
      if (int.tryParse(item.id) != null) {
        unawaited(_remote.markStoryViewed(item.id));
      }
    }
  }

  void addStory({
    required String imagePath,
    required String caption,
    String location = '',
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
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    );

    var foundOwn = false;
    final updatedStories = state.stories.map((story) {
      if (story.userId == 'kamu' || story.id == 'your-story') {
        foundOwn = true;
        return FeedStory(
          id: story.id,
          userId: story.userId,
          name: story.name,
          avatarPath: profile.avatarPath,
          handle: story.handle,
          level: story.level,
          items: [...story.items, newItem],
        );
      }
      return story;
    }).toList();

    if (!foundOwn) {
      updatedStories.insert(
        0,
        FeedStory(
          id: 'your-story',
          userId: 'kamu',
          name: 'Ceritamu',
          avatarPath: profile.avatarPath,
          handle: profile.username,
          level: profile.levelTitle,
          items: [newItem],
        ),
      );
    }

    state = state.copyWith(stories: updatedStories);
  }

  /// Uploads a story when signed in (the server gives story XP), otherwise
  /// keeps it on the device only.
  Future<FeedPublishResult> publishStory({
    required String imagePath,
    List<int>? imageBytes,
    String? imageFileName,
    required String caption,
    String location = '',
    bool isVideo = false,
    int videoDurationSeconds = 15,
  }) async {
    if (!_isOnline) {
      addStory(
        imagePath: imagePath,
        caption: caption,
        location: location,
        isVideo: isVideo,
        videoDurationSeconds: videoDurationSeconds,
      );
      return const FeedPublishResult.offline();
    }
    try {
      final previousOwnCount = state.stories
          .where((s) => s.userId == 'kamu' || s.id == 'your-story')
          .fold<int>(0, (sum, s) => sum + s.items.length);
      final media = (imageBytes != null && imageBytes.isNotEmpty)
          ? (
              null,
              imageBytes,
              imageFileName ??
                  'story_${DateTime.now().millisecondsSinceEpoch}.jpg',
            )
          : await _mediaFor(imagePath);
      await _remote.createStory(
        caption: caption,
        location: location,
        mediaFilePath: media.$1,
        mediaBytes: media.$2,
        mediaFileName: media.$3,
      );
      if (!ref.mounted) return const FeedPublishResult.online(0);
      await refreshStories();
      if (!ref.mounted) return const FeedPublishResult.online(0);
      final currentOwnCount = state.stories
          .where((s) => s.userId == 'kamu' || s.id == 'your-story')
          .fold<int>(0, (sum, s) => sum + s.items.length);
      if (state.storiesError != null || currentOwnCount <= previousOwnCount) {
        addStory(
          imagePath: imagePath,
          caption: caption,
          location: location,
          isVideo: isVideo,
          videoDurationSeconds: videoDurationSeconds,
        );
      }
      final xp = await ref.read(accountSyncProvider.notifier).refreshXpStats();
      return FeedPublishResult.online(xp);
    } catch (error) {
      return FeedPublishResult.failure(_errorText(error));
    }
  }

  /// File path, or bytes for bundled sample photos (assets) or badge fallback.
  Future<(String?, List<int>?, String?)> _mediaFor(String path) async {
    if (path == badgeImagePlaceholder) {
      return (null, badgePlaceholderPngBytes, 'badge-post.png');
    }
    if (path.startsWith('assets/')) {
      try {
        final data = await rootBundle.load(path);
        return (null, data.buffer.asUint8List(), path.split('/').last);
      } catch (_) {
        return (null, const <int>[], path.split('/').last);
      }
    }
    if (path.startsWith('/storage/')) {
      return (null, badgePlaceholderPngBytes, 'badge-post.png');
    }
    if (kIsWeb || path.startsWith('blob:') || path.startsWith('data:')) {
      final bytes = await XFile(path).readAsBytes();
      return (
        null,
        bytes,
        'upload_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
    }
    return (path.isEmpty ? null : path, null, null);
  }

  static String _errorText(Object error) {
    if (error is ApiException) return error.message;
    if (error is TimeoutException) {
      return 'Koneksi ke server habis waktu. Coba lagi.';
    }
    if (error is FormatException) {
      return 'Format respons server tidak valid: ${error.message}';
    }
    return 'Tidak dapat terhubung ke server ($error). Coba lagi.';
  }

  void deleteStoryItem(String storyId, String itemId) {
    _remote.deleteStoryItem(itemId);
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
    return newPost;
  }

  /// Publishes a post through the server when signed in (post XP with a
  /// daily limit, plus mission share XP for [missionId]); otherwise keeps it
  /// on the device only.
  Future<FeedPublishResult> publishPost({
    String imagePath = '',
    required String caption,
    required String location,
    List<String> images = const [],
    List<String> hashtags = const [],
    CompletedMission? completedMission,
    FeedBadgeAttachment? badge,
    int? missionId,
    String? destinationId,
  }) async {
    if (!_isOnline) {
      addPost(
        imagePath: imagePath,
        caption: caption,
        location: location,
        images: images,
        hashtags: hashtags,
        completedMission: completedMission,
        badge: badge,
      );
      return const FeedPublishResult.offline();
    }
    try {
      final postImagePaths = images.where((path) => path.isNotEmpty).toList();
      if (postImagePaths.isEmpty) {
        postImagePaths.add(
          imagePath.isNotEmpty ? imagePath : badgeImagePlaceholder,
        );
      }
      final uploadedImages = <FeedPostImageUpload>[];
      for (final path in postImagePaths) {
        final media = await _mediaFor(path);
        uploadedImages.add(
          FeedPostImageUpload(
            filePath: media.$1,
            bytes: media.$2,
            fileName: media.$3,
          ),
        );
      }
      final created = await _remote.createPost(
        caption: caption,
        location: location,
        hashtags: hashtags,
        missionId: missionId,
        destinationId: destinationId,
        images: uploadedImages,
      );
      if (!ref.mounted) return const FeedPublishResult.online(0);
      final profile = ref.read(profileViewModelProvider).userProfile;
      final mine = created.copyWith(
        authorId: 'kamu',
        author: profile.name,
        handle: '@${profile.username}',
        avatarPath: profile.avatarPath,
        completedMission: completedMission,
        badge: badge,
      );
      state = state.copyWith(posts: [mine, ...state.posts]);
      final xp = await ref.read(accountSyncProvider.notifier).refreshXpStats();
      return FeedPublishResult.online(xp);
    } catch (error) {
      return FeedPublishResult.failure(_errorText(error));
    }
  }

  /// Valid minimal 1x1 PNG uploaded when publishing a badge-only post without photos.
  static const List<int> badgePlaceholderPngBytes = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0A,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ];

  /// Sentinel identifier resolved in-memory to [badgePlaceholderPngBytes].
  static const String badgeImagePlaceholder = '__badge_placeholder__.png';

  Future<bool> deletePost(String postId) async {
    if (isServerPostId(postId)) {
      if (!_isOnline) return false;

      try {
        await _remote.deletePost(postId);
      } catch (_) {
        return false;
      }
    }

    List<FeedPost> withoutDeletedPost(List<FeedPost> posts) =>
        posts.where((post) => post.id != postId).toList();

    final followingPosts = state.followingPosts;
    final updatedLiked = {...state.likedPostIds}..remove(postId);
    final updatedSaved = {...state.savedPostIds}..remove(postId);
    final updatedComments = Map<String, List<FeedComment>>.from(
      state.commentsByPost,
    )..remove(postId);
    state = state.copyWith(
      posts: withoutDeletedPost(state.posts),
      followingPosts: followingPosts == null
          ? null
          : withoutDeletedPost(followingPosts),
      serverSearchPosts: withoutDeletedPost(state.serverSearchPosts),
      authorPosts: {
        for (final entry in state.authorPosts.entries)
          entry.key: withoutDeletedPost(entry.value),
      },
      likedPostIds: updatedLiked,
      savedPostIds: updatedSaved,
      commentsByPost: updatedComments,
    );
    return true;
  }

  FeedOtherUserProfile? getTravelerProfile(String id) {
    return _repository.getTravelerProfile(id);
  }

  /// Signed in, the server search runs after a short pause in typing.
  void setSearchQuery(String value) {
    state = state.copyWith(searchQuery: value);
    _searchDebounce?.cancel();
    // An answer still in flight belongs to an older query.
    _searchGeneration++;
    final query = value.trim();
    if (!_isOnline || query.isEmpty) return;
    _searchDebounce = Timer(searchDebounce, () => searchOnServer(query));
  }

  void clearSearchQuery() {
    _searchDebounce?.cancel();
    _searchGeneration++;
    state = state.copyWith(
      searchQuery: '',
      serverSearchQuery: '',
      serverSearchPosts: const [],
      serverSearchTravelers: const [],
    );
  }

  /// Posts (caption, location, hashtag, author) and travelers (name) that
  /// match [query] on the server. A failing part gives no extra results.
  Future<void> searchOnServer(String query) async {
    final trimmed = query.trim();
    if (!_isOnline || trimmed.isEmpty) return;
    final generation = ++_searchGeneration;
    final (page, users) = await (
      _remote
          .fetchPostPage(search: trimmed, perPage: 20)
          .then<FeedPostPage?>((page) => page)
          .catchError((Object _) => null),
      _remote
          .searchUsers(trimmed)
          .catchError((Object _) => <(FeedTraveler, bool)>[]),
    ).wait;
    // A newer query started while this one was in flight.
    if (!ref.mounted || generation != _searchGeneration) return;
    if (page != null) _mergePostFlags(page);
    final followed = {...state.followedTravelerIds};
    for (final (traveler, isFollowing) in users) {
      if (isFollowing) {
        followed.add(traveler.id);
      } else {
        followed.remove(traveler.id);
      }
    }
    state = state.copyWith(
      serverSearchQuery: trimmed,
      serverSearchPosts: page == null ? const [] : _mapOwnPosts(page.posts),
      serverSearchTravelers: [for (final (traveler, _) in users) traveler],
      followedTravelerIds: followed,
    );
  }

  Future<List<FeedTraveler>> searchMentionUsers(String query) async {
    final trimmed = query.trim().toLowerCase();
    final local = <String, FeedTraveler>{};
    for (final traveler in [
      ...state.recommendedTravelers,
      ...state.serverSearchTravelers,
    ]) {
      local[traveler.id] = traveler;
    }
    for (final post in state.posts) {
      if (post.authorId.isEmpty) continue;
      local.putIfAbsent(
        post.authorId,
        () => FeedTraveler(
          id: post.authorId,
          name: post.author,
          handle: post.handle,
          level: post.level,
          avatarPath: post.avatarPath,
          isOnline: false,
          isVerified: false,
        ),
      );
    }

    if (_isOnline && trimmed.isNotEmpty) {
      try {
        final users = await _remote.searchUsers(trimmed);
        for (final (traveler, _) in users) {
          local[traveler.id] = traveler;
        }
      } catch (_) {}
    }

    final matches = local.values.where((t) {
      if (trimmed.isEmpty) return true;
      final cleanHandle = t.handle
          .replaceFirst(RegExp(r'^@+'), '')
          .toLowerCase();
      return cleanHandle.contains(trimmed) ||
          t.name.toLowerCase().contains(trimmed);
    }).toList();

    return matches.take(6).toList();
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

  void toggleLike(String postId) =>
      setPostLiked(postId, !state.likedPostIds.contains(postId));

  /// Likes or unlikes a post (also a gallery photo, whose id is the post
  /// id) and syncs server posts when signed in.
  void setPostLiked(String postId, bool liked) {
    if (state.likedPostIds.contains(postId) != liked) {
      _updatePost(
        postId,
        (post) => post.copyWith(
          likesCount: liked ? post.likesCount + 1 : post.likesCount - 1,
        ),
      );
      final ids = {...state.likedPostIds};
      if (liked) {
        ids.add(postId);
      } else {
        ids.remove(postId);
      }
      state = state.copyWith(likedPostIds: ids);
    }
    _sendToServer(
      postId,
      () => liked ? _remote.likePost(postId) : _remote.unlikePost(postId),
    );
  }

  void toggleSaved(String postId) {
    final saved = {...state.savedPostIds};
    final wasSaved = !saved.add(postId);
    if (wasSaved) saved.remove(postId);
    state = state.copyWith(savedPostIds: saved);
    _sendToServer(
      postId,
      () => wasSaved ? _remote.unsavePost(postId) : _remote.savePost(postId),
    );
  }

  /// Fire-and-forget sync of an optimistic change for server posts.
  void _sendToServer(String postId, Future<Object?> Function() request) {
    if (!_isOnline || !isServerPostId(postId)) return;
    request().catchError((Object _) => null);
  }

  void toggleSave(String postId) => toggleSaved(postId);

  /// One follow state for feeds, search, explorer profiles and the profile
  /// follow lists. Signed in, server travelers are followed on the server
  /// (optimistic, then reconciled with is_following); sample travelers stay
  /// local.
  Future<void> toggleFollow(String travelerId) async {
    final follow = !state.followedTravelerIds.contains(travelerId);
    _followVersion++;
    _setFollowed(travelerId, follow);
    if (!_isOnline || !isServerUserId(travelerId)) return;
    _syncProfileFollow(travelerId, follow);
    try {
      final result = await _remote.toggleFollow(travelerId);
      if (!ref.mounted) return;
      if (result.isFollowing != follow) {
        _setFollowed(travelerId, result.isFollowing);
        _syncProfileFollow(travelerId, result.isFollowing);
      }
      if (state.followingOnly) await loadFollowingPosts();
    } catch (_) {
      if (!ref.mounted) return;
      _setFollowed(travelerId, !follow);
      _syncProfileFollow(travelerId, !follow);
    }
  }

  /// Sets the follow state without calling the server (e.g. from a loaded
  /// profile's is_following).
  void syncFollowState(String travelerId, bool isFollowing) =>
      _setFollowed(travelerId, isFollowing);

  /// Counts follow taps so an older following list does not undo them.
  int _followVersion = 0;

  void _setFollowed(String travelerId, bool follow) {
    if (state.followedTravelerIds.contains(travelerId) == follow) return;
    final followed = {...state.followedTravelerIds};
    if (follow) {
      followed.add(travelerId);
    } else {
      followed.remove(travelerId);
    }
    state = state.copyWith(followedTravelerIds: followed);
  }

  /// One follow state: server travelers followed or unfollowed from the
  /// profile lists (followers screen, notification follow-back) are
  /// mirrored here. Sample ids stay independent, as before.
  void _mirrorProfileFollows(
    List<FollowerUser>? previous,
    List<FollowerUser> next,
  ) {
    if (identical(previous, next)) return;
    final before = {
      for (final user in previous ?? const <FollowerUser>[])
        if (isServerUserId(user.id)) user.id,
    };
    final after = {
      for (final user in next)
        if (isServerUserId(user.id)) user.id,
    };
    for (final id in after.difference(before)) {
      _setFollowed(id, true);
    }
    for (final id in before.difference(after)) {
      _setFollowed(id, false);
    }
  }

  void _syncProfileFollow(String travelerId, bool isFollowing) {
    ref
        .read(profileViewModelProvider.notifier)
        .applyFollowState(
          travelerId,
          isFollowing,
          user: _followerFor(travelerId),
        );
  }

  static int _levelNumber(String label) =>
      int.tryParse(label.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;

  /// A follow-list row for a traveler known from search, discovery or posts.
  FollowerUser? _followerFor(String travelerId) {
    FollowerUser row(String name, String handle, String level, String avatar) {
      final number = _levelNumber(level);
      return FollowerUser(
        id: travelerId,
        name: name,
        handle: handle,
        level: number,
        avatarPath: avatar,
        visitedSpotsCount: 0,
        isFollowing: true,
        isFollower: false,
        isVerified: false,
        title: 'Penjelajah • Level $number',
      );
    }

    for (final traveler in [
      ...state.serverSearchTravelers,
      ...state.recommendedTravelers,
    ]) {
      if (traveler.id == travelerId) {
        return row(
          traveler.name,
          traveler.handle,
          traveler.level,
          traveler.avatarPath,
        );
      }
    }
    for (final post in [...state.posts, ...?state.followingPosts]) {
      if (post.authorId == travelerId) {
        return row(post.author, post.handle, post.level, post.avatarPath);
      }
    }
    return null;
  }

  /// Returns the server's reason when it refuses the text (the comment is
  /// then taken off the list again), else null.
  Future<String?> addComment(String postId, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;

    final userProgress = ref.read(userProgressProvider);
    final profile = ref.read(profileViewModelProvider).userProfile;
    final comment = FeedComment(
      id: 'c-user-${DateTime.now().microsecondsSinceEpoch}',
      authorId: 'kamu',
      author: profile.name,
      handle: profile.username.isNotEmpty
          ? (profile.username.startsWith('@')
                ? profile.username
                : '@${profile.username}')
          : '',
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
    final userId = _session?.userId;
    if (userId == null || !_isOnline || !isServerPostId(postId)) return null;
    try {
      final saved = await _remote.addComment(
        postId,
        userId: userId,
        comment: trimmed,
      );
      if (ref.mounted) _adoptServerCommentId(postId, comment.id, saved.id);
    } on ApiException catch (error) {
      if (error.statusCode != 422) return null;
      if (ref.mounted) _dropComment(postId, comment.id);
      return error.message;
    } catch (_) {
      // Offline or server down: keep the local comment.
    }
    return null;
  }

  /// Deleting only reaches the server with its own id, not the local one.
  void _adoptServerCommentId(String postId, String localId, String serverId) {
    if (int.tryParse(serverId) == null) return;
    final comments = Map<String, List<FeedComment>>.from(state.commentsByPost);
    comments[postId] = [
      for (final item in comments[postId] ?? const <FeedComment>[])
        item.id == localId ? item.copyWith(id: serverId, isOwner: true) : item,
    ];
    state = state.copyWith(commentsByPost: comments);
  }

  /// The server does not say which comments are the user's, so mark them here.
  List<FeedComment> _markOwn(List<FeedComment> comments) {
    final myId = _session?.userId;
    return [
      for (final item in comments)
        myId != null && item.authorId == myId
            ? item.copyWith(isOwner: true)
            : item,
    ];
  }

  void _dropComment(String postId, String commentId) {
    final comments = Map<String, List<FeedComment>>.from(state.commentsByPost);
    comments[postId] = [
      for (final item in comments[postId] ?? const <FeedComment>[])
        if (item.id != commentId) item,
    ];
    state = state.copyWith(
      commentsByPost: comments,
      posts: [
        for (final post in state.posts)
          post.id == postId
              ? post.copyWith(commentsCount: post.commentsCount - 1)
              : post,
      ],
    );
  }

  final Map<
    String,
    ({int firstPage, int lastLoadedPage, int totalPages, bool isLoading})
  >
  _commentPages = {};

  bool hasMoreComments(String postId) {
    final meta = _commentPages[postId];
    return meta != null && meta.lastLoadedPage < meta.totalPages;
  }

  bool hasNewerComments(String postId) {
    final meta = _commentPages[postId];
    return meta != null && meta.firstPage > 1;
  }

  /// Loads the current server comments when a comment sheet is opened.
  /// When [targetCommentId] is given, the server jumps directly to the page
  /// containing that comment so infinite-scroll pagination starts there.
  Future<void> loadComments(String postId, {String? targetCommentId}) async {
    if (!_isOnline || !isServerPostId(postId)) return;

    try {
      final result = await _remote.fetchCommentsPage(
        postId,
        commentId: targetCommentId,
      );
      if (!ref.mounted) return;

      _commentPages[postId] = (
        firstPage: result.currentPage,
        lastLoadedPage: result.currentPage,
        totalPages: result.lastPage,
        isLoading: false,
      );

      final pendingComments = (state.commentsByPost[postId] ?? const [])
          .where((comment) => comment.id.startsWith('c-user-'))
          .where(
            (pending) => !result.comments.any(
              (server) =>
                  server.text == pending.text &&
                  server.author == pending.author,
            ),
          );
      final comments = Map<String, List<FeedComment>>.from(state.commentsByPost)
        ..[postId] = [..._markOwn(result.comments), ...pendingComments];

      state = state.copyWith(commentsByPost: comments);
    } catch (_) {
      // Keep the current comments visible if the server is unavailable.
    }
  }

  Future<void> loadMoreComments(String postId) async {
    if (!_isOnline || !isServerPostId(postId)) return;
    final meta = _commentPages[postId];
    if (meta == null ||
        meta.isLoading ||
        meta.lastLoadedPage >= meta.totalPages) {
      return;
    }
    _commentPages[postId] = (
      firstPage: meta.firstPage,
      lastLoadedPage: meta.lastLoadedPage,
      totalPages: meta.totalPages,
      isLoading: true,
    );
    try {
      final nextPage = meta.lastLoadedPage + 1;
      final result = await _remote.fetchCommentsPage(postId, page: nextPage);
      if (!ref.mounted) return;
      _commentPages[postId] = (
        firstPage: meta.firstPage,
        lastLoadedPage: result.currentPage,
        totalPages: result.lastPage,
        isLoading: false,
      );
      final existing = state.commentsByPost[postId] ?? const <FeedComment>[];
      final existingIds = existing.map((c) => c.id).toSet();
      final appended = result.comments.where(
        (c) => !existingIds.contains(c.id),
      );
      final comments = Map<String, List<FeedComment>>.from(state.commentsByPost)
        ..[postId] = [...existing, ..._markOwn(appended.toList())];
      state = state.copyWith(commentsByPost: comments);
    } catch (_) {
      _commentPages[postId] = (
        firstPage: meta.firstPage,
        lastLoadedPage: meta.lastLoadedPage,
        totalPages: meta.totalPages,
        isLoading: false,
      );
    }
  }

  Future<void> loadNewerComments(String postId) async {
    if (!_isOnline || !isServerPostId(postId)) return;
    final meta = _commentPages[postId];
    if (meta == null || meta.isLoading || meta.firstPage <= 1) {
      return;
    }
    _commentPages[postId] = (
      firstPage: meta.firstPage,
      lastLoadedPage: meta.lastLoadedPage,
      totalPages: meta.totalPages,
      isLoading: true,
    );
    try {
      final prevPage = meta.firstPage - 1;
      final result = await _remote.fetchCommentsPage(postId, page: prevPage);
      if (!ref.mounted) return;
      _commentPages[postId] = (
        firstPage: result.currentPage,
        lastLoadedPage: meta.lastLoadedPage,
        totalPages: result.lastPage,
        isLoading: false,
      );
      final existing = state.commentsByPost[postId] ?? const <FeedComment>[];
      final existingIds = existing.map((c) => c.id).toSet();
      final prepended = result.comments.where(
        (c) => !existingIds.contains(c.id),
      );
      final comments = Map<String, List<FeedComment>>.from(state.commentsByPost)
        ..[postId] = [..._markOwn(prepended.toList()), ...existing];
      state = state.copyWith(commentsByPost: comments);
    } catch (_) {
      _commentPages[postId] = (
        firstPage: meta.firstPage,
        lastLoadedPage: meta.lastLoadedPage,
        totalPages: meta.totalPages,
        isLoading: false,
      );
    }
  }

  void toggleShareTarget(String targetId) {
    final selected = {...state.selectedShareTargetIds};
    if (!selected.add(targetId)) selected.remove(targetId);
    state = state.copyWith(selectedShareTargetIds: selected);
  }

  void clearShareTargets() {
    state = state.copyWith(selectedShareTargetIds: const {});
  }

  Future<void> incrementShareCount(String postId) async {
    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(sharesCount: post.sharesCount + 1);
      }
      return post;
    }).toList();
    state = state.copyWith(posts: updatedPosts);
    if (_isOnline && isServerPostId(postId)) {
      try {
        final serverShares = await _remote.sharePost(postId);
        if (!ref.mounted || serverShares == null) return;
        state = state.copyWith(
          posts: state.posts
              .map(
                (post) => post.id == postId
                    ? post.copyWith(sharesCount: serverShares)
                    : post,
              )
              .toList(),
        );
      } catch (_) {}
    }
  }

  List<FeedDestination> searchDestinations(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    final destinations = ref.read(feedDestinationsProvider);
    if (normalizedQuery.isEmpty) return destinations;
    return destinations.where((destination) {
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
    final local = state.posts.where((post) {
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
    final server = state.serverSearchQuery == query.trim()
        ? state.serverSearchPosts
        : const <FeedPost>[];
    final seen = {for (final post in local) post.id};
    return [
      ...local,
      for (final post in server)
        if (seen.add(post.id) && !state.blockedUserIds.contains(post.authorId))
          post,
    ];
  }

  /// Travelers for [query]: recommended ones matching name or handle, plus
  /// the server's name matches when signed in.
  List<FeedTraveler> searchTravelers(String query) {
    final normalized = query.trim().toLowerCase();
    final cleanTag = normalized.startsWith('#')
        ? normalized.substring(1)
        : normalized;
    final local = state.recommendedTravelers.where((traveler) {
      final text = '${traveler.name} ${traveler.handle}'.toLowerCase();
      return text.contains(normalized) || text.contains(cleanTag);
    }).toList();
    final server = state.serverSearchQuery == query.trim()
        ? state.serverSearchTravelers
        : const <FeedTraveler>[];
    final seen = {for (final traveler in local) traveler.id};
    return [
      ...local,
      for (final traveler in server)
        if (seen.add(traveler.id)) traveler,
    ];
  }

  Future<void> deleteComment(String postId, String commentId) async {
    final prevComments = state.commentsByPost;
    final prevPosts = state.posts;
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

    if (_isOnline && int.tryParse(commentId.trim()) != null) {
      try {
        await _remote.deleteComment(commentId);
      } catch (_) {
        if (ref.mounted) {
          state = state.copyWith(
            commentsByPost: prevComments,
            posts: prevPosts,
          );
        }
      }
    }
  }

  /// Likes and comments on the user's posts from the server list; null
  /// until the first sync.
  List<FeedNotification>? _serverNotifications(
    ServerNotificationFeed? feed,
    List<FeedPost> posts,
  ) {
    if (feed == null) return null;
    final now = NotificationViewModel.clock();
    String? postImage(String postId) {
      for (final post in posts) {
        if (post.id == postId && post.allImages.isNotEmpty) {
          return post.allImages.first;
        }
      }
      return null;
    }

    return [
      for (final item in feed.items)
        ?NotificationServerMapper.feedItem(
          item,
          now: now,
          postImageFor: postImage,
        ),
    ];
  }

  bool get _hasServerNotifications =>
      ref.read(serverNotificationsProvider) != null;

  void markAllNotificationsAsRead() {
    if (_hasServerNotifications) {
      for (final n in state.notifications.where((n) => n.isUnread)) {
        ref.read(serverNotificationsProvider.notifier).markRead(n.id);
      }
      return;
    }
    final updated = state.notifications
        .map((n) => n.copyWith(isUnread: false))
        .toList();
    state = state.copyWith(notifications: updated);
  }

  void markNotificationAsRead(String notificationId) {
    if (_hasServerNotifications) {
      ref.read(serverNotificationsProvider.notifier).markRead(notificationId);
      return;
    }
    final updated = state.notifications.map((n) {
      if (n.id == notificationId) {
        return n.copyWith(isUnread: false);
      }
      return n;
    }).toList();
    state = state.copyWith(notifications: updated);
  }

  Future<void> blockUser(String userId) async {
    final prevBlocked = state.blockedUserIds;
    final prevFollowed = state.followedTravelerIds;
    state = state.copyWith(
      blockedUserIds: {...state.blockedUserIds, userId},
      followedTravelerIds: {...state.followedTravelerIds}..remove(userId),
    );
    if (_isOnline && isServerUserId(userId)) {
      try {
        await _remote.blockUser(userId);
      } catch (_) {
        if (ref.mounted) {
          state = state.copyWith(
            blockedUserIds: prevBlocked,
            followedTravelerIds: prevFollowed,
          );
        }
      }
    }
  }

  Future<void> unblockUser(String userId) async {
    final prevBlocked = state.blockedUserIds;
    final updated = {...state.blockedUserIds}..remove(userId);
    state = state.copyWith(blockedUserIds: updated);
    if (_isOnline && isServerUserId(userId)) {
      try {
        await _remote.unblockUser(userId);
      } catch (_) {
        if (ref.mounted) {
          state = state.copyWith(blockedUserIds: prevBlocked);
        }
      }
    }
  }
}

final feedsViewModelProvider = NotifierProvider<FeedsViewModel, FeedsState>(
  FeedsViewModel.new,
);
