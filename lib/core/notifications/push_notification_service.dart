import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('FCM background init skipped: $e');
  }
}

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  static const String androidChannelId = 'viaja_notifications';
  static const String androidChannelName = 'Notifikasi Viaja';
  static const String androidChannelDescription =
      'Notifikasi event, misi, destinasi terdekat, dan aktivitas komunitas Viaja.';
  static const String defaultBroadcastTopic = 'viaja_all';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _firebaseReady = false;
  bool _listenersReady = false;
  bool _topicSubscribed = false;
  bool _syncInFlight = false;
  String? _currentToken;
  String? _registeredAuthToken;
  String? _registeredFcmToken;
  ApiClient? _activeClient;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedAppSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get isFirebaseReady => _firebaseReady;

  String? get currentToken => _currentToken;

  Future<void> initializeFirebase() async {
    if (!isSupportedPlatform || _firebaseReady) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      _firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase initialization skipped: $e');
    }
  }

  Future<void> initializeListeners({
    required void Function(RemoteMessage message) onForegroundMessage,
    required void Function(Map<String, dynamic> data) onNotificationTap,
  }) async {
    if (!isSupportedPlatform || !_firebaseReady || _listenersReady) return;
    _listenersReady = true;

    try {
      await _initLocalNotifications(onNotificationTap);

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );

      _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
        _showForegroundBanner(message);
        onForegroundMessage(message);
      });

      _onOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
        onNotificationTap(message.data);
      });

      _onTokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((
        newToken,
      ) {
        _currentToken = newToken;
        final client = _activeClient;
        final authToken = _registeredAuthToken;
        if (client != null && authToken != null && authToken.isNotEmpty) {
          unawaited(
            _sendTokenToBackend(
              client,
              authToken: authToken,
              fcmToken: newToken,
            ),
          );
        }
      });

      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          onNotificationTap(initialMessage.data);
        });
      }
    } catch (e) {
      _listenersReady = false;
      debugPrint('Push listener setup failed: $e');
    }
  }

  Future<bool> requestPermission() async {
    if (!isSupportedPlatform) return false;
    await initializeFirebase();
    if (!_firebaseReady) return false;

    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (defaultTargetPlatform == TargetPlatform.android &&
          settings.authorizationStatus == AuthorizationStatus.notDetermined) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }

      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }

  Future<void> syncDeviceToken(
    ApiClient client, {
    required String authToken,
    bool requestPermissionIfNeeded = false,
  }) async {
    if (!isSupportedPlatform || authToken.isEmpty) return;
    if (_registeredAuthToken == authToken && _registeredFcmToken != null) {
      return;
    }
    if (_syncInFlight) return;
    _syncInFlight = true;
    _activeClient = client;

    try {
      await initializeFirebase();
      if (!_firebaseReady) return;

      if (requestPermissionIfNeeded) {
        await requestPermission();
      }

      String? token;
      for (var attempt = 1; attempt <= 3; attempt++) {
        try {
          token = await FirebaseMessaging.instance.getToken();
          if (token != null && token.trim().isNotEmpty) break;
        } catch (e) {
          debugPrint('Sync FCM token attempt $attempt failed: $e');
          if (attempt < 3) {
            await Future<void>.delayed(Duration(seconds: attempt * 3));
          }
        }
      }

      if (token == null || token.trim().isEmpty) return;
      _currentToken = token.trim();

      if (!_topicSubscribed) {
        try {
          await FirebaseMessaging.instance.subscribeToTopic(
            defaultBroadcastTopic,
          );
          _topicSubscribed = true;
        } catch (e) {
          debugPrint('FCM topic subscribe failed: $e');
        }
      }

      await _sendTokenToBackend(
        client,
        authToken: authToken,
        fcmToken: _currentToken!,
      );
    } catch (e) {
      debugPrint('Sync FCM token failed: $e');
    } finally {
      _syncInFlight = false;
    }
  }

  Future<void> unregisterDeviceToken(ApiClient client) async {
    if (!isSupportedPlatform || !_firebaseReady) {
      _registeredAuthToken = null;
      _registeredFcmToken = null;
      return;
    }

    try {
      final token = _currentToken ?? await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        await client.delete(
          ApiConstants.meDeviceTokens,
          body: {'token': token.trim()},
        );
      }
    } catch (e) {
      debugPrint('Unregister FCM token failed: $e');
    } finally {
      _registeredAuthToken = null;
      _registeredFcmToken = null;
    }
  }

  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onOpenedAppSub?.cancel();
    await _onTokenRefreshSub?.cancel();
    _listenersReady = false;
  }

  Future<void> _sendTokenToBackend(
    ApiClient client, {
    required String authToken,
    required String fcmToken,
  }) async {
    if (_registeredAuthToken == authToken && _registeredFcmToken == fcmToken) {
      return;
    }

    final platform = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'web',
    };

    try {
      final response = await client.post(
        ApiConstants.meDeviceTokens,
        body: {'token': fcmToken, 'platform': platform},
      );
      _registeredAuthToken = authToken;
      _registeredFcmToken = fcmToken;

      if (response is Map<String, dynamic>) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          final topic = data['broadcast_topic']?.toString().trim();
          if (topic != null &&
              topic.isNotEmpty &&
              topic != defaultBroadcastTopic) {
            await FirebaseMessaging.instance.subscribeToTopic(topic);
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to register device token on backend: $e');
    }
  }

  Future<void> _initLocalNotifications(
    void Function(Map<String, dynamic> data) onNotificationTap,
  ) async {
    const androidSettings = AndroidInitializationSettings('ic_stat_viaja');
    const darwinSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        final rawPayload = response.payload;
        if (rawPayload == null || rawPayload.isEmpty) {
          onNotificationTap(const {});
          return;
        }
        try {
          final decoded = jsonDecode(rawPayload);
          if (decoded is Map<String, dynamic>) {
            onNotificationTap(decoded);
            return;
          }
        } catch (_) {
          // Fall back to empty payload.
        }
        onNotificationTap(const {});
      },
    );

    const channel = AndroidNotificationChannel(
      androidChannelId,
      androidChannelName,
      description: androidChannelDescription,
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  static Color accentColorForType(String? type) {
    switch ((type ?? '').toLowerCase()) {
      case 'like':
      case 'comment':
      case 'follow':
        return AppColors.socialPink;
      case 'mission':
      case 'mission_complete':
        return AppColors.missionPurple;
      case 'reward':
      case 'promo':
      case 'event':
        return AppColors.rewardAmber;
      case 'security':
        return AppColors.coralAccent;
      default:
        return AppColors.brandBlue;
    }
  }

  Future<void> _showForegroundBanner(RemoteMessage message) async {
    final title =
        message.notification?.title ??
        message.data['title']?.toString() ??
        'Viaja';
    final body =
        message.notification?.body ?? message.data['message']?.toString() ?? '';
    if (title.trim().isEmpty && body.trim().isEmpty) return;

    final accentColor = accentColorForType(message.data['type']?.toString());
    final styleInfo = body.trim().isNotEmpty
        ? BigTextStyleInformation(
            body,
            contentTitle: title,
            summaryText: 'Viaja',
          )
        : null;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        androidChannelId,
        androidChannelName,
        channelDescription: androidChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: 'ic_stat_viaja',
        color: accentColor,
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: styleInfo,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final id = message.messageId?.hashCode ?? DateTime.now().millisecond;
    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: jsonEncode(message.data),
    );
  }
}
