import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/multipart_file_helper.dart';
import 'package:viaja_app/core/network/server_url.dart';

class FeedPostImageUpload {
  final String? filePath;
  final List<int>? bytes;
  final String? fileName;

  const FeedPostImageUpload({this.filePath, this.bytes, this.fileName});
}

class FeedsApiService {
  final ApiClient _client;

  FeedsApiService(this._client);

  Future<dynamic> getPosts({
    int page = 1,
    int perPage = 10,
    String? search,
    String? userId,
    String? destinationId,
    bool following = false,
  }) async {
    final params = <String, dynamic>{'page': page, 'per_page': perPage};
    if (search != null && search.isNotEmpty) {
      params['search'] = search;
    }
    if (userId != null && userId.isNotEmpty) {
      params['user_id'] = userId;
    }
    if (following) {
      params['following'] = 1;
    }
    if (destinationId != null && destinationId.isNotEmpty) {
      params['destination_id'] = destinationId;
    }
    return _client.get(ApiConstants.posts, queryParameters: params);
  }

  Future<dynamic> getPostById(String id) async {
    return _client.get('${ApiConstants.posts}/$id');
  }

  /// Absolute URL for a server file path such as `/storage/posts/a.jpg`.
  String resolveUrl(String path) => resolveServerUrl(path, _client.baseUrl);

  static Future<http.MultipartFile?> _file(
    String field, {
    http.MultipartFile? file,
    String? filePath,
    List<int>? bytes,
    String? fileName,
  }) async {
    if (file != null) return file;
    if (bytes != null) {
      return http.MultipartFile.fromBytes(
        field,
        bytes,
        filename: fileName ?? '$field.jpg',
      );
    }
    if (filePath != null && filePath.isNotEmpty) {
      return multipartFileFromPathOrWeb(field, filePath, filename: fileName);
    }
    return null;
  }

  /// POST /api/posts (multipart). The server takes the author from the token
  /// and awards post XP (and mission share XP when [missionId] is set).
  Future<dynamic> createPost({
    required String caption,
    String? location,
    List<String> hashtags = const [],
    int? missionId,
    String? destinationId,
    List<FeedPostImageUpload> images = const [],
    http.MultipartFile? imageFile,
    String? imageFilePath,
    List<int>? imageBytes,
    String? imageFileName,
  }) async {
    final fields = <String, String>{
      'caption': caption,
      if (location != null && location.isNotEmpty) 'location': location,
      for (var i = 0; i < hashtags.length; i++) 'hashtags[$i]': hashtags[i],
      if (missionId != null) 'mission_id': '$missionId',
      if (destinationId != null && destinationId.isNotEmpty)
        'destination_id': destinationId,
    };
    final files = <http.MultipartFile>[];
    for (var index = 0; index < images.length; index++) {
      final upload = images[index];
      final file = await _file(
        'images[$index]',
        filePath: upload.filePath,
        bytes: upload.bytes,
        fileName: upload.fileName,
      );
      if (file != null) files.add(file);
    }
    if (files.isEmpty) {
      final image = await _file(
        'image',
        file: imageFile,
        filePath: imageFilePath,
        bytes: imageBytes,
        fileName: imageFileName,
      );
      if (image != null) files.add(image);
    }
    return _client.postMultipart(
      ApiConstants.posts,
      fields: fields,
      files: files.isEmpty ? null : files,
    );
  }

  Future<dynamic> getStories() async {
    return _client.get(ApiConstants.stories);
  }

  Future<dynamic> markStoryViewed(String storyId) async {
    return _client.post(ApiConstants.storyView(storyId));
  }

  Future<dynamic> deleteStory(String id) async {
    return _client.delete('${ApiConstants.stories}/$id');
  }

  /// POST /api/stories (multipart); story XP is awarded by the server.
  Future<dynamic> createStory({
    required String caption,
    String? location,
    String? mediaFilePath,
    List<int>? mediaBytes,
    String? mediaFileName,
  }) async {
    final media = await _file(
      'media',
      filePath: mediaFilePath,
      bytes: mediaBytes,
      fileName: mediaFileName,
    );
    return _client.postMultipart(
      ApiConstants.stories,
      fields: {
        'caption': caption,
        if (location != null && location.isNotEmpty) 'location': location,
      },
      files: media == null ? null : [media],
    );
  }

