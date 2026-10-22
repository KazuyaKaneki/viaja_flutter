import 'package:viaja_app/core/utils/level_formula.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';

class FeedsRemoteRepository implements FeedsRepository {
  final FeedsApiService _apiService;
  final FeedsRepository _fallback;
  List<FeedPost> _cachedPosts = [];
  final Map<String, List<FeedComment>> _cachedComments = {};

  /// Liked and saved post ids from the last fetchPosts (server flags).
  Set<String> likedPostIds = const {};
  Set<String> savedPostIds = const {};

  FeedsRemoteRepository(
    this._apiService, {
    this._fallback = const MockFeedsRepository(),
  }) {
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
  List<FeedDestination> getPopularDestinations() =>
      _fallback.getPopularDestinations();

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
      if (response['data'] is List) {
        return response['data'] as List;
      }
    }
    return const [];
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
      return '${diff.inMinutes}m lalu';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}j lalu';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}h lalu';
    }
    return '${date.day}/${date.month}/${date.year}';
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
        userObj?['id']?.toString() ?? raw['user_id']?.toString() ?? 'kamu';
    final author =
        userObj?['name']?.toString() ??
        raw['author']?.toString() ??
        'Penjelajah';
    final handle =
        userObj?['handle']?.toString() ??
        raw['handle']?.toString() ??
        '@${author.toLowerCase().replaceAll(' ', '')}';
    final level = _levelLabel(userObj, raw);
    final avatarPath = _apiService.resolveUrl(
      userObj?['avatar_url']?.toString() ??
          userObj?['avatar']?.toString() ??
          raw['avatar_path']?.toString() ??
          'assets/images/feeds/avatar_user.png',
    );

    final location =
        raw['location']?.toString() ??
        destinationObj?['name']?.toString() ??
        'Indonesia';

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
    final avatarPath =
        userObj?['avatar_url']?.toString() ??
        userObj?['avatar']?.toString() ??
        raw['avatar_path']?.toString() ??
        'assets/images/feeds/avatar_user.png';
    final text = raw['comment']?.toString() ?? raw['text']?.toString() ?? '';
    final level = _levelLabel(userObj, raw);
    final timeAgo = _formatTimeAgo(
      raw['created_at']?.toString() ?? raw['time_ago']?.toString(),
    );
    final isOwner =
        raw['is_owner'] == true || authorId == 'kamu' || authorId == '1';

    return FeedComment(
      id: id,
      authorId: authorId,
      author: author,
      avatarPath: avatarPath,
      timeAgo: timeAgo,
      text: text,
      level: level,
      isOwner: isOwner,
    );
  }

  Future<List<FeedPost>> fetchPosts({
    int page = 1,
    int perPage = 15,
    String? search,
    String? userId,
    String? destinationId,
  }) async {
    final response = await _apiService.getPosts(
      page: page,
      perPage: perPage,
      search: search,
      userId: userId,
      destinationId: destinationId,
    );
    final list = _extractList(response);
    final parsed = list.map((item) => _parsePost(item)).toList();
    if (page == 1 && (search == null || search.isEmpty)) {
      _cachedPosts = List.of(parsed);
      likedPostIds = {
        for (final item in list.whereType<Map<String, dynamic>>())
          if (item['is_liked'] == true || item['is_liked'] == 1)
            '${item['id']}',
      };
      savedPostIds = {
        for (final item in list.whereType<Map<String, dynamic>>())
          if (item['is_saved'] == true || item['is_saved'] == 1)
            '${item['id']}',
      };
    }
    return parsed;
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
    String? imageFilePath,
    List<int>? imageBytes,
    String? imageFileName,
  }) async {
    final response = await _apiService.createPost(
      caption: caption,
      location: location,
      hashtags: [for (final tag in hashtags) tag.replaceFirst('#', '')],
      missionId: missionId,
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
    return [
      for (final group in _extractList(
        response,
      ).whereType<Map<String, dynamic>>())
        FeedStory(
          id: 'story-${group['user_id']}',
          userId: '${group['user_id']}',
          name: group['name']?.toString() ?? 'Penjelajah',
          avatarPath: _apiService.resolveUrl(
            group['avatar_path']?.toString() ?? 'assets/images/profiluser.png',
          ),
          handle: group['handle']?.toString() ?? '',
          level: group['level']?.toString() ?? '',
          items: [
            for (final item
                in (group['items'] as List? ?? const [])
                    .whereType<Map<String, dynamic>>())
              FeedStoryItem(
                id: '${item['id']}',
                imagePath: _apiService.resolveUrl(
                  item['image_path']?.toString() ?? '',
                ),
                caption: item['caption']?.toString() ?? '',
                location: item['location']?.toString() ?? 'Indonesia',
                timeAgo: item['time_ago']?.toString() ?? '',
              ),
          ],
        ),
    ];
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

  Future<List<FeedComment>> fetchComments(
    String postId, {
    int page = 1,
    int perPage = 15,
    String? search,
  }) async {
    final response = await _apiService.getComments(
      postId,
      page: page,
      perPage: perPage,
      search: search,
    );
    final list = _extractList(response);
    final parsed = list.map((item) => _parseComment(item)).toList();
    _cachedComments[postId] = parsed;
    return parsed;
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
    int perPage = 15,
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
    int perPage = 15,
  }) async {
    final response = await _apiService.getSavedPosts(
      page: page,
      perPage: perPage,
    );
    final list = _extractList(response);
    return list.map((item) => _parsePost(item)).toList();
  }

  Future<bool> deletePost(String postId) async {
    await _apiService.deletePost(postId);
    _cachedPosts.removeWhere((p) => p.id == postId);
    return true;
  }
}

final feedsRemoteRepositoryProvider = Provider<FeedsRemoteRepository>((ref) {
  final apiService = ref.watch(feedsApiServiceProvider);
  return FeedsRemoteRepository(apiService);
});
