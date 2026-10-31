import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';

class SessionRepository {
  static const String _hasSeenOnboardingKey = 'session_has_seen_onboarding';
  static const String _isLoggedInKey = 'session_is_logged_in';
  static const String _hasCompletedPermissionsKey =
      'session_has_completed_permissions';
  static const String _userNameKey = 'session_user_name';
  static const String _userEmailKey = 'session_user_email';
  static const String _userIdKey = 'session_user_id';
  static const String _userRoleKey = 'session_user_role';
  static const String _accessTokenKey = 'session_access_token';

  Future<SharedPreferences?> _preferences() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (e, stack) {
      debugPrint('SessionRepository._preferences error: $e\n$stack');
      return null;
    }
  }

  Future<UserSession> load() async {
    final prefs = await _preferences();
    if (prefs == null) return const UserSession();
    try {
      await prefs.reload();
    } catch (e) {
      debugPrint('SessionRepository.load reload warning: $e');
    }

    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    final token = prefs.getString(_accessTokenKey);
    final hasValidToken = token != null && token.isNotEmpty;

    return UserSession(
      hasSeenOnboarding: prefs.getBool(_hasSeenOnboardingKey) ?? false,
      isLoggedIn: isLoggedIn && hasValidToken,
      hasCompletedPermissions:
          prefs.getBool(_hasCompletedPermissionsKey) ?? false,
      userName: prefs.getString(_userNameKey),
      userEmail: prefs.getString(_userEmailKey),
      userId: prefs.getString(_userIdKey),
      userRole: prefs.getString(_userRoleKey),
      accessToken: token,
    );
  }

  Future<void> save(UserSession session) async {
    final prefs = await _preferences();
    if (prefs == null) {
      debugPrint('SessionRepository.save: prefs is null, cannot persist session');
      return;
    }
    try {
      await prefs.setBool(_hasSeenOnboardingKey, session.hasSeenOnboarding);
      await prefs.setBool(
        _isLoggedInKey,
        session.isLoggedIn && session.hasAccessToken,
      );
      await prefs.setBool(
        _hasCompletedPermissionsKey,
        session.hasCompletedPermissions,
      );
      await _writeString(prefs, _userNameKey, session.userName);
      await _writeString(prefs, _userEmailKey, session.userEmail);
      await _writeString(prefs, _userIdKey, session.userId);
      await _writeString(prefs, _userRoleKey, session.userRole);
      await _writeString(prefs, _accessTokenKey, session.accessToken);
    } catch (e, stack) {
      debugPrint('SessionRepository.save error: $e\n$stack');
    }
  }

  Future<void> _writeString(
    SharedPreferences prefs,
    String key,
    String? value,
  ) async {
    if (value == null || value.isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, value);
    }
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(),
);
