import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';

abstract interface class SecureTokenStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureTokenStorage implements SecureTokenStorage {
  static final Map<String, String> _testFallbackStore = <String, String>{};

  final FlutterSecureStorage _storage;

  const FlutterSecureTokenStorage([
    this._storage = const FlutterSecureStorage(),
  ]);

  bool get _useTestFallback =>
      !kIsWeb &&
      Platform.environment.containsKey('FLUTTER_TEST') &&
      _storage.onCupertinoProtectedDataAvailabilityChanged != null;

  @override
  Future<String?> read(String key) async {
    if (_useTestFallback) {
      return _testFallbackStore[key];
    }
    return _storage.read(key: key);
  }

  @override
  Future<void> write(String key, String value) async {
    if (_useTestFallback) {
      _testFallbackStore[key] = value;
      return;
    }
    await _storage.write(key: key, value: value);
  }

  @override
  Future<void> delete(String key) async {
    if (_useTestFallback) {
      _testFallbackStore.remove(key);
      return;
    }
    await _storage.delete(key: key);
  }
}

class InMemorySecureTokenStorage implements SecureTokenStorage {
  final Map<String, String> _values;

  InMemorySecureTokenStorage([Map<String, String>? initialValues])
    : _values = Map<String, String>.from(initialValues ?? const {});

  String? operator [](String key) => _values[key];

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}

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

  final SharedPreferences? _prefsOverride;
  final SecureTokenStorage _secureStorage;

  SessionRepository([this._prefsOverride, SecureTokenStorage? secureStorage])
    : _secureStorage =
          secureStorage ??
          (_prefsOverride != null
              ? InMemorySecureTokenStorage()
              : const FlutterSecureTokenStorage());

  Future<SharedPreferences?> _preferences() async {
    if (_prefsOverride != null) return _prefsOverride;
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
    final token = await _loadAndMigrateToken(prefs);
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

  Future<String?> _loadAndMigrateToken(SharedPreferences prefs) async {
    try {
      if (!(prefs.getBool(_isLoggedInKey) ?? false) &&
          !prefs.containsKey(_accessTokenKey)) {
        await _secureStorage.delete(_accessTokenKey);
        return null;
      }

      final secureToken = await _secureStorage.read(_accessTokenKey);
      if (secureToken != null && secureToken.isNotEmpty) {
        if (prefs.containsKey(_accessTokenKey)) {
          await prefs.remove(_accessTokenKey);
        }
        return secureToken;
      }

      final legacyToken = prefs.getString(_accessTokenKey);
      if (legacyToken != null && legacyToken.isNotEmpty) {
        await _secureStorage.write(_accessTokenKey, legacyToken);
        await prefs.remove(_accessTokenKey);
        return legacyToken;
      }
      return null;
    } on MissingPluginException catch (e) {
      debugPrint('SessionRepository secure storage unavailable: $e');
      return prefs.getString(_accessTokenKey);
    } on FlutterError catch (e) {
      debugPrint('SessionRepository secure storage binding unavailable: $e');
      return prefs.getString(_accessTokenKey);
    }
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
      await _saveToken(prefs, session.accessToken);
    } catch (e, stack) {
      debugPrint('SessionRepository.save error: $e\n$stack');
    }
  }

  Future<void> _saveToken(SharedPreferences prefs, String? token) async {
    try {
      if (token == null || token.isEmpty) {
        await _secureStorage.delete(_accessTokenKey);
      } else {
        await _secureStorage.write(_accessTokenKey, token);
      }
      if (prefs.containsKey(_accessTokenKey)) {
        await prefs.remove(_accessTokenKey);
      }
    } on MissingPluginException catch (e) {
      debugPrint('SessionRepository secure storage unavailable: $e');
      await _writeString(prefs, _accessTokenKey, token);
    } on FlutterError catch (e) {
      debugPrint('SessionRepository secure storage binding unavailable: $e');
      await _writeString(prefs, _accessTokenKey, token);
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
