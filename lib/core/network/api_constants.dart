import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String defaultBaseUrl =
      'https://pbl2601ikd04.informatikapolines.id';
  static const String emulatorBaseUrl =
      'https://pbl2601ikd04.informatikapolines.id';
  static const String definedBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://pbl2601ikd04.informatikapolines.id',
  );

  static String resolveBaseUrl({
    String defined = definedBaseUrl,
    bool isWeb = kIsWeb,
    TargetPlatform? platform,
  }) {
    if (defined.isNotEmpty) return defined;
    if (!isWeb &&
        (platform ?? defaultTargetPlatform) == TargetPlatform.android) {
      return emulatorBaseUrl;
    }
    return defaultBaseUrl;
  }

  static String baseUrl = resolveBaseUrl();

  /// Why a release build cannot talk to the server, or null when it can.
  /// Release APKs must be built with
  /// `--dart-define=API_BASE_URL=https://…`; the local fallbacks above only
  /// make sense on a developer machine.
  static String? releaseConfigError({
    String defined = definedBaseUrl,
    bool isRelease = kReleaseMode,
  }) {
    if (!isRelease) return null;
    final effectiveUrl = defined.trim();
    if (effectiveUrl.isEmpty) {
      return 'API_BASE_URL wajib diatur untuk build rilis.';
    }
    final uri = Uri.tryParse(effectiveUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Alamat server harus memakai https (sekarang: $effectiveUrl).';
    }
    return null;
  }

  static const String dashboard = '/api/dashboard';
  static const String dashboardSummary = '/api/dashboard/summary';
  static const String featuresSummary = '/api/dashboard/features-summary';

  static const String authLogin = '/api/auth/login';
  static const String authRegister = '/api/auth/register';
  static const String authVerifyOtp = '/api/auth/verify-otp';
  static const String authResendOtp = '/api/auth/resend-otp';
  static const String authForgotPassword = '/api/auth/forgot-password';
  static const String authResetPassword = '/api/auth/reset-password';
  static const String authLogout = '/api/auth/logout';

  static const String meProfile = '/api/me/profile';
  static const String meAccount = '/api/me';
  static const String meChangePassword = '/api/me/change-password';
  static const String meAvatar = '/api/me/avatar';
  static const String meCover = '/api/me/cover';
  static const String mePhotos = '/api/me/photos';
  static const String meVisitedDestinations = '/api/me/visited-destinations';
  static String photoLike(String photoId) => '/api/photos/$photoId/like';
  static const String gamificationProgress = '/api/gamification/progress';
  static const String gamificationCheckIn = '/api/gamification/check-in';
  static const String gamificationValidateQr = '/api/gamification/validate-qr';
  static const String gamificationCheckIns = '/api/gamification/check-ins';
  static const String gamificationStreak = '/api/gamification/streak';
  static const String gamificationJourney = '/api/gamification/journey';
  static const String meMissionHistory = '/api/me/mission-history';
  static const String meNotifications = '/api/me/notifications';
  static const String meNotificationsReadAll = '/api/me/notifications/read-all';
  static const String meDeviceTokens = '/api/me/device-tokens';
  static const String gamificationLeague = '/api/gamification/league';
  static const String gamificationDailyMissions =
      '/api/gamification/daily-missions';
  static const String gamificationQuests = '/api/gamification/quests';
  static const String badges = '/api/badges';
  static const String meBadges = '/api/me/badges';
  static const String meFeaturedBadges = '/api/me/badges/featured';

  static const String categories = '/api/categories';
  static const String facilities = '/api/facilities';
  static const String destinations = '/api/destinations';
  static const String missions = '/api/missions';
  static const String posts = '/api/posts';
  static const String stories = '/api/stories';
  static String storyView(String id) => '$stories/$id/view';
  static const String users = '/api/users';
  static const String postComments = '/api/post-comments';

  static const String events = '/api/events';
  static const String activeEvent = '/api/events/active';
  static const String upcomingEvent = '/api/events/upcoming';
  static const String recentFinishedEvent = '/api/events/recent-finished';
  static const String activeEventLeaderboard = '/api/events/leaderboard';
  static const String eventValidateCode = '/api/events/validate-code';

  static const String likedPosts = '/api/me/liked-posts';
  static const String savedPosts = '/api/me/saved-posts';
  static const String favoriteDestinations = '/api/me/favorite-destinations';
  static const String meBlockedUsers = '/api/me/blocked-users';
  static const String meReports = '/api/me/reports';
  static String userBlock(String id) => '/api/users/$id/block';
  static String postShare(String id) => '/api/posts/$id/share';
  static String commentById(String id) => '/api/comments/$id';
  static String meNotification(String id) => '/api/me/notifications/$id';
  static String destinationReviewById(String destinationId, String reviewId) =>
      '/api/destinations/$destinationId/reviews/$reviewId';

  static const String searchUsers = '/api/search/users';
  static const String searchDestinations = '/api/search/destinations';
  static const String searchKeywords = '/api/search/keywords';
  static const String geoSearch = '/api/geo/search';
  static const String feedsDiscovery = '/api/feeds/discovery';

  static String eventDetail(String id) => '/api/events/$id';
  static String eventDestinations(String id) => '/api/events/$id/destinations';
  static String eventJoin(String id) => '/api/events/$id/join';
  static String eventCollect(String id) => '/api/events/$id/collect';
  static String eventLeaderboard(String id) => '/api/events/$id/leaderboard';
  static String eventClaimBonus(String id) => '/api/events/$id/claim-bonus';

  static String missionCurrentStep(String missionId) =>
      '/api/missions/$missionId/steps/current';
  static String missionVerifyStep(String missionId) =>
      '/api/missions/$missionId/steps/verify';
  static String missionVerifyPhoto(String missionId) =>
      '/api/missions/$missionId/steps/verify-photo';
  static String dailyMissionClaim(String id) =>
      '/api/gamification/daily-missions/$id/claim';
  static String missionProgress(String missionId) =>
      '/api/missions/$missionId/progress';

  static String mePhoto(String photoId) => '/api/me/photos/$photoId';

  static String postLike(String postId) => '/api/posts/$postId/like';
  static String postSave(String postId) => '/api/posts/$postId/save';
  static String postCommentsList(String postId) =>
      '/api/posts/$postId/comments';
  static String userFollow(String userId) => '/api/users/$userId/follow';
  static String userFollowers(String userId) => '/api/users/$userId/followers';
  static String userFollowing(String userId) => '/api/users/$userId/following';
  static String userProfile(String userId) => '/api/users/$userId/profile';
  static String destinationFavorite(String destinationId) =>
      '/api/destinations/$destinationId/favorite';
  static String meNotificationRead(String notificationId) =>
      '/api/me/notifications/$notificationId/read';
  static String destinationReviews(String destinationId) =>
      '/api/destinations/$destinationId/reviews';

  static const String contributorDestinations = '/api/contributor/destinations';
  static const String contributorApplication = '/api/contributor-application';
  static const String contributorEvents = '/api/contributor/events';
  static const String contributorMissions = '/api/contributor/missions';
  static const String contributorUploads = '/api/contributor/uploads';
  static String contributorDestination(int id) =>
      '/api/contributor/destinations/$id';
  static String contributorSubmission(int id) =>
      '/api/contributor/submissions/$id';
  static String contributorEvent(int id) => '/api/contributor/events/$id';
  static String contributorEventParticipants(int id) =>
      '/api/contributor/events/$id/participants';
  static String contributorMission(int id) => '/api/contributor/missions/$id';

  static const String destinationSubmissions = '/api/destination-submissions';
  static String destinationSubmission(int id) =>
      '/api/destination-submissions/$id';
  static String approveDestinationSubmission(int id) =>
      '/api/destination-submissions/$id/approve';
  static String rejectDestinationSubmission(int id) =>
      '/api/destination-submissions/$id/reject';
  static const String contributionsPending = '/api/contributions/pending';
  static String approveContributionEvent(int id) =>
      '/api/contributions/events/$id/approve';
  static String rejectContributionEvent(int id) =>
      '/api/contributions/events/$id/reject';
  static String approveContributionMission(int id) =>
      '/api/contributions/missions/$id/approve';
  static String rejectContributionMission(int id) =>
      '/api/contributions/missions/$id/reject';

  static const String issueReports = '/api/reports/issues';
  static const String reportPosts = '/api/reports/posts';
  static const String reportUsers = '/api/reports/users';
}
