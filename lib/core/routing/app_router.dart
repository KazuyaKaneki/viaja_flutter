import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/forgot_password_view.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_empty_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_expedition_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scan_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_post_detail_view.dart';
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
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/views/change_password_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_profile_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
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

  static String feedPost(String id) => '/share/feeds/${Uri.encodeComponent(id)}';
  static String userProfile(String username) =>
      '/share/u/${Uri.encodeComponent(username)}';
  static String destination(String id) =>
      '/share/destinations/${Uri.encodeComponent(id)}';
  static String eventDetail(String id) =>
      '/share/events/${Uri.encodeComponent(id)}';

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
            if (location.startsWith('/share/')) {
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
        GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashView()),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (_, _) => const OnboardingView(),
        ),
        GoRoute(
          path: AppRoutes.welcome,
          builder: (_, _) => const WelcomeView(),
        ),
        GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginView()),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, _) => const RegisterView(),
        ),
        GoRoute(
          path: AppRoutes.verifyEmail,
          builder: (_, state) => VerifyEmailView(
            email: state.uri.queryParameters['email'] ?? '',
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (_, _) => const ForgotPasswordView(),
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
          builder: (_, _) => const MainNavigationScaffold(routeTabIndex: 0),
        ),
        GoRoute(
          path: AppRoutes.exploration,
          builder: (_, _) => const MainNavigationScaffold(routeTabIndex: 1),
        ),
        GoRoute(
          path: AppRoutes.missions,
          builder: (_, _) => const MainNavigationScaffold(routeTabIndex: 2),
        ),
        GoRoute(
          path: AppRoutes.feeds,
          builder: (_, _) => const MainNavigationScaffold(routeTabIndex: 3),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, _) => const MainNavigationScaffold(routeTabIndex: 4),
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
            final sessionUserId = container
                .read(sessionProvider)
                .value
                ?.userId;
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
          builder: (_, _) => const EventPrizeView(),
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
          path: AppRoutes.notifications,
          builder: (_, _) => const NotificationView(),
        ),
        GoRoute(
          path: AppRoutes.feedsNotifications,
          builder: (_, _) => const FeedsNotificationsView(),
        ),
        GoRoute(
          path: AppRoutes.feedsSearch,
          builder: (_, state) => FeedsSearchView(
            initialQuery: state.uri.queryParameters['q'],
          ),
        ),
        GoRoute(
          path: AppRoutes.followers,
          builder: (_, _) => const FollowersView(),
        ),
        GoRoute(path: AppRoutes.streak, builder: (_, _) => const StreakView()),
        GoRoute(
          path: AppRoutes.journey,
          builder: (_, _) => const JourneyView(),
        ),
        GoRoute(
          path: AppRoutes.missionHistory,
          builder: (_, _) => const MissionHistoryView(),
        ),
        GoRoute(
          path: AppRoutes.badges,
          builder: (_, _) => const BadgesListView(),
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
          builder: (_, _) => const ScanQrView(),
        ),
        GoRoute(
          path: AppRoutes.laporanMasalah,
          builder: (_, _) => const LaporanMasalahView(),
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
