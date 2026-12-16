import 'dart:io';
import 'dart:ui' show Color;

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/notifications/presentation/providers/notifications_providers.dart';
import '../../features/orders/presentation/providers/orders_providers.dart';
import '../config/env_config.dart';
import '../constants/api_constants.dart';
import '../network/access_token_provider.dart';
import '../network/dio_client.dart';
import 'storage_service.dart';

const _androidChannelId = 'rush_customer_alerts';
const _androidChannelName = 'Rush';
const _prefsTokenKey = 'fcm_device_token';

/// Top-level handler required by Firebase for background/terminated messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Requests permission, shows foreground alerts, and syncs FCM tokens to Rush API.
class PushNotificationService {
  PushNotificationService(this._ref);

  final Ref _ref;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _started = false;
  String? _currentToken;

  Future<void> start() async {
    if (_started || EnvConfig.useMock) return;
    _started = true;

    await _initLocalNotifications();
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return;
    }

    FirebaseMessaging.onMessage.listen((message) {
      _showForeground(message);
      _ref.invalidate(notificationsProvider);
      _syncOrder(message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _ref.invalidate(notificationsProvider);
      _syncOrder(message);
    });
    _messaging.onTokenRefresh.listen((token) {
      _currentToken = token;
      _syncToken(token);
    });

    final auth = _ref.read(accessTokenFromPush);
    if (auth != null && auth.isNotEmpty) {
      await registerCurrentToken();
    }
  }

  void _syncOrder(RemoteMessage message) {
    final id = (message.data['order_id'] ?? '').toString();
    if (id.isNotEmpty) refreshOrder(_ref, id);
  }

  Future<void> registerCurrentToken() async {
    if (EnvConfig.useMock) return;
    try {
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) return;
      _currentToken = token;
      await _syncToken(token);
    } catch (e, st) {
      debugPrint('FCM token register failed: $e\n$st');
    }
  }

  Future<void> unregisterCurrentToken() async {
    if (EnvConfig.useMock) return;
    final token = _currentToken ??
        _ref.read(sharedPreferencesProvider).getString(_prefsTokenKey);
    if (token == null || token.isEmpty) return;
    try {
      await _ref.read(dioProvider).delete<Map<String, dynamic>>(
        ApiConstants.deviceTokens,
        data: {'token': token},
      );
    } catch (_) {
      // Ignore network errors during logout.
    } finally {
      _currentToken = null;
      await _ref.read(sharedPreferencesProvider).remove(_prefsTokenKey);
    }
  }

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );

    final androidPlugin = _local.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _androidChannelId,
        _androidChannelName,
        description: 'Rush order and account alerts',
        importance: Importance.high,
      ),
    );
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final body = notification.body ?? '';
    await _local.show(
      id: notification.hashCode,
      title: notification.title ?? 'Rush',
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannelId,
          _androidChannelName,
          channelDescription: 'Rush order and account alerts',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF6B9608),
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(
            body,
            contentTitle: notification.title ?? 'Rush',
            summaryText: 'Rush',
          ),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data.isEmpty ? null : message.data.toString(),
    );
  }

  Future<void> _syncToken(String token) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    final accessToken = _ref.read(accessTokenFromPush);
    if (accessToken == null || accessToken.isEmpty) return;

    try {
      await _ref.read(dioProvider).post<Map<String, dynamic>>(
        ApiConstants.deviceTokens,
        data: {
          'token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
          'device_name': Platform.operatingSystem,
        },
      );
      await prefs.setString(_prefsTokenKey, token);
    } on DioException catch (e) {
      debugPrint('FCM token sync failed: ${e.message}');
    }
  }
}

final accessTokenFromPush = Provider<String?>((ref) {
  return ref.watch(accessTokenProvider);
});

final pushNotificationServiceProvider =
    Provider<PushNotificationService>((ref) {
  return PushNotificationService(ref);
});
