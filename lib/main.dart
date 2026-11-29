import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/notifications/push_notification_banner.dart';
import 'package:viaja_app/core/notifications/push_notification_service.dart';
import 'package:viaja_app/core/routing/app_deep_link_handler.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/widgets/config_error_app.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/splash_view.dart';
import 'package:viaja_app/features/onboarding/presentation/views/welcome_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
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
      () => _deepLinkHandler.initialize(
        ref: ref,
        navigatorKey: appNavigatorKey,
      ),
    );
  }

  Future<void> _setupPushNotifications() async {
    final push = PushNotificationService.instance;
    await push.initializeListeners(
      onForegroundMessage: (message) {
        if (!mounted) return;
        ref.read(serverNotificationsProvider.notifier).refresh();
        PushNotificationBanner.show(
          appMessengerKey,
          message,
          onTap: () {
            final session = ref.read(sessionProvider).value;
            if (session == null ||
                !session.isLoggedIn ||
                !session.hasAccessToken) {
              return;
            }
            appNavigatorKey.currentState?.push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationView(),
              ),
            );
          },
        );
      },
      onNotificationTap: (_) {
        if (!mounted) return;
        final session = ref.read(sessionProvider).value;
        if (session == null || !session.isLoggedIn || !session.hasAccessToken) {
          return;
        }
        ref.read(serverNotificationsProvider.notifier).refresh();
        appNavigatorKey.currentState?.push(
          MaterialPageRoute<void>(builder: (_) => const NotificationView()),
        );
      },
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
        const SnackBar(
          content: Text('Sesi berakhir, silakan masuk lagi'),
        ),
      );
      ref.read(sessionProvider.notifier).acknowledgeExpiry();
    });

    final session = ref.watch(sessionProvider).value;

    final Widget initialScreen;
    if (session != null && session.isLoggedIn && session.hasAccessToken) {
      initialScreen = const MainNavigationScaffold();
    } else if (session != null && session.hasSeenOnboarding) {
      initialScreen = const WelcomeView();
    } else {
      initialScreen = const SplashView();
    }

    return MaterialApp(
      title: 'Viaja',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      navigatorKey: appNavigatorKey,
      scaffoldMessengerKey: appMessengerKey,
      home: initialScreen,
    );
  }
}
