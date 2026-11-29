import 'package:viaja_app/core/network/api_constants.dart';

class AppShareLinks {
  const AppShareLinks._();

  static const String androidPackageId = 'com.vivid.viaja';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$androidPackageId';

  static String get _baseUrl {
    final base = ApiConstants.baseUrl.trim();
    if (base.isEmpty) return 'https://pbl2601ikd04.informatikapolines.id';
    return base.endsWith('/') ? base.substring(0, base.length - 1) : base;
  }

  static String _cleanSegment(String value) =>
      value.trim().replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '');

  static String feedPost(String postId) =>
      '$_baseUrl/share/feeds/${_cleanSegment(postId)}';

  static String userProfile(String username) =>
      '$_baseUrl/share/u/${_cleanSegment(username)}';

  static String destination(String idOrSlug) =>
      '$_baseUrl/share/destinations/${_cleanSegment(idOrSlug)}';

  static String event(String eventId) =>
      '$_baseUrl/share/events/${_cleanSegment(eventId)}';
}
