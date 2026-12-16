import 'package:viaja_app/core/utils/server_date_label.dart';
import 'package:viaja_app/core/utils/level_formula.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';

/// One page of GET /api/posts with the caller's like/save flags.
class FeedPostPage {
  final List<FeedPost> posts;
  final Set<String> likedIds;
  final Set<String> savedIds;
  final bool hasNextPage;

  const FeedPostPage({
    required this.posts,
    this.likedIds = const {},
    this.savedIds = const {},
    this.hasNextPage = false,
  });
}

class FeedsRemoteRepository implements FeedsRepository {
  final FeedsApiService _apiService;
  final FeedsRepository _fallback;
  List<FeedPost> _cachedPosts = [];
  final Map<String, List<FeedComment>> _cachedComments = {};

  /// Liked and saved post ids from the last fetchPosts (server flags).
  Set<String> likedPostIds = const {};
  Set<String> savedPostIds = const {};

  FeedsRemoteRepository(this._apiService, {FeedsRepository? fallback})
    : _fallback = fallback ?? defaultFeedsRepository() {
    _cachedPosts = List.of(_fallback.getPosts());
    _cachedComments.addAll(_fallback.getInitialComments());
  }

  @override
  List<FeedUser> getUsers() => _fallback.getUsers();

  @override
  List<FeedPost> getPosts() => List.unmodifiable(_cachedPosts);

  @override
  List<FeedStory> getStories() => _fallback.getStories();

  @override
  List<String> getSearchHistory() => _fallback.getSearchHistory();

  @override
  List<String> getPopularHashtags() => _fallback.getPopularHashtags();

  @override
  List<FeedTraveler> getRecommendedTravelers() =>
      _fallback.getRecommendedTravelers();

  @override
  Map<String, List<FeedComment>> getInitialComments() =>
      Map.unmodifiable(_cachedComments);

  @override
  List<FeedNotification> getNotifications() => _fallback.getNotifications();

  @override
  FeedOtherUserProfile? getTravelerProfile(String id) =>
      _fallback.getTravelerProfile(id);

  @override
  FeedPost createLocalPost(FeedPostDraft draft) {
    final post = buildFeedPostFromDraft(draft);
    _cachedPosts = [post, ..._cachedPosts];
    return post;
  }

  /// The author's level: the server's label when sent, else derived from
  /// the author's total XP (posts carry the public user columns).
  static String _levelLabel(
    Map<String, dynamic>? user,
    Map<String, dynamic> raw,
  ) {
    final label = user?['level'] ?? raw['level'];
    if (label != null) return '$label';
    final xp = user?['xp'];
    if (xp is num) return 'Lvl ${LevelFormula.levelForXp(xp.toInt())}';
    return 'Lvl 1';
  }

