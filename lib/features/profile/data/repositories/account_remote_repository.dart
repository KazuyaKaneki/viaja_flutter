import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/utils/server_date_label.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/multipart_file_helper.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';

/// The signed-in user's own profile, gallery and featured badges.
class AccountRemoteRepository {
  final ApiClient _client;

  AccountRemoteRepository(this._client);

  /// Absolute URL for a server file path such as `/storage/posts/a.jpg`.
  String resolveUrl(String path) => resolveServerUrl(path, _client.baseUrl);

  RemoteProfile _profile(Object? response) {
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Respons profil tidak dikenali');
    }
    final profile = RemoteProfile.fromJson(response);
    return profile.copyWith(
      avatarPath: profile.avatarPath == null
          ? null
          : resolveUrl(profile.avatarPath!),
      coverPath: profile.coverPath == null
          ? null
          : resolveUrl(profile.coverPath!),
    );
  }

  Future<RemoteProfile> fetchProfile() async {
    return _profile(await _client.get(ApiConstants.meProfile));
  }

  Future<UserProgress> fetchProgress() async {
    final response = await _client.get(ApiConstants.gamificationProgress);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons progres tidak dikenali');
    }
    return UserProgress.fromApi(data);
  }

  /// PUT /api/me/profile with the fields the server accepts.
  Future<RemoteProfile> updateProfile({
    required String name,
    required String username,
    required String bio,
    required String phone,
    required String domicile,
  }) async {
    final response = await _client.put(
      ApiConstants.meProfile,
      body: {
        'name': name,
        'username': username,
        'bio': bio,
        'phone': phone,
        'domicile': domicile,
      },
    );
    return _profile(response);
  }

  static Future<http.MultipartFile> _file(
    String field, {
    String? filePath,
    List<int>? bytes,
    String? fileName,
  }) async {
    if (bytes != null) {
      return http.MultipartFile.fromBytes(
        field,
        bytes,
        filename: fileName ?? '$field.jpg',
      );
    }
    if (filePath == null || filePath.isEmpty) {
      throw ArgumentError('Tidak ada file untuk diunggah');
    }
    return multipartFileFromPathOrWeb(field, filePath, filename: fileName);
  }

  /// POST /api/me/avatar (multipart `avatar`).
  Future<RemoteProfile> uploadAvatar({
    String? filePath,
    List<int>? bytes,
    String? fileName,
  }) async {
    final file = await _file(
      'avatar',
      filePath: filePath,
      bytes: bytes,
      fileName: fileName,
    );
    return _profile(
      await _client.postMultipart(
        ApiConstants.meAvatar,
        fields: const {},
        files: [file],
      ),
    );
  }

  /// DELETE /api/me/avatar.
  Future<RemoteProfile> deleteAvatar() async {
    return _profile(await _client.delete(ApiConstants.meAvatar));
  }

  /// POST /api/me/cover (multipart `cover`).
  Future<RemoteProfile> uploadCover({
    String? filePath,
    List<int>? bytes,
    String? fileName,
  }) async {
    final file = await _file(
      'cover',
      filePath: filePath,
      bytes: bytes,
      fileName: fileName,
    );
    return _profile(
      await _client.postMultipart(
        ApiConstants.meCover,
        fields: const {},
        files: [file],
      ),
    );
  }

  /// PUT /api/me/badges/featured with server badge ids (e.g. `['3']`).
  Future<RemoteProfile> setFeaturedBadges(List<String> badgeIds) async {
    return _profile(
      await _client.put(
        ApiConstants.meFeaturedBadges,
        body: {'badge_ids': badgeIds},
      ),
    );
  }

  ProfilePhoto parsePhoto(Map<String, dynamic> json) {
    final likes = json['likes_count'];
    final image = json['image_path']?.toString() ?? '';
    return ProfilePhoto(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Tidak ada judul',
      location: json['location']?.toString() ?? 'Tidak ada lokasi',
      date: serverDateLabel(json['date']?.toString() ?? ''),
      likesCount: likes is num ? likes.toInt() : int.tryParse('$likes') ?? 0,
      imagePath: resolveUrl(image),
      categoryTag: json['category_tag']?.toString() ?? 'Tidak ada kategori',
      caption: json['caption']?.toString() ?? '',
      isLikedByUser: json['is_liked_by_user'] == true,
    );
  }

  /// GET /api/me/photos, newest first.
  /// POST /api/me/change-password. Throws [ApiException] with the server's
  /// message (for example a wrong current password).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.post(
      ApiConstants.meChangePassword,
      body: {'current_password': currentPassword, 'new_password': newPassword},
    );
  }

  Future<List<ProfilePhoto>> fetchPhotos() async {
    final response = await _client.get(ApiConstants.mePhotos);
    final list = response is Map<String, dynamic> && response['data'] is List
        ? response['data'] as List
        : const [];
    final photos = [
      for (final item in list.whereType<Map<String, dynamic>>())
        parsePhoto(item),
    ];
    return [
      for (var i = 0; i < photos.length; i++)
        i == 0 ? photos[i].copyWith(isMain: true) : photos[i],
    ];
  }

  /// GET /api/me/visited-destinations, newest first.
  Future<List<VisitedDestinationItem>> fetchVisitedDestinations() async {
    final response = await _client.get(ApiConstants.meVisitedDestinations);
    final list = response is Map<String, dynamic> && response['data'] is List
        ? response['data'] as List
        : const [];
    String text(Object? value) => value?.toString().trim() ?? '';
    return [
      for (final item in list.whereType<Map<String, dynamic>>())
        if (text(item['name']).isNotEmpty)
          VisitedDestinationItem(
            name: text(item['name']),
            region: text(item['region']),
            date: serverDateLabel(text(item['date'])),
            category: text(item['category']).isEmpty
                ? 'Destinasi'
                : text(item['category']),
            imagePath: text(item['image_path']).isEmpty
                ? ''
                : resolveUrl(text(item['image_path'])),
          ),
    ];
  }

  /// POST /api/me/photos (multipart `image`).
  Future<ProfilePhoto> uploadPhoto({
    String? filePath,
    List<int>? bytes,
    String? fileName,
    String? caption,
  }) async {
    final file = await _file(
      'image',
      filePath: filePath,
      bytes: bytes,
      fileName: fileName,
    );
    final response = await _client.postMultipart(
      ApiConstants.mePhotos,
      fields: {
        if (caption != null && caption.trim().isNotEmpty)
          'caption': caption.trim(),
      },
      files: [file],
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons foto tidak dikenali');
    }
    return parsePhoto(data);
  }

  /// DELETE /api/me/photos/{id}.
  Future<void> deletePhoto(String photoId) async {
    await _client.delete(ApiConstants.mePhoto(photoId));
  }

  /// POST /api/photos/{id}/like.
  Future<({bool isLiked, int likesCount})> togglePhotoLike(String photoId) async {
    final response = await _client.post(ApiConstants.photoLike(photoId));
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is Map<String, dynamic>) {
      final likes = data['likes_count'];
      return (
        isLiked: data['is_liked'] == true,
        likesCount: likes is num ? likes.toInt() : int.tryParse('$likes') ?? 0,
      );
    }
    throw const FormatException('Respons like foto tidak dikenali');
  }

  /// DELETE /api/me with `{password}` to permanently delete the account.
  Future<void> deleteAccount({required String password}) async {
    await _client.delete(ApiConstants.meAccount, body: {'password': password});
  }
}

final accountRemoteRepositoryProvider = Provider<AccountRemoteRepository>((
  ref,
) {
  return AccountRemoteRepository(ref.watch(apiClientProvider));
});
