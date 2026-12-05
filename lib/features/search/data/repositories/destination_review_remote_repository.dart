import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/multipart_file_helper.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';

/// Reviews of one destination as GET /api/destinations/{id}/reviews sends
/// them; [averageRating] is null while nobody has reviewed it.
class ServerReviewSummary {
  final double? averageRating;
  final int reviewsCount;
  final List<DestinationReview> reviews;
  final DestinationReview? myReview;
  final bool hasNextPage;

  const ServerReviewSummary({
    required this.averageRating,
    required this.reviewsCount,
    required this.reviews,
    this.myReview,
    this.hasNextPage = false,
  });
}

class DestinationReviewServerMapper {
  const DestinationReviewServerMapper._();

  static const String defaultAvatar = AvatarPaths.neutral;

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static double _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}') ?? 0;

  /// "Baru saja", "5 menit lalu", "3 hari lalu", ... then "12 Okt 2026".
  static String relativeDate(DateTime time, DateTime now) {
    final age = now.difference(time);
    if (age.inMinutes < 1) return 'Baru saja';
    if (age.inHours < 1) return '${age.inMinutes} menit lalu';
    if (age.inDays < 1) return '${age.inHours} jam lalu';
    if (age.inDays < 7) return '${age.inDays} hari lalu';
    if (age.inDays < 30) return '${age.inDays ~/ 7} minggu lalu';
    return '${time.day} ${_months[time.month - 1]} ${time.year}';
  }

  static String _same(String url) => url;

  /// [resolveUrl] turns server file URLs into ones the phone can load.
  static DestinationReview review(
    Map<String, dynamic> json, {
    required String destinationId,
    required DateTime now,
    String Function(String url) resolveUrl = _same,
  }) {
    final createdAt = DateTime.tryParse(_text(json['created_at']))?.toLocal();
    final avatar = _text(json['author_avatar']);
    final author = _text(json['author_name']);
    return DestinationReview(
      id: _text(json['id']),
      destinationId: destinationId,
      author: author.isEmpty ? 'Penjelajah' : author,
      avatarPath: resolveUrl(AvatarPaths.of(avatar)),
      dateLabel: createdAt == null ? '' : relativeDate(createdAt, now),
      rating: _double(json['rating']),
      message: _text(json['comment']),
      photos: [
        for (final photo in (json['photos'] as List? ?? const []))
          if (_text(photo).isNotEmpty) resolveUrl(_text(photo)),
      ],
      isCurrentUser: json['is_mine'] == true,
      authorLevel: _text(json['author_level']),
    );
  }

  static ServerReviewSummary summary(
    Map<String, dynamic> json, {
    required String destinationId,
    required DateTime now,
    String Function(String url) resolveUrl = _same,
  }) {
    final average = json['average_rating'];
    final mine = json['my_review'];
    return ServerReviewSummary(
      averageRating: average == null ? null : _double(average),
      reviewsCount: _double(json['reviews_count']).toInt(),
      reviews: [
        for (final item in (json['reviews'] as List? ?? const []))
          if (item is Map<String, dynamic>)
            review(
              item,
              destinationId: destinationId,
              now: now,
              resolveUrl: resolveUrl,
            ),
      ],
      myReview: mine is Map<String, dynamic>
          ? review(
              mine,
              destinationId: destinationId,
              now: now,
              resolveUrl: resolveUrl,
            )
          : null,
      hasNextPage:
          (json['current_page'] as num? ?? 1) <
          (json['last_page'] as num? ?? 1),
    );
  }
}

class DestinationReviewRemoteRepository {
  final ApiClient _client;
  final DateTime Function() _now;

  DestinationReviewRemoteRepository(this._client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<ServerReviewSummary> fetch({
    required int serverDestinationId,
    required String destinationId,
    int page = 1,
  }) async {
    final response = await _client.get(
      ApiConstants.destinationReviews('$serverDestinationId'),
      queryParameters: {'page': page, 'per_page': 10},
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons ulasan tidak dikenali');
    }
    return DestinationReviewServerMapper.summary(
      data,
      destinationId: destinationId,
      now: _now(),
      resolveUrl: _resolveUrl,
    );
  }

  /// Writes or updates the user's review with files picked from the phone.
  Future<DestinationReview> submit({
    required int serverDestinationId,
    required String destinationId,
    required double rating,
    required String comment,
    List<String> photos = const [],
  }) async {
    final path = ApiConstants.destinationReviews('$serverDestinationId');
    final fields = {'rating': rating.round().toString(), 'comment': comment};
    final dynamic response;
    if (photos.isEmpty) {
      response = await _client.post(path, body: fields);
    } else {
      response = await _client.postMultipart(
        path,
        fields: fields,
        files: [for (final photo in photos) await _photoFile(photo)],
      );
    }
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons ulasan tidak dikenali');
    }
    return DestinationReviewServerMapper.review(
      data,
      destinationId: destinationId,
      now: _now(),
      resolveUrl: _resolveUrl,
    );
  }

  /// Deletes the signed-in user's review (or specific [reviewId]) on server.
  Future<void> deleteReview({
    required int serverDestinationId,
    String? reviewId,
  }) async {
    final hasReviewId = reviewId != null && int.tryParse(reviewId) != null;
    final path = hasReviewId
        ? ApiConstants.destinationReviewById('$serverDestinationId', reviewId)
        : ApiConstants.destinationReviews('$serverDestinationId');
    await _client.delete(path);
  }

  String _resolveUrl(String url) => resolveServerUrl(url, _client.baseUrl);

  static Future<http.MultipartFile> _photoFile(String photo) async {
    if (AppImagePath.isAsset(photo)) {
      final bytes = await rootBundle.load(photo);
      return http.MultipartFile.fromBytes(
        'photos[]',
        bytes.buffer.asUint8List(),
        filename: photo.split('/').last,
      );
    }
    return multipartFileFromPathOrWeb('photos[]', photo);
  }
}

final destinationReviewRemoteRepositoryProvider =
    Provider<DestinationReviewRemoteRepository>((ref) {
      return DestinationReviewRemoteRepository(ref.watch(apiClientProvider));
    });