  List<dynamic> _extractList(dynamic response) {
    if (response is List) {
      return response;
    }
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is List) {
        return data;
      }
      if (data is Map<String, dynamic> && data['data'] is List) {
        return data['data'] as List;
      }
    }
    return const [];
  }

  bool _hasNextPage(dynamic response, int requestedPage) {
    if (response is! Map<String, dynamic>) return false;
    final data = response['data'];
    final meta = response['meta'];
    final pagination = response['pagination'];
    final lastPage =
        response['last_page'] ??
        (meta is Map<String, dynamic> ? meta['last_page'] : null) ??
        (pagination is Map<String, dynamic> ? pagination['last_page'] : null) ??
        (data is Map<String, dynamic> ? data['last_page'] : null);
    final lastPageNumber = lastPage is num
        ? lastPage.toInt()
        : int.tryParse('$lastPage');
    if (lastPageNumber != null) {
      return requestedPage < lastPageNumber;
    }
    final nextPageUrl =
        response['next_page_url'] ??
        (meta is Map<String, dynamic> ? meta['next_page_url'] : null) ??
        (data is Map<String, dynamic> ? data['next_page_url'] : null);
    return nextPageUrl != null && nextPageUrl.toString().trim().isNotEmpty;
  }

  Map<String, dynamic>? _extractMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      if (response['data'] is Map<String, dynamic>) {
        return response['data'] as Map<String, dynamic>;
      }
      return response;
    }
    return null;
  }

  String _formatTimeAgo(String? raw) {
    if (raw == null || raw.isEmpty) {
      return 'Baru saja';
    }
    final date = DateTime.tryParse(raw);
    if (date == null) {
      return raw;
    }
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) {
      return 'Baru saja';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} jam lalu';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} hari lalu';
    }
    return shortDateLabel(date.toLocal());
  }

  FeedPost _parsePost(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      return const FeedPost(
        id: '',
        authorId: '',
        author: '',
        handle: '',
        location: '',
        avatarPath: '',
        title: '',
        caption: '',
        likesCount: 0,
        commentsCount: 0,
        timeAgo: '',
      );
    }

    final id = raw['id']?.toString() ?? '';
    final userObj = raw['user'] is Map<String, dynamic>
        ? raw['user'] as Map<String, dynamic>
        : null;
    final destinationObj = raw['destination'] is Map<String, dynamic>
        ? raw['destination'] as Map<String, dynamic>
        : null;

    final authorId =
        userObj?['id']?.toString() ?? raw['user_id']?.toString() ?? '';
    final author =
        userObj?['name']?.toString() ??
        raw['author']?.toString() ??
        'Penjelajah';
    final username = userObj?['username']?.toString() ?? '';
    final handle =
        userObj?['handle']?.toString() ??
        raw['handle']?.toString() ??
        (username.isNotEmpty
            ? '@$username'
            : '@${author.toLowerCase().replaceAll(' ', '')}');
    final level = _levelLabel(userObj, raw);
    final avatarPath = _apiService.resolveUrl(
      AvatarPaths.of(
        userObj?['avatar_url']?.toString() ??
            userObj?['avatar']?.toString() ??
            raw['avatar_path']?.toString(),
      ),
    );

    final location =
        raw['location']?.toString() ??
        destinationObj?['name']?.toString() ??
        '';

    final imagePath = _apiService.resolveUrl(
      raw['image_url']?.toString() ??
          raw['image']?.toString() ??
          raw['image_path']?.toString() ??
          '',
    );

    List<String> images = const [];
    if (raw['images'] is List) {
      images = [
        for (final e in raw['images'] as List) _apiService.resolveUrl('$e'),
      ];
    } else if (imagePath.isNotEmpty) {
      images = [imagePath];
    }

    final caption = raw['caption']?.toString() ?? '';
    final title =
        raw['title']?.toString() ??
        (destinationObj?['name']?.toString() ?? 'Petualangan');

    List<String> hashtags = const [];
    if (raw['hashtags'] is List) {
      hashtags = [
        for (final e in raw['hashtags'] as List)
          '$e'.startsWith('#') ? '$e' : '#$e',
      ];
    } else {
      final matches = RegExp(r'#\w+').allMatches(caption);
      hashtags = matches.map((m) => m.group(0)!).toList();
    }

    final likesCount = (raw['likes_count'] as num?)?.toInt() ?? 0;
    final commentsCount = (raw['comments_count'] as num?)?.toInt() ?? 0;
    final sharesCount = (raw['shares_count'] as num?)?.toInt() ?? 0;
    final timeAgo = _formatTimeAgo(
      raw['created_at']?.toString() ?? raw['time_ago']?.toString(),
    );

    CompletedMission? completedMission;
    if (raw['completed_mission'] is Map<String, dynamic>) {
      final cm = raw['completed_mission'] as Map<String, dynamic>;
      completedMission = CompletedMission(
        name: cm['name']?.toString() ?? 'Misi Selesai',
        xp: (cm['xp'] as num?)?.toInt() ?? 100,
      );
    }

    return FeedPost(
      id: id,
      authorId: authorId,
      author: author,
      handle: handle,
      location: location,
      level: level,
      avatarPath: avatarPath,
      imagePath: imagePath,
      images: images,
      title: title,
      caption: caption,
      hashtags: hashtags,
      likesCount: likesCount,
      commentsCount: commentsCount,
      sharesCount: sharesCount,
      timeAgo: timeAgo,
      completedMission: completedMission,
    );
  }

  FeedComment _parseComment(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      return const FeedComment(
        id: '',
        authorId: '',
        author: '',
        avatarPath: '',
        timeAgo: '',
        text: '',
      );
    }

    final id = raw['id']?.toString() ?? '';
    final userObj = raw['user'] is Map<String, dynamic>
        ? raw['user'] as Map<String, dynamic>
        : null;

    final authorId =
        userObj?['id']?.toString() ?? raw['user_id']?.toString() ?? '';
    final author =
        userObj?['name']?.toString() ??
        raw['author']?.toString() ??
        'Penjelajah';
    final username = userObj?['username']?.toString() ?? '';
    final handle =
        userObj?['handle']?.toString() ??
        raw['handle']?.toString() ??
        (username.isNotEmpty
            ? '@$username'
            : '@${author.toLowerCase().replaceAll(' ', '')}');
    final avatarPath = _apiService.resolveUrl(
      AvatarPaths.of(
        userObj?['avatar_url']?.toString() ??
            userObj?['avatar']?.toString() ??
            raw['avatar_path']?.toString(),
      ),
    );
    final text = raw['comment']?.toString() ?? raw['text']?.toString() ?? '';
    final level = _levelLabel(userObj, raw);
    final timeAgo = _formatTimeAgo(
      raw['created_at']?.toString() ?? raw['time_ago']?.toString(),
    );
    final isOwner = raw['is_owner'] == true || authorId == 'kamu';

    return FeedComment(
      id: id,
      authorId: authorId,
      author: author,
      handle: handle,
      avatarPath: avatarPath,
      timeAgo: timeAgo,
      text: text,
      level: level,
      isOwner: isOwner,
    );
  }

  static Set<String> _flaggedIds(List<dynamic> list, String flag) => {
    for (final item in list.whereType<Map<String, dynamic>>())
      if (item[flag] == true || item[flag] == 1) '${item['id']}',
  };

  /// GET /api/posts with the caller's like/save flags. Only the unfiltered
  /// first page replaces the main feed cache; search, author, destination
  /// and following fetches leave it as it is.
  Future<FeedPostPage> fetchPostPage({
    int page = 1,
    int perPage = 10,
    String? search,
    String? userId,
    String? destinationId,
    bool following = false,
  }) async {
    final response = await _apiService.getPosts(
      page: page,
      perPage: perPage,
      search: search,
      userId: userId,
      destinationId: destinationId,
      following: following,
    );
    final list = _extractList(response);
    final result = FeedPostPage(
      posts: list.map((item) => _parsePost(item)).toList(),
      likedIds: _flaggedIds(list, 'is_liked'),
      savedIds: _flaggedIds(list, 'is_saved'),
      hasNextPage: _hasNextPage(response, page),
    );
    final isMainFeed =
        page == 1 &&
        (search == null || search.isEmpty) &&
        (userId == null || userId.isEmpty) &&
        (destinationId == null || destinationId.isEmpty) &&
        !following;
    if (isMainFeed) {
      _cachedPosts = List.of(result.posts);
      likedPostIds = result.likedIds;
      savedPostIds = result.savedIds;
    }
    return result;
  }

  Future<List<FeedPost>> fetchPosts({
    int page = 1,
    int perPage = 10,
    String? search,
    String? userId,
    String? destinationId,
    bool following = false,
  }) async {
    final result = await fetchPostPage(
      page: page,
      perPage: perPage,
      search: search,
      userId: userId,
      destinationId: destinationId,
      following: following,
    );
    return result.posts;
  }

  static int _readInt(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

  static String _levelText(Object? value) {
    if (value is num) return 'Lvl ${value.toInt()}';
    final text = value?.toString() ?? '';
    return text.isEmpty ? 'Lvl 1' : text;
  }

  /// A traveler row (search, discovery) and whether the viewer follows it.
  (FeedTraveler, bool) _parseTraveler(Map<String, dynamic> raw) {
    final name = raw['name']?.toString() ?? 'Penjelajah';
    return (
      FeedTraveler(
        id: '${raw['id']}',
        name: name,
        handle:
            raw['handle']?.toString() ??
            '@${name.toLowerCase().replaceAll(' ', '')}',
        level: _levelText(raw['level']),
        avatarPath: _apiService.resolveUrl(
          AvatarPaths.of(raw['avatar_path']?.toString()),
        ),
      ),
      raw['is_following'] == true,
    );
  }

  FollowerUser _parseFollower(Map<String, dynamic> raw) {
    final level = _readInt(raw['level']);
    final name = raw['name']?.toString() ?? 'Penjelajah';
    return FollowerUser(
      id: '${raw['id']}',
      name: name,
      handle:
          raw['handle']?.toString() ??
          '@${name.toLowerCase().replaceAll(' ', '')}',
      level: level,
      avatarPath: _apiService.resolveUrl(
        AvatarPaths.of(raw['avatar_path']?.toString()),
      ),
      visitedSpotsCount: _readInt(raw['visited_spots_count']),
      isFollowing: raw['is_following'] == true,
      isFollower: raw['is_follower'] == true,
      isVerified: false,
      bio: raw['bio']?.toString() ?? 'Tidak ada bio',
      title: 'Penjelajah • Level $level',
    );
  }

  /// Toggles following [userId] on the server; returns the new state and
  /// the target's followers count.
  Future<({bool isFollowing, int? followersCount})> toggleFollow(
    String userId,
  ) async {
    final data = _extractMap(await _apiService.toggleFollow(userId)) ?? {};
    final count = data['followers_count'];
    return (
      isFollowing: data['is_following'] == true,
      followersCount: count is num ? count.toInt() : null,
    );
  }

  Future<({List<FollowerUser> items, bool hasMore})> fetchFollowersPage(
    String userId, {
    int page = 1,
    int perPage = 15,
    String? search,
  }) async {
    final response = await _apiService.getFollowers(
      userId,
      page: page,
      perPage: perPage,
      search: search,
    );
    final list = _extractList(response);
    return (
      items: [
        for (final item in list.whereType<Map<String, dynamic>>())
          _parseFollower(item),
      ],
      hasMore: _hasNextPage(response, page),
    );
  }

  Future<({List<FollowerUser> items, bool hasMore})> fetchFollowingPage(
    String userId, {
    int page = 1,
    int perPage = 15,
    String? search,
  }) async {
    final response = await _apiService.getFollowing(
      userId,
      page: page,
      perPage: perPage,
      search: search,
    );
    final list = _extractList(response);
    return (
      items: [
        for (final item in list.whereType<Map<String, dynamic>>())
          _parseFollower(item),
      ],
      hasMore: _hasNextPage(response, page),
    );
  }

  Future<List<FollowerUser>> fetchFollowers(String userId) async {
    final page = await fetchFollowersPage(userId);
    return page.items;
  }

  Future<List<FollowerUser>> fetchFollowing(String userId) async {
    final page = await fetchFollowingPage(userId);
    return page.items;
  }

  /// Ids of the travelers [userId] follows.
  Future<Set<String>> fetchFollowingIds(String userId) async {
    final following = await fetchFollowing(userId);
    return {for (final user in following) user.id};
  }

  /// Another traveler's public profile (GET /api/users/{id}/profile).
  Future<FeedOtherUserProfile> fetchUserProfile(String userId) async {
    final raw = _extractMap(await _apiService.getUserProfile(userId)) ?? {};
    final name = raw['name']?.toString() ?? 'Penjelajah';
    final distance = raw['distance_km'];
    return FeedOtherUserProfile(
      id: '${raw['id'] ?? userId}',
      name: name,
      handle:
          raw['handle']?.toString() ??
          '@${name.toLowerCase().replaceAll(' ', '')}',
      level: _levelText(raw['level']),
      levelTitle: raw['level_title']?.toString() ?? '',
      rankBadge: raw['rank_badge']?.toString() ?? '',
      bio: raw['bio']?.toString() ?? '',
      avatarPath: _apiService.resolveUrl(
        AvatarPaths.of(raw['avatar_path']?.toString()),
      ),
      coverPath: _apiService.resolveUrl(raw['cover_path']?.toString() ?? ''),
      destinationsCount: _readInt(raw['destinations_count']),
      followersCount: _readInt(raw['followers_count']),
      followingCount: _readInt(raw['following_count']),
      distanceKm: distance is num
          ? distance.toDouble()
          : double.tryParse('${distance ?? ''}') ?? 0,
      viewerFollows: raw['is_following'] == true,
      postsCount: _readInt(raw['posts_count']),
      photos: [
        for (final photo
            in (raw['photos'] as List? ?? const [])
                .whereType<Map<String, dynamic>>())
          FeedOtherUserPhoto(
            id: '${photo['id']}',
            title: photo['title']?.toString() ?? 'Tidak ada judul',
            location: photo['location']?.toString() ?? 'Tidak ada lokasi',
            date: serverDateLabel(photo['date']?.toString() ?? ''),
            likesCount: _readInt(photo['likes_count']),
            imagePath: _apiService.resolveUrl(
              photo['image_path']?.toString() ?? '',
            ),
            categoryTag:
                photo['category_tag']?.toString() ?? 'Tidak ada kategori',
            caption: photo['caption']?.toString() ?? '',
            isLikedByUser: photo['is_liked_by_user'] == true,
          ),
      ],
      badges: [
        for (final badge
            in (raw['badges'] as List? ?? const [])
                .whereType<Map<String, dynamic>>())
          FeedOtherUserBadge(
            id: '${badge['id']}',
            title: badge['title']?.toString() ?? 'Lencana',
            iconKey: badge['icon_key']?.toString() ?? 'star',
            category: badge['category']?.toString() ?? 'rare',
          ),
      ],
    );
  }

  /// Travelers whose name matches [keyword] (GET /api/search/users).
  Future<List<(FeedTraveler, bool)>> searchUsers(String keyword) async {
    final list = _extractList(await _apiService.searchUsers(keyword));
    return [
      for (final item in list.whereType<Map<String, dynamic>>())
        _parseTraveler(item),
    ];
  }

  /// Popular hashtags and recommended travelers (GET /api/feeds/discovery).
  Future<({List<String> hashtags, List<(FeedTraveler, bool)> travelers})>
  fetchDiscovery() async {
    final data = _extractMap(await _apiService.getDiscovery()) ?? {};
    return (
      hashtags: [
        for (final tag in data['popular_hashtags'] as List? ?? const [])
          '$tag'.startsWith('#') ? '$tag' : '#$tag',
      ],
      travelers: [
        for (final item
            in (data['recommended_travelers'] as List? ?? const [])
                .whereType<Map<String, dynamic>>())
          _parseTraveler(item),
      ],
    );
  }

  Future<FeedPost> fetchPostById(String id) async {
    final response = await _apiService.getPostById(id);
    final map = _extractMap(response) ?? <String, dynamic>{};
    return _parsePost(map);
  }

  Future<FeedPost> createPost({
    required String caption,
    String? location,
    List<String> hashtags = const [],
    int? missionId,
    String? destinationId,
    List<FeedPostImageUpload> images = const [],
    String? imageFilePath,
    List<int>? imageBytes,
    String? imageFileName,
  }) async {
    final response = await _apiService.createPost(
      caption: caption,
      location: location,
      hashtags: [for (final tag in hashtags) tag.replaceFirst('#', '')],
      missionId: missionId,
      destinationId: destinationId,
      images: images,
      imageFilePath: imageFilePath,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
    final map = _extractMap(response) ?? <String, dynamic>{};
    final post = _parsePost(map);
    _cachedPosts.insert(0, post);
    return post;
  }

  /// Stories grouped per user, as returned by GET /api/stories.
  Future<List<FeedStory>> fetchStories() async {
    final response = await _apiService.getStories();
    final now = DateTime.now();
    final result = <FeedStory>[];
    for (final group in _extractList(
      response,
    ).whereType<Map<String, dynamic>>()) {
      final activeEntries =
          <
            ({
              FeedStoryItem item,
              DateTime? sortTime,
              int? numericId,
              int originalIndex,
            })
          >[];
      final rawItems = (group['items'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      for (var index = 0; index < rawItems.length; index++) {
        final item = rawItems[index];
        final rawCreatedAt =
            item['created_at']?.toString() ?? item['createdAt']?.toString();
        final createdAt = rawCreatedAt != null && rawCreatedAt.isNotEmpty
            ? DateTime.tryParse(rawCreatedAt)
            : null;
        final rawExpiresAt =
            item['expires_at']?.toString() ?? item['expiresAt']?.toString();
        final expiresAt = rawExpiresAt != null && rawExpiresAt.isNotEmpty
            ? DateTime.tryParse(rawExpiresAt)
            : null;
        final storyItem = FeedStoryItem(
          id: '${item['id']}',
          imagePath: _apiService.resolveUrl(
            item['image_path']?.toString() ?? '',
          ),
          caption: item['caption']?.toString() ?? '',
          location: item['location']?.toString() ?? 'Tidak ada lokasi',
          timeAgo: item['time_ago']?.toString() ?? '',
          expiresAt: expiresAt,
        );
        if (!storyItem.isExpiredAt(now)) {
          activeEntries.add((
            item: storyItem,
            sortTime: createdAt ?? expiresAt,
            numericId: int.tryParse(storyItem.id),
            originalIndex: index,
          ));
        }
      }
      if (activeEntries.isEmpty) continue;
      activeEntries.sort((a, b) {
        final aTime = a.sortTime;
        final bTime = b.sortTime;
        if (aTime != null && bTime != null) {
          final timeCmp = aTime.compareTo(bTime);
          if (timeCmp != 0) return timeCmp;
        }
        final aId = a.numericId;
        final bId = b.numericId;
        if (aId != null && bId != null && aId != bId) {
          return aId.compareTo(bId);
        }
        return a.originalIndex.compareTo(b.originalIndex);
      });
      final activeItems = [for (final entry in activeEntries) entry.item];
      result.add(
        FeedStory(
          id: 'story-${group['user_id']}',
          userId: '${group['user_id']}',
          name: group['name']?.toString() ?? 'Penjelajah',
          avatarPath: _apiService.resolveUrl(
            AvatarPaths.of(group['avatar_path']?.toString()),
          ),
          handle: group['handle']?.toString() ?? '',
          level: group['level']?.toString() ?? '',
          isViewed: group['has_unseen'] == false,
          items: activeItems,
        ),
      );
    }
    return result;
  }

  Future<void> markStoryViewed(String storyId) async {
    try {
      await _apiService.markStoryViewed(storyId);
    } catch (_) {
      // Keep the optimistic local state if the server is temporarily offline.
    }
  }

  Future<void> createStory({
    required String caption,
    String? location,
    String? mediaFilePath,
    List<int>? mediaBytes,
    String? mediaFileName,
  }) async {
    await _apiService.createStory(
      caption: caption,
      location: location,
      mediaFilePath: mediaFilePath,
      mediaBytes: mediaBytes,
      mediaFileName: mediaFileName,
    );
  }

  Future<void> deleteStoryItem(String itemId) async {
    try {
      await _apiService.deleteStory(itemId);
    } catch (_) {
      // Offline fallback: deletion happens locally in state
    }
  }

  Future<bool> likePost(String postId) async {
    final response = await _apiService.likePost(postId);
    final index = _cachedPosts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final current = _cachedPosts[index];
      _cachedPosts[index] = current.copyWith(
        likesCount: current.likesCount + 1,
      );
    }
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is Map<String, dynamic> && data['liked'] is bool) {
        return data['liked'] as bool;
      }
    }
    return true;
  }

  Future<bool> unlikePost(String postId) async {
    final response = await _apiService.unlikePost(postId);
    final index = _cachedPosts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final current = _cachedPosts[index];
      final newCount = (current.likesCount - 1).clamp(0, 9999999);
      _cachedPosts[index] = current.copyWith(likesCount: newCount);
    }
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is Map<String, dynamic> && data['liked'] is bool) {
        return data['liked'] as bool;
      }
    }
    return false;
  }

  Future<bool> savePost(String postId) async {
    final response = await _apiService.savePost(postId);
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is Map<String, dynamic> && data['saved'] is bool) {
        return data['saved'] as bool;
      }
    }
    return true;
  }

  Future<bool> unsavePost(String postId) async {
    final response = await _apiService.unsavePost(postId);
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is Map<String, dynamic> && data['saved'] is bool) {
        return data['saved'] as bool;
      }
    }
    return false;
  }

  Future<({List<FeedComment> comments, int currentPage, int lastPage})>
  fetchCommentsPage(
    String postId, {
    int page = 1,
    int perPage = 10,
    String? search,
    String? commentId,
  }) async {
    final response = await _apiService.getComments(
      postId,
      page: page,
      perPage: perPage,
      search: search,
      commentId: commentId,
    );
    final list = _extractList(response);
    final parsed = list.map((item) => _parseComment(item)).toList();
    final currentPage = response is Map<String, dynamic>
        ? ((response['current_page'] as num?)?.toInt() ?? page)
        : page;
    final lastPage = response is Map<String, dynamic>
        ? ((response['last_page'] as num?)?.toInt() ?? currentPage)
        : currentPage;
    if (page == 1 && (commentId == null || commentId.isEmpty)) {
      _cachedComments[postId] = parsed;
    }
    return (comments: parsed, currentPage: currentPage, lastPage: lastPage);
  }

  Future<List<FeedComment>> fetchComments(
    String postId, {
    int page = 1,
    int perPage = 10,
    String? search,
    String? commentId,
  }) async {
    final result = await fetchCommentsPage(
      postId,
      page: page,
      perPage: perPage,
      search: search,
      commentId: commentId,
    );
    return result.comments;
  }

  Future<FeedComment> addComment(
    String postId, {
    required String userId,
    required String comment,
  }) async {
    final response = await _apiService.addComment(
      postId,
      userId: userId,
      comment: comment,
    );
    final map = _extractMap(response) ?? <String, dynamic>{};
    final newComment = _parseComment(map);
    final list = _cachedComments.putIfAbsent(postId, () => []);
    list.add(newComment);

    final postIndex = _cachedPosts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      final current = _cachedPosts[postIndex];
      _cachedPosts[postIndex] = current.copyWith(
        commentsCount: current.commentsCount + 1,
      );
    }
    return newComment;
  }

  Future<List<FeedPost>> fetchLikedPosts({
    int page = 1,
    int perPage = 10,
  }) async {
    final response = await _apiService.getLikedPosts(
      page: page,
      perPage: perPage,
    );
    final list = _extractList(response);
    return list.map((item) => _parsePost(item)).toList();
  }

  Future<List<FeedPost>> fetchSavedPosts({
    int page = 1,
    int perPage = 10,
  }) async {
    final response = await _apiService.getSavedPosts(
      page: page,
      perPage: perPage,
    );
    final list = _extractList(response);
    return list.map((item) => _parsePost(item)).toList();
  }

  /// GET /api/me/profile: reads `post_xp_remaining_today` and `post_xp_amount`.
  Future<({int? remainingToday, int? xpAmount})> fetchPostXpQuota() async {
    final data = _extractMap(await _apiService.getMyProfile()) ?? {};
    int? readNullableInt(String key) {
      final value = data[key];
      if (value == null) return null;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value.trim());
      return null;
    }

    return (
      remainingToday: readNullableInt('post_xp_remaining_today'),
      xpAmount: readNullableInt('post_xp_amount'),
    );
  }

  Future<bool> deletePost(String postId) async {
    await _apiService.deletePost(postId);
    _cachedPosts.removeWhere((p) => p.id == postId);
    return true;
  }

  Future<int?> sharePost(String postId) async {
    final response = await _apiService.sharePost(postId);
    final data = _extractMap(response);
    final count = data?['shares_count'];
    return count is num ? count.toInt() : int.tryParse('${count ?? ''}');
  }

  Future<bool> deleteComment(String commentId) async {
    await _apiService.deleteComment(commentId);
    return true;
  }

  Future<void> blockUser(String userId) async {
    await _apiService.blockUser(userId);
  }

  Future<void> unblockUser(String userId) async {
    await _apiService.unblockUser(userId);
  }

  Future<Set<String>> fetchBlockedUserIds() async {
    final list = _extractList(await _apiService.getBlockedUsers());
    return {
      for (final item in list.whereType<Map<String, dynamic>>())
        if ('${item['id'] ?? ''}'.isNotEmpty) '${item['id']}',
    };
  }
}

final feedsRemoteRepositoryProvider = Provider<FeedsRemoteRepository>((ref) {
  final apiService = ref.watch(feedsApiServiceProvider);
  return FeedsRemoteRepository(apiService);
});
