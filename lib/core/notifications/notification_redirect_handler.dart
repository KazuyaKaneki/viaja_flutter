import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/routing/app_router.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_post_detail_view.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/notification_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_profile_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

/// Unified redirect handler for all notification entry points:
/// - Push / foreground banner taps (`handlePushData`)
/// - Home notification page (`handleNotificationItem`)
/// - Feeds notification page (`handleFeedNotification`)
class NotificationRedirectHandler {
  const NotificationRedirectHandler._();

  static void handleNotificationItem(
    BuildContext context,
    WidgetRef ref,
    NotificationItem item,
  ) {
    final navigator = Navigator.of(context);
    final kindType = switch (item.kind) {
      NotificationKind.event => 'event',
      NotificationKind.destination => 'destination_nearby',
      NotificationKind.mission => 'mission_complete',
      NotificationKind.follower => 'follow',
      NotificationKind.general => _inferTypeFromItem(item),
    };

    _dispatch(
      navigator: navigator,
      context: context,
      ref: ref,
      type: kindType,
      redirectUrl: item.redirectUrl,
      postId: item.postId,
      commentId: item.commentId,
      destinationId: item.destinationId,
      eventId: item.eventId,
      alreadyOnNotificationPage: true,
      popBeforePush: () => navigator.pop(),
    );
  }

  static void handleFeedNotification(
    BuildContext context,
    WidgetRef ref,
    FeedNotification item,
  ) {
    final navigator = Navigator.of(context);
    final type = switch (item.type) {
      FeedNotificationType.like => 'like',
      FeedNotificationType.comment => 'comment',
      FeedNotificationType.mention => 'mention',
      FeedNotificationType.share => 'share',
    };

    _dispatch(
      navigator: navigator,
      context: context,
      ref: ref,
      type: type,
      redirectUrl: item.redirectUrl,
      postId: item.postId,
      commentId: item.commentId,
      alreadyOnNotificationPage: true,
    );
  }

  static void handleServerNotification(
    BuildContext context,
    WidgetRef ref,
    ServerNotification n,
  ) {
    final navigator = Navigator.of(context);
    _dispatch(
      navigator: navigator,
      context: context,
      ref: ref,
      type: n.type,
      redirectUrl: n.redirectUrl,
      postId: n.postId ?? n.referenceId,
      commentId: n.commentId,
      destinationId: n.destinationServerId?.toString(),
      eventId: n.eventId,
      alreadyOnNotificationPage: false,
    );
  }

  static void handlePushData(
    NavigatorState navigator,
    WidgetRef ref,
    Map<String, dynamic> data,
  ) {
    final type = (data['type'] ?? '').toString().trim().toLowerCase();
    final redirectUrl = _str(data['redirect_url']);
    final postId = _str(data['post_id']) ?? _str(data['reference_id']);
    final commentId = _str(data['comment_id']);
    final destinationId = _str(data['destination_id']);
    final eventId = _str(data['event_id']);

    final context = navigator.context;
    _dispatch(
      navigator: navigator,
      context: context,
      ref: ref,
      type: type,
      redirectUrl: redirectUrl,
      postId: postId,
      commentId: commentId,
      destinationId: destinationId,
      eventId: eventId,
      alreadyOnNotificationPage: false,
    );
  }

  static String _inferTypeFromItem(NotificationItem item) {
    final url = item.redirectUrl?.trim() ?? '';
    if (url.startsWith('/events')) return 'event';
    if (url.contains('open_comments=1')) return 'comment';
    if (url.startsWith('/posts/')) return 'mention';
    if (url.startsWith('/destinations/')) return 'destination_nearby';
    if (url.startsWith('/exploration')) return 'promo';
    if (url.startsWith('/missions')) return 'mission_complete';
    if (url.startsWith('/contributor')) return 'contribution_review';
    if (item.postId != null && item.commentId != null) return 'comment';
    if (item.postId != null) return 'like';
    return 'general';
  }

