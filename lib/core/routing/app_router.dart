import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/forgot_password_view.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/core/routing/route_arguments.dart';
import 'package:viaja_app/core/routing/viaja_transitions.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_empty_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_expedition_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scan_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_active_mission_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_briefing_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_mission_completed_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_navigation_view.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_photo_gallery_view.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_add_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_post_detail_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_report_user_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_story_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_notifications_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_search_view.dart';
import 'package:viaja_app/features/home/presentation/views/laporan_masalah_view.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/camera_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/notification_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';
import 'package:viaja_app/features/journey/presentation/views/journey_view.dart';
import 'package:viaja_app/features/mission_history/presentation/views/mission_history_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/splash_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_contribution_review_view.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_curation_queue_view.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_destination_review_view.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/views/change_password_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_application_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_detail_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_manage_participants_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_map_picker_page.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_destinations_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_missions_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_profile_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/views/gallery_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_feed_activity_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_reviews_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/search/presentation/views/write_review_view.dart';
import 'package:viaja_app/features/streak/presentation/views/streak_view.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyEmail = '/verify-email';
  static const String forgotPassword = '/forgot-password';
  static const String locationPermission = '/permissions/location';
  static const String cameraPermission = '/permissions/camera';
  static const String notificationPermission = '/permissions/notification';

  static const String home = '/home';
  static const String exploration = '/exploration';
  static const String missions = '/missions';
  static const String feeds = '/feeds';
  static const String profile = '/profile';

  static const String events = '/events';
  static const String eventPrize = '/events/prize';
  static const String eventLeaderboard = '/events/leaderboard';
  static const String eventScan = '/events/scan';
  static const String notifications = '/notifications';
  static const String feedsNotifications = '/feeds/notifications';
  static const String feedsSearch = '/feeds/search';
  static const String followers = '/followers';
  static const String streak = '/streak';
  static const String journey = '/journey';
  static const String missionHistory = '/mission-history';
  static const String badges = '/profile/badges';
  static const String changePassword = '/profile/change-password';
  static const String contributor = '/contributor';
  static const String search = '/search';
  static const String scanQr = '/scan-qr';
  static const String laporanMasalah = '/laporan-masalah';

  // Profile pages.
  static const String profileEdit = '/profile/edit';
  static const String profileGallery = '/profile/gallery';
  static const String profileFeedActivity = '/profile/feed-activity';

  // Feed pages.
  static const String feedCreate = '/feeds/create';
  static const String feedAddStory = '/feeds/add-story';
  static const String feedStory = '/feeds/story';
  static const String feedReportPost = '/feeds/report-post';
  static const String feedReportUser = '/feeds/report-user';

  // Exploration pages.
  static const String explorationActiveMission = '/exploration/active-mission';
  static const String explorationMissionBriefing =
      '/exploration/mission-briefing';
  static const String explorationNavigation = '/exploration/navigation';
  static const String explorationMissionCompleted =
      '/exploration/mission-completed';
  static const String explorationPhotoGallery = '/exploration/photo-gallery';

  // Event pages.
  static const String eventScanner = '/events/scanner';

  // Admin curation pages.
  static const String adminCuration = '/admin/curation';
  static const String adminDestinationReview = '/admin/destination-review';
  static const String adminContributionReview = '/admin/contribution-review';

  // Destination reviews.
  static const String writeReview = '/reviews/write';
  static const String destinationReviews = '/reviews';

  // Contributor pages.
  static const String contributorApplication = '/contributor/application';
  static const String contributorDestinations = '/contributor/destinations';
  static const String contributorEvents = '/contributor/events';
  static const String contributorMissions = '/contributor/missions';
  static const String contributorDestination = '/contributor/destination';
  static const String contributorDestinationForm =
      '/contributor/destination/form';
  static const String contributorEventForm = '/contributor/event/form';
  static const String contributorEventParticipants =
      '/contributor/event/participants';
  static const String contributorMissionForm = '/contributor/mission/form';
  static const String contributorMapPicker = '/contributor/map-picker';

  /// Builds a location with only the non-empty query parameters.
  static String withQuery(String path, Map<String, String?> parameters) {
    final query = <String, String>{};
    parameters.forEach((key, value) {
      if (value != null && value.isNotEmpty) query[key] = value;
    });
    if (query.isEmpty) return path;
    return Uri(path: path, queryParameters: query).toString();
  }

  static String feedPost(String id) => '/posts/${Uri.encodeComponent(id)}';
  static String userProfile(String username) =>
      '/u/${Uri.encodeComponent(username)}';
  static String destination(String id) =>
      '/destinations/${Uri.encodeComponent(id)}';
  static String eventDetail(String id) => '/events/${Uri.encodeComponent(id)}';

  static String tabPath(int index) => switch (index) {
    1 => exploration,
    2 => missions,
    3 => feeds,
    4 => profile,
    _ => home,
  };
}

