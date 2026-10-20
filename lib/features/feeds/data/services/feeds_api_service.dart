import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';

class FeedsApiService {
  final ApiClient _client;

  FeedsApiService(this._client);

  Future<dynamic> getPosts({
    int page = 1,
    int perPage = 15,
    String? search,
    String? userId,
    String? destinationId,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (search != null && search.isNotEmpty) {
      params['search'] = search;
    }
    if (userId != null && userId.isNotEmpty) {
      params['user_id'] = userId;
    }
    if (destinationId != null && destinationId.isNotEmpty) {
      params['destination_id'] = destinationId;
    }
    return _client.get(ApiConstants.posts, queryParameters: params);
  }

  Future<dynamic> getPostById(String id) async {
    return _client.get('${ApiConstants.posts}/$id');
  }

  Future<dynamic> createPost({
    required String userId,
    required String destinationId,
    required String caption,
    http.MultipartFile? imageFile,
    String? imageFilePath,
    List<int>? imageBytes,
    String? imageFileName,
  }) async {
    final fields = <String, String>{
      'user_id': userId,
      'destination_id': destinationId,
      'caption': caption,
    };
    final files = <http.MultipartFile>[];
    if (imageFile != null) {
      files.add(imageFile);
    } else if (imageBytes != null) {
      files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageFileName ?? 'post.jpg',
        ),
      );
    } else if (imageFilePath != null && imageFilePath.isNotEmpty) {
      files.add(await http.MultipartFile.fromPath('image', imageFilePath));
    }
    return _client.postMultipart(
      ApiConstants.posts,
      fields: fields,
      files: files.isNotEmpty ? files : null,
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
    int perPage = 15,
    String? search,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (search != null && search.isNotEmpty) {
      params['search'] = search;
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
      body: {
        'user_id': userId,
        'comment': comment,
      },
    );
  }

  Future<dynamic> getLikedPosts({
    int page = 1,
    int perPage = 15,
  }) async {
    return _client.get(
      ApiConstants.likedPosts,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );
  }

  Future<dynamic> getSavedPosts({
    int page = 1,
    int perPage = 15,
  }) async {
    return _client.get(
      ApiConstants.savedPosts,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );
  }

  Future<dynamic> deletePost(String id) async {
    return _client.delete('${ApiConstants.posts}/$id');
  }
}

final feedsApiServiceProvider = Provider<FeedsApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return FeedsApiService(apiClient);
});
