
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;

  String? _currentUid;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    _initialized = true;

    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint(
        'Status izin notifikasi: ${settings.authorizationStatus}',
      );
    } catch (e) {
      debugPrint('Gagal meminta izin notifikasi: $e');
    }

    _listenTokenRefresh();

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
  }

  void _listenTokenRefresh() {
    // ignore: deprecated_member_use
    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen(
      (token) async {
        debugPrint('FCM TOKEN DIPERBARUI: $token');

        final uid = _currentUid;

        if (uid != null) {
          await _saveToken(uid, token);
        }
      },
      onError: (Object error) {
        debugPrint('FCM token refresh error: $error');
      },
    );
  }

  Future<void> registerToken(String uid) async {
    _currentUid = uid;

    try {
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('FCM Registration Token tidak tersedia.');
        return;
      }

      debugPrint('================================');
      debugPrint('FCM REGISTRATION TOKEN:');
      debugPrint(token);
      debugPrint('================================');

      await _saveToken(uid, token);
    } catch (e) {
      debugPrint('Gagal mengambil FCM Token: $e');
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('fcm_tokens')
          .doc(token)
          .set({
        'token': token,
        'platform': defaultTargetPlatform.name,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('FCM Token berhasil disimpan ke Firestore.');
    } catch (e) {
      debugPrint('Gagal menyimpan FCM Token: $e');
    }
  }

  void clearUser() {
    _currentUid = null;
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    await _messageSubscription?.cancel();

    _tokenRefreshSubscription = null;
    _messageSubscription = null;

    _currentUid = null;
    _initialized = false;
  }
}
