import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_post_detail_view.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

class ShareDeepLinkTarget {
  final String type;
  final String id;

  const ShareDeepLinkTarget({required this.type, required this.id});
}

class AppDeepLinkHandler {
  static const MethodChannel _channel = MethodChannel(
    'com.vivid.viaja/deep_links',
  );

  Uri? _pendingUri;
  bool _initialized = false;

  static ShareDeepLinkTarget? parseUri(Uri uri) {
    final segments = uri.pathSegments
        .where((s) => s.trim().isNotEmpty)
        .toList();

    if (uri.scheme == 'viaja' && uri.host == 'share') {
      if (segments.length < 2) return null;
      return ShareDeepLinkTarget(type: segments[0], id: segments[1]);
    }

    if ((uri.scheme == 'https' || uri.scheme == 'http') && segments.isNotEmpty) {
      if (segments.length >= 3 && segments[0] == 'share') {
        return ShareDeepLinkTarget(type: segments[1], id: segments[2]);
      }
      if (segments.length >= 4 &&
          segments[0] == 'app' &&
          segments[1] == 'share') {
        return ShareDeepLinkTarget(type: segments[2], id: segments[3]);
      }
    }

    return null;
  }

  Future<void> initialize({
    required WidgetRef ref,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    if (_initialized) return;
    _initialized = true;

    if (kIsWeb) {
      final current = Uri.base;
      if (parseUri(current) != null) {
        handleRawLink(current.toString(), ref: ref, navigatorKey: navigatorKey);
      }
      return;
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onDeepLink') {
        final raw = call.arguments?.toString();
        if (raw != null && raw.isNotEmpty) {
          handleRawLink(raw, ref: ref, navigatorKey: navigatorKey);
        }
      }
    });

    try {
      final initial = await _channel.invokeMethod<String>('getInitialLink');
      if (initial != null && initial.isNotEmpty) {
        handleRawLink(initial, ref: ref, navigatorKey: navigatorKey);
      }
    } catch (_) {}
  }

  void handleRawLink(
    String raw, {
    required WidgetRef ref,
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return;
    final target = parseUri(uri);
    if (target == null) return;

    final session = ref.read(sessionProvider).value;
    if (session == null || !session.isLoggedIn || !session.hasAccessToken) {
      _pendingUri = uri;
      return;
    }

    _openTarget(target, uri: uri, ref: ref, navigatorKey: navigatorKey);
  }

  void flushPending({
    required WidgetRef ref,
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    if (!ref.context.mounted) return;
    final uri = _pendingUri;
    if (uri == null) return;
    final session = ref.read(sessionProvider).value;
    if (session == null || !session.isLoggedIn || !session.hasAccessToken) {
      return;
    }
    _pendingUri = null;
    final target = parseUri(uri);
    if (target != null) {
      _openTarget(target, uri: uri, ref: ref, navigatorKey: navigatorKey);
    }
  }

  void _openTarget(
    ShareDeepLinkTarget target, {
    Uri? uri,
    required WidgetRef ref,
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    final context = navigatorKey.currentContext;
    if (context == null) {
      if (uri != null) {
        _pendingUri = uri;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          flushPending(ref: ref, navigatorKey: navigatorKey);
        });
      }
      return;
    }

    switch (target.type) {
      case 'feeds':
        AppNav.push(
          context,
          AppRoutes.feedPost(target.id),
          builder: (_) => FeedPostDetailView(postId: target.id),
        );
      case 'u':
        final sessionUserId = ref.read(sessionProvider).value?.userId;
        final ownUsername = ref
            .read(profileViewModelProvider)
            .userProfile
            .username
            .trim()
            .toLowerCase();
        final normalizedTarget = target.id.replaceFirst(RegExp(r'^@+'), '').toLowerCase();
        final isSelf =
            target.id == 'kamu' ||
            (sessionUserId != null && target.id == sessionUserId) ||
            (ownUsername.isNotEmpty && normalizedTarget == ownUsername);
        AppNav.push(
          context,
          AppRoutes.userProfile(target.id),
          builder: (_) => isSelf
              ? const ProfileMainView()
              : FeedOtherUserProfileView(userId: target.id),
        );
      case 'destinations':
        AppNav.push(
          context,
          AppRoutes.destination(target.id),
          builder: (_) => DestinationDetailView(destinationId: target.id),
        );
      case 'events':
        if (GoRouter.maybeOf(context) != null) {
          AppNav.push(context, AppRoutes.eventDetail(target.id));
        } else {
          ref.read(eventViewModelProvider.notifier).refreshFromServer();
          openEventView(context);
        }
    }
  }
}
