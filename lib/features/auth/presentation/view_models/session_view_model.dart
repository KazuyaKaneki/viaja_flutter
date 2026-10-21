import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/auth/data/repositories/session_repository.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';

class SessionNotifier extends AsyncNotifier<UserSession> {
  @override
  Future<UserSession> build() {
    return ref.watch(sessionRepositoryProvider).load();
  }

  UserSession get current => state.value ?? const UserSession();

  Future<void> _update(UserSession session) async {
    state = AsyncData(session);
    await ref.read(sessionRepositoryProvider).save(session);
  }

  Future<void> completeOnboarding() async {
    if (current.hasSeenOnboarding) return;
    await _update(current.copyWith(hasSeenOnboarding: true));
  }

  Future<void> signIn({required String email, String? name}) async {
    final normalizedEmail = email.trim();
    final previous = current;
    final trimmedName = name?.trim();
    String resolvedName;
    if (trimmedName != null && trimmedName.isNotEmpty) {
      resolvedName = trimmedName;
    } else if (previous.userName != null &&
        previous.userEmail?.toLowerCase() == normalizedEmail.toLowerCase()) {
      resolvedName = previous.userName!;
    } else {
      resolvedName = normalizedEmail.split('@').first;
    }
    await _update(
      UserSession(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        hasCompletedPermissions: previous.hasCompletedPermissions,
        userName: resolvedName,
        userEmail: normalizedEmail,
      ),
    );
  }

  Future<void> completePermissions() async {
    if (current.hasCompletedPermissions) return;
    await _update(current.copyWith(hasCompletedPermissions: true));
  }

  Future<void> signOut() async {
    await _update(current.copyWith(isLoggedIn: false, hasSeenOnboarding: true));
  }
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, UserSession>(
  SessionNotifier.new,
);
