import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  StreamSubscription<String>? _registrationSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;

  Future<void> initialize() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await _registrationSubscription?.cancel();

    _registrationSubscription = _messaging.onRegistered.listen(
      (installationId) {
        debugPrint('Firebase Installation ID: $installationId');
      },
      onError: (Object error) {
        debugPrint('FCM registration error: $error');
      },
    );

    await _messageSubscription?.cancel();

    _messageSubscription = FirebaseMessaging.onMessage.listen(
      (message) {
        debugPrint(
          'Notifikasi masuk: ${message.notification?.title}',
        );
        debugPrint(
          'Pesan: ${message.notification?.body}',
        );
      },
    );

    await _messaging.register();
  }

  Future<void> dispose() async {
    await _registrationSubscription?.cancel();
    await _messageSubscription?.cancel();

    _registrationSubscription = null;
    _messageSubscription = null;
  }
}