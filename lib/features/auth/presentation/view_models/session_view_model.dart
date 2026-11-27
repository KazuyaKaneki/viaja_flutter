import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/notifications/push_notification_service.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/data/repositories/session_repository.dart';
import 'package:viaja_app/features/auth/domain/models/auth_result.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';

class SessionNotifier extends AsyncNotifier<UserSession> {
  @override
  Future<UserSession> build() async {
    final client = ref.read(apiClientProvider);
    client.onUnauthorized = expire;

    var session = await ref.watch(sessionRepositoryProvider).load();
    if (session.isLoggedIn && !session.hasAccessToken) {
      session = session.signedOut();
    }
    client.setAuthToken(session.accessToken);
    return session;
  }

  UserSession get current => state.value ?? const UserSession();

  Future<void> _update(UserSession session) async {
    ref.read(apiClientProvider).setAuthToken(session.accessToken);
    state = AsyncData(session);
    await ref.read(sessionRepositoryProvider).save(session);
  }

  Future<void> completeOnboarding() async {
    if (current.hasSeenOnboarding) return;
    await _update(current.copyWith(hasSeenOnboarding: true));
  }

  Future<void> signIn(AuthResult auth, {String? name}) async {
    final normalizedEmail = auth.email.trim();
    final trimmedName = name?.trim();
    final resolvedName = (trimmedName != null && trimmedName.isNotEmpty)
        ? trimmedName
        : (auth.name.trim().isNotEmpty
              ? auth.name.trim()
              : normalizedEmail.split('@').first);
    await _update(
      UserSession(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        hasCompletedPermissions: current.hasCompletedPermissions,
        userName: resolvedName,
        userEmail: normalizedEmail,
        userId: auth.userId,
        userRole: auth.role,
        accessToken: auth.accessToken,
      ),
    );
  }

  /// Display name after the user renamed themselves on the server.
  Future<void> updateUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || !current.isLoggedIn) return;
    if (trimmed == current.userName) return;
    await _update(current.copyWith(userName: trimmed));
  }

  Future<void> completePermissions() async {
    if (current.hasCompletedPermissions) return;
    await _update(current.copyWith(hasCompletedPermissions: true));
  }

  Future<void> signOut() async {
    if (current.hasAccessToken) {
      await PushNotificationService.instance.unregisterDeviceToken(
        ref.read(apiClientProvider),
      );
      await ref.read(authRepositoryProvider).logout();
    }
    await _update(current.signedOut());
  }

  void expire() {
    if (!current.isLoggedIn) return;
    _update(current.signedOut(expired: true));
  }

  Future<void> acknowledgeExpiry() async {
    if (!current.wasExpired) return;
    await _update(current.copyWith(wasExpired: false));
  }
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, UserSession>(
  SessionNotifier.new,
);
