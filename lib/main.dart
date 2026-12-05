import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/notifications/notification_redirect_handler.dart';
import 'package:viaja_app/core/notifications/push_notification_banner.dart';
import 'package:viaja_app/core/notifications/push_notification_service.dart';
import 'package:viaja_app/core/responsive/app_scroll_behavior.dart';
import 'package:viaja_app/core/routing/app_deep_link_handler.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/config_error_app.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/splash_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/admin_curation_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_curation_queue_view.dart';
import 'package:viaja_app/features/profile/presentation/views/admin_destination_review_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final logicalShortestSide =
        view.physicalSize.shortestSide / view.devicePixelRatio;
    if (logicalShortestSide < 600) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }
  await PushNotificationService.instance.initializeFirebase();
  final configError = ApiConstants.releaseConfigError();
  if (configError != null) {
    runApp(ConfigErrorApp(message: configError));
    return;
  }
  final container = ProviderContainer();
  await container.read(sessionProvider.future);
  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final AppDeepLinkHandler _deepLinkHandler = AppDeepLinkHandler();

  @override
  void initState() {
    super.initState();
    Future.microtask(_setupPushNotifications);
    Future.microtask(
      () =>
          _deepLinkHandler.initialize(ref: ref, navigatorKey: appNavigatorKey),
    );
  }

  bool _isAdminUser(UserSession session) {
    final profile = ref.read(profileViewModelProvider).userProfile;
    return canAccessAdminMenu(
      session: session,
      profileIsAdmin: profile.isAdmin,
      profileId: profile.id,
    );
  }

  Future<void> _handlePushNotificationTap(Map<String, dynamic> data) async {
    if (!mounted) return;
    final session = ref.read(sessionProvider).value;
    if (session == null || !session.isLoggedIn || !session.hasAccessToken) {
      return;
    }
    ref.read(serverNotificationsProvider.notifier).refresh();
    final type = (data['type'] ?? '').toString().trim().toLowerCase();
    if (_isAdminUser(session)) {
      if (type == 'destination_submission') {
        final adminNotifier = ref.read(adminCurationViewModelProvider.notifier);
        unawaited(adminNotifier.load());
        final refId = int.tryParse(
          (data['reference_id'] ?? data['submission_id'] ?? '').toString(),
        );
        if (refId != null) {
          final submission = await adminNotifier.fetchSubmissionById(refId);
          if (!mounted) return;
          if (submission != null) {
            appNavigatorKey.currentState?.push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    AdminDestinationReviewView(submission: submission),
              ),
            );
            return;
          }
        }
        appNavigatorKey.currentState?.push(
          MaterialPageRoute<void>(
            builder: (_) => const AdminCurationQueueView(initialTab: 0),
          ),
        );
        return;
      }
      if (type == 'event_submission') {
        unawaited(ref.read(adminCurationViewModelProvider.notifier).load());
        appNavigatorKey.currentState?.push(
          MaterialPageRoute<void>(
            builder: (_) => const AdminCurationQueueView(initialTab: 1),
          ),
        );
        return;
      }
      if (type == 'mission_submission') {
        unawaited(ref.read(adminCurationViewModelProvider.notifier).load());
        appNavigatorKey.currentState?.push(
          MaterialPageRoute<void>(
            builder: (_) => const AdminCurationQueueView(initialTab: 2),
          ),
        );
        return;
      }
    }
    final navigator = appNavigatorKey.currentState;
    if (navigator != null) {
      NotificationRedirectHandler.handlePushData(navigator, ref, data);
    }
  }

  Future<void> _setupPushNotifications() async {
    final push = PushNotificationService.instance;
    await push.initializeListeners(
      onForegroundMessage: (message) {
        if (!mounted) return;
        ref.read(serverNotificationsProvider.notifier).refresh();
        final session = ref.read(sessionProvider).value;
        final type = (message.data['type'] ?? '')
            .toString()
            .trim()
            .toLowerCase();
        if (session != null &&
            session.isLoggedIn &&
            _isAdminUser(session) &&
            (type == 'destination_submission' ||
                type == 'event_submission' ||
                type == 'mission_submission')) {
          unawaited(ref.read(adminCurationViewModelProvider.notifier).load());
        }
        PushNotificationBanner.show(
          appMessengerKey,
          message,
          onTap: () => unawaited(_handlePushNotificationTap(message.data)),
        );
      },
      onNotificationTap: (data) => unawaited(_handlePushNotificationTap(data)),
    );

    if (!mounted) return;
    final session = ref.read(sessionProvider).value;
    if (session != null &&
        session.isLoggedIn &&
        session.hasAccessToken &&
        session.hasCompletedPermissions) {
      unawaited(
        push.syncDeviceToken(
          ref.read(apiClientProvider),
          authToken: session.accessToken!,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasLoggedIn = previous?.value?.isLoggedIn ?? false;
      final session = next.value;
      if (session != null &&
          session.isLoggedIn &&
          session.hasAccessToken &&
          session.hasCompletedPermissions) {
        unawaited(
          PushNotificationService.instance.syncDeviceToken(
            ref.read(apiClientProvider),
            authToken: session.accessToken!,
          ),
        );
      }
      if (session != null && session.isLoggedIn && session.hasAccessToken) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _deepLinkHandler.flushPending(
            ref: ref,
            navigatorKey: appNavigatorKey,
          );
        });
      }
      if (!wasLoggedIn || session == null || !session.wasExpired) return;
      appNavigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginView()),
        (route) => false,
      );
      appMessengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Sesi berakhir, silakan masuk lagi')),
      );
      ref.read(sessionProvider.notifier).acknowledgeExpiry();
    });

    final session = ref.watch(sessionProvider).value;

    final Widget initialScreen;
    if (session != null && session.isLoggedIn && session.hasAccessToken) {
      initialScreen = session.hasCompletedPermissions
          ? const MainNavigationScaffold()
          : const LocationPermissionView();
    } else if (session != null && session.hasSeenOnboarding) {
      initialScreen = const WelcomeView();
    } else {
      initialScreen = const SplashView();
    }

    return MaterialApp(
      title: 'Viaja',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const AppScrollBehavior(),
      navigatorKey: appNavigatorKey,
      scaffoldMessengerKey: appMessengerKey,
      home: initialScreen,
    );
  }
}