  static void _dispatch({
    required NavigatorState navigator,
    required BuildContext context,
    required WidgetRef ref,
    required String type,
    String? redirectUrl,
    String? postId,
    String? commentId,
    String? destinationId,
    String? eventId,
    required bool alreadyOnNotificationPage,
    VoidCallback? popBeforePush,
  }) {
    final normalized = type.trim().toLowerCase();
    final parsed = _parseRedirectUrl(redirectUrl);
    final effectivePostId = parsed.postId ?? postId;
    final effectiveCommentId = parsed.commentId ?? commentId;
    final effectiveDestinationId = parsed.destinationId ?? destinationId;
    final effectiveEventId = parsed.eventId ?? eventId;

    // 1. Event notifications -> open related Event page.
    if (normalized == 'event' ||
        normalized == 'broadcast_event' ||
        (redirectUrl != null && redirectUrl.startsWith('/events')) ||
        (normalized == 'contribution_review' && effectiveEventId != null)) {
      popBeforePush?.call();
      unawaited(ref.read(eventViewModelProvider.notifier).refreshFromServer());
      openEventView(navigator.context);
      return;
    }

    // 2. Comment & comment-mention notifications -> open post detail,
    //    auto-open comment section and highlight the target comment for 1s.
    if (normalized == 'comment' ||
        parsed.openComments ||
        (normalized == 'mention' && effectiveCommentId != null)) {
      if (effectivePostId != null && effectivePostId.isNotEmpty) {
        popBeforePush?.call();
        final query = {
          'open_comments': '1',
          if (effectiveCommentId != null && effectiveCommentId.isNotEmpty)
            'highlight_comment_id': effectiveCommentId,
        };
        final route = Uri(
          path: AppRoutes.feedPost(effectivePostId),
          queryParameters: query,
        ).toString();
        AppNav.push(
          navigator.context,
          route,
          fallback: () => navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => FeedPostDetailView(
                postId: effectivePostId,
                openComments: true,
                highlightCommentId: effectiveCommentId,
              ),
            ),
          ),
        );
        return;
      }
    }

    // 3. Post mention without a comment -> open post detail.
    if (normalized == 'mention' &&
        effectivePostId != null &&
        effectivePostId.isNotEmpty) {
      popBeforePush?.call();
      AppNav.push(
        navigator.context,
        AppRoutes.feedPost(effectivePostId),
        fallback: () => navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => FeedPostDetailView(postId: effectivePostId),
          ),
        ),
      );
      return;
    }

    // 4. Follow notifications -> open FollowersView.
    if (normalized == 'follow') {
      popBeforePush?.call();
      AppNav.push(
        navigator.context,
        AppRoutes.followers,
        fallback: () => navigator.push(
          MaterialPageRoute<void>(builder: (_) => const FollowersView()),
        ),
      );
      return;
    }

    // 5. Like / share -> open post detail if postId is available, else notification page.
    if (normalized == 'like' || normalized == 'share') {
      popBeforePush?.call();
      if (effectivePostId != null && effectivePostId.isNotEmpty) {
        AppNav.push(
          navigator.context,
          AppRoutes.feedPost(effectivePostId),
          fallback: () => navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => FeedPostDetailView(postId: effectivePostId),
            ),
          ),
        );
        return;
      }
      if (!alreadyOnNotificationPage) {
        AppNav.push(
          navigator.context,
          AppRoutes.notifications,
          fallback: () => navigator.push(
            MaterialPageRoute<void>(builder: (_) => const NotificationView()),
          ),
        );
      }
      return;
    }

    // 5. Destination nearby / Promo -> open destination detail or Exploration.
    if (normalized == 'destination_nearby' ||
        normalized == 'promo' ||
        normalized == 'broadcast_promo' ||
        (redirectUrl != null &&
            (redirectUrl.startsWith('/destinations/') ||
                redirectUrl.startsWith('/exploration')))) {
      final serverId = _extractNumericId(effectiveDestinationId);
      if (serverId != null) {
        popBeforePush?.call();
        AppNav.push(
          navigator.context,
          AppRoutes.destination(serverId.toString()),
          fallback: () => navigator.push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  DestinationDetailView(destinationId: serverId.toString()),
            ),
          ),
        );
        return;
      }
      if (effectiveDestinationId != null &&
          effectiveDestinationId.isNotEmpty) {
        ref
            .read(explorationFocusDestinationProvider.notifier)
            .focus(effectiveDestinationId);
      }
      ref.read(homeViewModelProvider.notifier).setNavIndex(1);
      AppNav.go(
        navigator.context,
        AppRoutes.exploration,
        fallback: () => navigator.popUntil((route) => route.isFirst),
      );
      return;
    }

    // 6. Mission complete / XP / Reward -> open Hub Misi tab.
    if (normalized == 'mission_complete' ||
        normalized == 'mission' ||
        normalized == 'xp' ||
        normalized == 'reward' ||
        normalized == 'broadcast_reward' ||
        (redirectUrl != null && redirectUrl.startsWith('/missions'))) {
      ref.read(homeViewModelProvider.notifier).setNavIndex(2);
      AppNav.go(
        navigator.context,
        AppRoutes.missions,
        fallback: () => navigator.popUntil((route) => route.isFirst),
      );
      return;
    }

    // 7. Contributor submissions / reviews -> open Contributor profile.
    if (normalized == 'destination_submission_approved' ||
        normalized == 'destination_submission_rejected' ||
        normalized == 'contribution_review' ||
        (redirectUrl != null && redirectUrl.startsWith('/contributor'))) {
      final serverId = _extractNumericId(effectiveDestinationId);
      if (normalized == 'destination_submission_approved' &&
          serverId != null) {
        popBeforePush?.call();
        AppNav.push(
          navigator.context,
          AppRoutes.destination(serverId.toString()),
          fallback: () => navigator.push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  DestinationDetailView(destinationId: serverId.toString()),
            ),
          ),
        );
        return;
      }
      popBeforePush?.call();
      AppNav.push(
        navigator.context,
        AppRoutes.contributor,
        fallback: () => navigator.push(
          MaterialPageRoute<void>(builder: (_) => const ContributorProfileView()),
        ),
      );
      return;
    }

    // 8. All other types & general broadcasts -> open notification page.
    popBeforePush?.call();
    if (!alreadyOnNotificationPage) {
      AppNav.push(
        navigator.context,
        AppRoutes.notifications,
        fallback: () => navigator.push(
          MaterialPageRoute<void>(builder: (_) => const NotificationView()),
        ),
      );
    }
  }

  static ({
    String? postId,
    String? commentId,
    String? destinationId,
    String? eventId,
    bool openComments,
  })
  _parseRedirectUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return (
        postId: null,
        commentId: null,
        destinationId: null,
        eventId: null,
        openComments: false,
      );
    }
    final uri = Uri.tryParse(url.trim());
    if (uri == null) {
      return (
        postId: null,
        commentId: null,
        destinationId: null,
        eventId: null,
        openComments: false,
      );
    }
    final segments = uri.pathSegments;
    String? postId;
    String? destinationId;
    String? eventId;
    if (segments.length >= 2) {
      if (segments[0] == 'posts') postId = segments[1];
      if (segments[0] == 'destinations') destinationId = segments[1];
      if (segments[0] == 'events') eventId = segments[1];
    }
    final commentId = _str(uri.queryParameters['comment_id']);
    final openComments =
        uri.queryParameters['open_comments'] == '1' || commentId != null;
    return (
      postId: postId,
      commentId: commentId,
      destinationId: destinationId,
      eventId: eventId,
      openComments: openComments,
    );
  }

  static int? _extractNumericId(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.startsWith('srv-')) {
      return int.tryParse(trimmed.substring(4));
    }
    return int.tryParse(trimmed);
  }

  static String? _str(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