  Future<dynamic> likePost(String id) async {
    return _client.post(ApiConstants.postLike(id));
  }

  Future<dynamic> unlikePost(String id) async {
    return _client.delete(ApiConstants.postLike(id));
  }

  Future<dynamic> savePost(String id) async {
    return _client.post(ApiConstants.postSave(id));
  }

  Future<dynamic> unsavePost(String id) async {
    return _client.delete(ApiConstants.postSave(id));
  }

  Future<dynamic> getComments(
    String postId, {
    int page = 1,
    int perPage = 10,
    String? search,
    String? commentId,
  }) async {
    final params = <String, dynamic>{'page': page, 'per_page': perPage};
    if (search != null && search.isNotEmpty) {
      params['search'] = search;
    }
    if (commentId != null && commentId.isNotEmpty) {
      params['comment_id'] = commentId;
    }
    return _client.get(
      ApiConstants.postCommentsList(postId),
      queryParameters: params,
    );
  }

  Future<dynamic> addComment(
    String postId, {
    required String userId,
    required String comment,
  }) async {
    return _client.post(
      ApiConstants.postCommentsList(postId),
      body: {'user_id': userId, 'comment': comment},
    );
  }

  Future<dynamic> getLikedPosts({int page = 1, int perPage = 10}) async {
    return _client.get(
      ApiConstants.likedPosts,
      queryParameters: {'page': page, 'per_page': perPage},
    );
  }

  Future<dynamic> getSavedPosts({int page = 1, int perPage = 10}) async {
    return _client.get(
      ApiConstants.savedPosts,
      queryParameters: {'page': page, 'per_page': perPage},
    );
  }

  Future<dynamic> deletePost(String id) async {
    return _client.delete('${ApiConstants.posts}/$id');
  }

  Future<dynamic> sharePost(String id) async {
    return _client.post(ApiConstants.postShare(id));
  }

  Future<dynamic> deleteComment(String commentId) async {
    return _client.delete(ApiConstants.commentById(commentId));
  }

  Future<dynamic> updateComment(String commentId, String comment) async {
    return _client.put(
      ApiConstants.commentById(commentId),
      body: {'comment': comment},
    );
  }

  Future<dynamic> blockUser(String userId) async {
    return _client.post(ApiConstants.userBlock(userId));
  }

  Future<dynamic> unblockUser(String userId) async {
    return _client.delete(ApiConstants.userBlock(userId));
  }

  Future<dynamic> getBlockedUsers() async {
    return _client.get(ApiConstants.meBlockedUsers);
  }

  /// POST /api/users/{id}/follow: toggles; returns is_following and the
  /// target's followers_count.
  Future<dynamic> toggleFollow(String userId) async {
    return _client.post(ApiConstants.userFollow(userId));
  }

  Future<dynamic> getFollowers(
    String userId, {
    int page = 1,
    int perPage = 15,
    String? search,
  }) async {
    return _client.get(
      ApiConstants.userFollowers(userId),
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (search != null && search.trim().isNotEmpty)
          'search': search.trim(),
      },
    );
  }

  Future<dynamic> getFollowing(
    String userId, {
    int page = 1,
    int perPage = 15,
    String? search,
  }) async {
    return _client.get(
      ApiConstants.userFollowing(userId),
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (search != null && search.trim().isNotEmpty)
          'search': search.trim(),
      },
    );
  }

  /// GET /api/users/{id}/profile: another traveler's public profile.
  Future<dynamic> getUserProfile(String userId) async {
    return _client.get(ApiConstants.userProfile(userId));
  }

  /// GET /api/search/users: travelers whose name matches [keyword].
  Future<dynamic> searchUsers(
    String keyword, {
    int page = 1,
    int perPage = 10,
  }) async {
    return _client.get(
      ApiConstants.searchUsers,
      queryParameters: {'keyword': keyword, 'page': page, 'per_page': perPage},
    );
  }

  /// GET /api/feeds/discovery: popular hashtags and recommended travelers.
  Future<dynamic> getDiscovery() async {
    return _client.get(ApiConstants.feedsDiscovery);
  }

  /// GET /api/me/profile: reads daily post XP quota fields defensively.
  Future<dynamic> getMyProfile() async {
    return _client.get(ApiConstants.meProfile);
  }
}

final feedsApiServiceProvider = Provider<FeedsApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return FeedsApiService(apiClient);
});
