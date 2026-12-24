// Named constructor parameters cannot start with an underscore.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../data/remote/api_client.dart';
import 'firebase_options.dart';
import 'local_notification_service.dart';

/// Top-level handler for data messages received while the app is in the
/// background or terminated. Notification payloads are displayed by Android
/// automatically; initializing Firebase here keeps the isolate consistent.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
    }
  } catch (_) {
    // Best effort; the system still displays notification payloads.
  }
}

/// Manages the FCM device token registration lifecycle for the owner app.
abstract class PushNotificationService {
  Future<void> initialize();

  /// Called after the owner unlocks (or signs in) to register the device.
  Future<void> activate();

  /// Called before sign-out while the auth token is still valid.
  Future<void> deactivate();
}

class NoopPushNotificationService implements PushNotificationService {
  const NoopPushNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> activate() async {}

  @override
  Future<void> deactivate() async {}
}

class FirebasePushNotificationService implements PushNotificationService {
  FirebasePushNotificationService({
    required SyncApi api,
    required LocalNotificationService localNotifications,
  }) : _api = api,
       _localNotifications = localNotifications;

  final SyncApi _api;
  final LocalNotificationService _localNotifications;
  bool _initialized = false;
  bool _active = false;
  String? _token;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
      }
      final messaging = FirebaseMessaging.instance;
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen((token) async {
        _token = token;
        if (_active) {
          try {
            await _api.registerPushToken(token: token, platform: 'android');
          } catch (_) {
            // Retried on the next activate/refresh.
          }
        }
      });
      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    } catch (_) {
      // Widget tests / unsupported platforms: push is best-effort.
    }
  }

  @override
  Future<void> activate() async {
    _active = true;
    try {
      await initialize();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) return;
      _token = token;
      await _api.registerPushToken(token: token, platform: 'android');
    } catch (_) {
      // Offline or unsupported platform; next unlock retries registration.
    }
  }

  @override
  Future<void> deactivate() async {
    _active = false;
    final token = _token;
    if (token == null || token.isEmpty) return;
    try {
      await _api.unregisterPushToken(token);
    } catch (_) {
      // Best-effort; token is reassigned if another owner signs in here.
    }
  }

  void _onForegroundMessage(RemoteMessage message) {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final notification = message.notification;
    final title = notification?.title ?? message.data['title'] as String? ?? '';
    final body = notification?.body ?? message.data['body'] as String? ?? '';
    if (title.isEmpty && body.isEmpty) return;
    unawaited(
      _localNotifications.showPush(
        id: message.hashCode & 0x7fffffff,
        title: title,
        body: body,
        payload: message.data['type'] as String?,
      ),
    );
  }
}
