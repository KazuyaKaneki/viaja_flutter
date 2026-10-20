class ApiConstants {
  static const String defaultBaseUrl = 'http://127.0.0.1:8000';
  static const String emulatorBaseUrl = 'http://10.0.2.2:8000';

  static String baseUrl = defaultBaseUrl;

  static const String dashboard = '/api/dashboard';
  static const String dashboardSummary = '/api/dashboard/summary';
  static const String featuresSummary = '/api/dashboard/features-summary';

  static const String categories = '/api/categories';
  static const String destinations = '/api/destinations';
  static const String missions = '/api/missions';
  static const String posts = '/api/posts';
  static const String users = '/api/users';
  static const String postComments = '/api/post-comments';

  static const String events = '/api/events';
  static const String activeEvent = '/api/events/active';
  static const String activeEventLeaderboard = '/api/events/leaderboard';

  static const String likedPosts = '/api/me/liked-posts';
  static const String savedPosts = '/api/me/saved-posts';
  static const String favoriteDestinations = '/api/me/favorite-destinations';

  static String eventDetail(String id) => '/api/events/$id';
  static String eventDestinations(String id) => '/api/events/$id/destinations';
  static String eventCollect(String id) => '/api/events/$id/collect';
  static String eventLeaderboard(String id) => '/api/events/$id/leaderboard';

  static String missionCurrentStep(String missionId) =>
      '/api/missions/$missionId/steps/current';
  static String missionVerifyStep(String missionId) =>
      '/api/missions/$missionId/steps/verify';

  static String postLike(String postId) => '/api/posts/$postId/like';
  static String postSave(String postId) => '/api/posts/$postId/save';
  static String postCommentsList(String postId) =>
      '/api/posts/$postId/comments';
  static String destinationFavorite(String destinationId) =>
      '/api/destinations/$destinationId/favorite';
}