class _SessionRouterRefresh extends ChangeNotifier {
  _SessionRouterRefresh(ProviderContainer container) {
    _sub = container.listen<AsyncValue<UserSession>>(
      sessionProvider,
      (_, _) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AsyncValue<UserSession>> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

class AppRouterController {
  AppRouterController({
    required ProviderContainer container,
    required GlobalKey<NavigatorState> navigatorKey,
  }) : _refresh = _SessionRouterRefresh(container) {
    final initial = _resolveInitialLocation();
    router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: initial,
      refreshListenable: _refresh,
      redirect: (context, state) {
        final session = container.read(sessionProvider).value;
        final loggedIn =
            session != null && session.isLoggedIn && session.hasAccessToken;
        final location = state.matchedLocation;

        const authPaths = {
          AppRoutes.splash,
          AppRoutes.onboarding,
          AppRoutes.welcome,
          AppRoutes.login,
          AppRoutes.register,
          AppRoutes.verifyEmail,
          AppRoutes.forgotPassword,
        };

        if (!loggedIn) {
          if (location == '/' || location.isEmpty) {
            return (session != null && session.hasSeenOnboarding)
                ? AppRoutes.welcome
                : AppRoutes.splash;
          }
          if (!authPaths.contains(location)) {
            if (location.startsWith('/share/') ||
                location.startsWith('/posts/') ||
                location.startsWith('/u/') ||
                location.startsWith('/destinations/') ||
                location.startsWith('/events/')) {
              _pendingLocation = state.uri.toString();
            }
            return (session != null && session.hasSeenOnboarding)
                ? AppRoutes.welcome
                : AppRoutes.splash;
          }
          return null;
        }

        if (_pendingLocation != null) {
          final target = _pendingLocation!;
          _pendingLocation = null;
          return target;
        }

        if (location == '/' ||
            location == AppRoutes.splash ||
            location == AppRoutes.welcome ||
            location == AppRoutes.login ||
            location == AppRoutes.register) {
          return session.hasCompletedPermissions
              ? AppRoutes.home
              : AppRoutes.locationPermission;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.fadeThrough(),
            child: const SplashView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.fadeThrough(),
            child: const OnboardingView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.welcome,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.fadeThrough(),
            child: const WelcomeView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.login,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.fadeThrough(),
            child: const LoginView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.register,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.fadeThrough(),
            child: const RegisterView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.verifyEmail,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.forward(),
            child: VerifyEmailView(
              email: state.uri.queryParameters['email'] ?? '',
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.forward(),
            child: const ForgotPasswordView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.locationPermission,
          builder: (_, _) => const LocationPermissionView(),
        ),
        GoRoute(
          path: AppRoutes.cameraPermission,
          builder: (_, _) => const CameraPermissionView(),
        ),
        GoRoute(
          path: AppRoutes.notificationPermission,
          builder: (_, _) => const NotificationPermissionView(),
        ),
        GoRoute(
          path: AppRoutes.home,
          pageBuilder: (_, _) => const NoTransitionPage<void>(
            key: ValueKey('main-tabs-shell'),
            child: MainNavigationScaffold(routeTabIndex: 0),
          ),
        ),
        GoRoute(
          path: AppRoutes.exploration,
          pageBuilder: (_, _) => const NoTransitionPage<void>(
            key: ValueKey('main-tabs-shell'),
            child: MainNavigationScaffold(routeTabIndex: 1),
          ),
        ),
        GoRoute(
          path: AppRoutes.missions,
          pageBuilder: (_, _) => const NoTransitionPage<void>(
            key: ValueKey('main-tabs-shell'),
            child: MainNavigationScaffold(routeTabIndex: 2),
          ),
        ),
        GoRoute(
          path: AppRoutes.feeds,
          pageBuilder: (_, _) => const NoTransitionPage<void>(
            key: ValueKey('main-tabs-shell'),
            child: MainNavigationScaffold(routeTabIndex: 3),
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          pageBuilder: (_, _) => const NoTransitionPage<void>(
            key: ValueKey('main-tabs-shell'),
            child: MainNavigationScaffold(routeTabIndex: 4),
          ),
        ),
        GoRoute(
          path: '/posts/:id',
          builder: (_, state) {
            final openComments =
                state.uri.queryParameters['open_comments'] == '1';
            final highlightCommentId =
                state.uri.queryParameters['highlight_comment_id'];
            return FeedPostDetailView(
              postId: state.pathParameters['id'] ?? '',
              openComments: openComments,
              highlightCommentId: highlightCommentId,
            );
          },
        ),
        GoRoute(
          path: '/u/:username',
          builder: (context, state) {
            final targetId = state.pathParameters['username'] ?? '';
            final sessionUserId = container.read(sessionProvider).value?.userId;
            final isSelf =
                targetId == 'kamu' ||
                (sessionUserId != null && targetId == sessionUserId);
            return isSelf
                ? const ProfileMainView()
                : FeedOtherUserProfileView(userId: targetId);
          },
        ),
        GoRoute(
          path: '/destinations/:id',
          builder: (_, state) => DestinationDetailView(
            destinationId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/share/feeds/:id',
          builder: (_, state) {
            final openComments =
                state.uri.queryParameters['open_comments'] == '1';
            final highlightCommentId =
                state.uri.queryParameters['highlight_comment_id'];
            return FeedPostDetailView(
              postId: state.pathParameters['id'] ?? '',
              openComments: openComments,
              highlightCommentId: highlightCommentId,
            );
          },
        ),
        GoRoute(
          path: '/share/u/:username',
          builder: (context, state) {
            final targetId = state.pathParameters['username'] ?? '';
            final sessionUserId = container.read(sessionProvider).value?.userId;
            final isSelf =
                targetId == 'kamu' ||
                (sessionUserId != null && targetId == sessionUserId);
            return isSelf
                ? const ProfileMainView()
                : FeedOtherUserProfileView(userId: targetId);
          },
        ),
        GoRoute(
          path: '/share/destinations/:id',
          builder: (_, state) => DestinationDetailView(
            destinationId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/share/events/:id',
          builder: (context, _) => _eventScreen(container),
        ),
        GoRoute(
          path: AppRoutes.events,
          builder: (context, _) => _eventScreen(container),
        ),
        GoRoute(
          path: AppRoutes.eventPrize,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.scaleFade(),
            child: const EventPrizeView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.eventLeaderboard,
          builder: (context, _) => eventLeaderboardPage(context),
        ),
        GoRoute(
          path: AppRoutes.eventScan,
          builder: (_, state) => EventScanView(
            locationId: state.uri.queryParameters['locationId'],
          ),
        ),
        GoRoute(
          path: '/events/:id',
          builder: (context, _) => _eventScreen(container),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (_, _) => const NotificationView(),
        ),
        GoRoute(
          path: AppRoutes.feedsNotifications,
          builder: (_, _) => const FeedsNotificationsView(),
        ),
        GoRoute(
          path: AppRoutes.feedsSearch,
          builder: (_, state) =>
              FeedsSearchView(initialQuery: state.uri.queryParameters['q']),
        ),
        GoRoute(
          path: AppRoutes.followers,
          builder: (_, state) {
            final tabName = state.uri.queryParameters['tab'];
            final initialTab = FollowTab.values.firstWhere(
              (tab) => tab.name == tabName,
              orElse: () => FollowTab.followers,
            );
            return FollowersView(
              initialTab: initialTab,
              profileUserId: state.uri.queryParameters['profileUserId'],
              followersCount: int.tryParse(
                state.uri.queryParameters['followersCount'] ?? '',
              ),
              followingCount: int.tryParse(
                state.uri.queryParameters['followingCount'] ?? '',
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.streak,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.scaleFade(),
            child: const StreakView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.journey,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.scaleFade(),
            child: const JourneyView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.missionHistory,
          builder: (_, _) => const MissionHistoryView(),
        ),
        GoRoute(
          path: AppRoutes.badges,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.scaleFade(),
            child: const BadgesListView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.changePassword,
          builder: (_, _) => const ChangePasswordView(),
        ),
        GoRoute(
          path: AppRoutes.contributor,
          builder: (_, _) => const ContributorProfileView(),
        ),
        GoRoute(
          path: AppRoutes.search,
          builder: (_, _) => const SearchEntryView(),
        ),
        GoRoute(
          path: AppRoutes.scanQr,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.modalSlideUp(),
            child: const ScanQrView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.laporanMasalah,
          builder: (_, state) {
            final extra = state.extra;
            return LaporanMasalahView(
              initialDestination: extra is ExplorationDestination
                  ? extra
                  : null,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.profileEdit,
          builder: (_, _) => const ProfileEditView(),
        ),
        GoRoute(
          path: AppRoutes.profileGallery,
          builder: (_, _) => const GalleryView(),
        ),
        GoRoute(
          path: AppRoutes.profileFeedActivity,
          builder: (_, state) {
            final typeName = state.uri.queryParameters['type'];
            final initialType = ProfileFeedActivityType.values.firstWhere(
              (type) => type.name == typeName,
              orElse: () => ProfileFeedActivityType.liked,
            );
            return ProfileFeedActivityView(initialType: initialType);
          },
        ),
        GoRoute(
          path: AppRoutes.feedCreate,
          pageBuilder: (context, state) {
            final extra = state.extra;
            final args = extra is FeedCreatePostArgs
                ? extra
                : const FeedCreatePostArgs();
            return buildViajaTransitionPage<void>(
              context: context,
              key: state.pageKey,
              config: const ViajaTransitionConfig.modalSlideUp(),
              child: FeedCreatePostView(
                initialDestinationName: args.initialDestinationName,
                initialLocation: args.initialLocation,
                initialSpot: args.initialSpot,
                initialImagePath: args.initialImagePath,
                initialCaption: args.initialCaption,
                initialMissionName: args.initialMissionName,
                initialXp: args.initialXp,
                initialBadge: args.initialBadge,
                awardPostXp: args.awardPostXp,
                missionServerId: args.missionServerId,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.feedAddStory,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.modalSlideUp(),
            child: const FeedAddStoryView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.feedStory,
          pageBuilder: (context, state) {
            final extra = state.extra;
            final args = extra is FeedStoryArgs ? extra : const FeedStoryArgs();
            final queryIndex = int.tryParse(
              state.uri.queryParameters['index'] ?? '',
            );
            return buildViajaTransitionPage<void>(
              context: context,
              key: state.pageKey,
              config: const ViajaTransitionConfig.scaleFade(),
              child: FeedStoryView(
                initialIndex: queryIndex ?? args.initialIndex,
                stories: args.stories,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.feedReportPost,
          redirect: (_, state) =>
              state.extra is FeedPost ? null : AppRoutes.feeds,
          builder: (_, state) =>
              FeedReportPostView(post: state.extra! as FeedPost),
        ),
        GoRoute(
          path: AppRoutes.feedReportUser,
          redirect: (_, state) =>
              state.extra is FeedOtherUserProfile ? null : AppRoutes.feeds,
          builder: (_, state) =>
              FeedReportUserView(profile: state.extra! as FeedOtherUserProfile),
        ),
        GoRoute(
          path: AppRoutes.explorationActiveMission,
          builder: (_, _) => const ExplorationActiveMissionView(),
        ),
        GoRoute(
          path: AppRoutes.explorationMissionBriefing,
          redirect: (_, state) => state.extra is ExplorationMissionBriefingArgs
              ? null
              : AppRoutes.exploration,
          builder: (_, state) {
            final args = state.extra! as ExplorationMissionBriefingArgs;
            return ExplorationMissionBriefingView(
              destination: args.destination,
              mission: args.mission,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.explorationNavigation,
          redirect: (_, state) => state.extra is ExplorationDestination
              ? null
              : AppRoutes.exploration,
          builder: (_, state) => ExplorationNavigationView(
            destination: state.extra! as ExplorationDestination,
          ),
        ),
        GoRoute(
          path: AppRoutes.explorationMissionCompleted,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.scaleFade(),
            child: const ExplorationMissionCompletedView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.explorationPhotoGallery,
          redirect: (_, state) => state.extra is ExplorationDestination
              ? null
              : AppRoutes.exploration,
          builder: (_, state) => ExplorationPhotoGalleryView(
            destination: state.extra! as ExplorationDestination,
          ),
        ),
        GoRoute(
          path: AppRoutes.eventScanner,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.modalSlideUp(),
            child: EventScannerView(
              locationId: state.uri.queryParameters['locationId'] ?? '',
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.adminCuration,
          builder: (_, state) => AdminCurationQueueView(
            initialTab:
                int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0,
          ),
        ),
        GoRoute(
          path: AppRoutes.adminDestinationReview,
          redirect: (_, state) => state.extra is AdminDestinationSubmission
              ? null
              : AppRoutes.adminCuration,
          builder: (_, state) => AdminDestinationReviewView(
            submission: state.extra! as AdminDestinationSubmission,
          ),
        ),
        GoRoute(
          path: AppRoutes.adminContributionReview,
          redirect: (_, state) => state.extra is AdminContributionReviewArgs
              ? null
              : AppRoutes.adminCuration,
          builder: (_, state) {
            final args = state.extra! as AdminContributionReviewArgs;
            return AdminContributionReviewView(
              event: args.event,
              mission: args.mission,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.writeReview,
          pageBuilder: (context, state) => buildViajaTransitionPage<void>(
            context: context,
            key: state.pageKey,
            config: const ViajaTransitionConfig.modalSlideUp(),
            child: WriteReviewView(
              destinationId: state.uri.queryParameters['destinationId'] ?? '',
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.destinationReviews,
          builder: (_, state) => DestinationReviewsView(
            destinationId: state.uri.queryParameters['destinationId'] ?? '',
          ),
        ),
        GoRoute(
          path: AppRoutes.contributorApplication,
          builder: (_, state) => ContributorApplicationView(
            initialName: state.uri.queryParameters['name'] ?? '',
            initialLocation: state.uri.queryParameters['location'] ?? '',
          ),
        ),
        GoRoute(
          path: AppRoutes.contributorDestinations,
          builder: (_, _) => const ContributorMyDestinationsView(),
        ),
        GoRoute(
          path: AppRoutes.contributorEvents,
          builder: (_, _) => const ContributorMyEventsView(),
        ),
        GoRoute(
          path: AppRoutes.contributorMissions,
          builder: (_, _) => const ContributorMyMissionsView(),
        ),
        GoRoute(
          path: AppRoutes.contributorDestination,
          redirect: (_, state) => state.extra is ContributorDestinationEntry
              ? null
              : AppRoutes.contributorDestinations,
          builder: (_, state) => ContributorDestinationDetailView(
            initialEntry: state.extra! as ContributorDestinationEntry,
          ),
        ),
        GoRoute(
          path: AppRoutes.contributorDestinationForm,
          builder: (_, state) {
            final extra = state.extra;
            return ContributorDestinationFormView(
              entry: extra is ContributorDestinationEntry ? extra : null,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.contributorEventForm,
          builder: (_, state) {
            final extra = state.extra;
            return ContributorEventFormView(
              event: extra is ContributorEvent ? extra : null,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.contributorEventParticipants,
          redirect: (_, state) => state.extra is ContributorEvent
              ? null
              : AppRoutes.contributorEvents,
          builder: (_, state) => ContributorManageParticipantsView(
            event: state.extra! as ContributorEvent,
          ),
        ),
        GoRoute(
          path: AppRoutes.contributorMissionForm,
          builder: (_, state) {
            final extra = state.extra;
            return ContributorAddMissionView(
              mission: extra is ContributorMission ? extra : null,
              initialDestinationId: int.tryParse(
                state.uri.queryParameters['destinationId'] ?? '',
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.contributorMapPicker,
          redirect: (_, state) => state.extra is ContributorMapPickerArgs
              ? null
              : AppRoutes.contributorDestinations,
          builder: (_, state) {
            final args = state.extra! as ContributorMapPickerArgs;
            return ContributorMapPickerPage(
              title: args.title,
              selected: args.selected,
              startCenter: args.startCenter,
              otherPoints: args.otherPoints,
              radiusMeters: args.radiusMeters,
              searchBar: args.searchBar,
            );
          },
        ),
      ],
    );
  }

  final _SessionRouterRefresh _refresh;
  late final GoRouter router;
  String? _pendingLocation;

  static Widget _eventScreen(ProviderContainer container) {
    final eventState = container.read(eventViewModelProvider);
    final variant = container.read(eventPageVariantProvider);
    if (!eventState.hasEvent) return const EventEmptyView();
    return variant == EventPageVariant.expedition
        ? const EventExpeditionView()
        : const EventView();
  }

  static String _resolveInitialLocation() {
    if (!kIsWeb) return AppRoutes.home;
    final path = Uri.base.path;
    if (path.startsWith('/app')) {
      final sub = path.substring(4);
      if (sub.isNotEmpty && sub != '/') {
        final query = Uri.base.hasQuery ? '?${Uri.base.query}' : '';
        return '$sub$query';
      }
    }
    return AppRoutes.home;
  }

  void dispose() {
    _refresh.dispose();
    router.dispose();
  }
}
