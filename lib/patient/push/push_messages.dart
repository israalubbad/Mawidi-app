import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Phone notifications for the Android app. The phone's token is saved under the
/// patient's user id, and only our server can read it.
/// Nothing here may stop a booking or a sign-out, so errors are only logged.
class PushMessages {
  PushMessages._();

  static bool get _supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static DocumentReference<Map<String, dynamic>> _device(String uid) =>
      FirebaseFirestore.instance.collection('devices').doc(uid);

  /// Asks for permission. Called after a booking, when the reason is clear.
  static Future<void> enable() => _guard(() async {
        final settings = await FirebaseMessaging.instance.requestPermission();
        if (_allowed(settings)) await _saveToken();
      });

  /// Keeps the saved token current. It never asks for permission.
  static Future<void> refresh() => _guard(() async {
        final settings = await FirebaseMessaging.instance.getNotificationSettings();
        if (_allowed(settings)) await _saveToken();
      });

  /// Stops notifications for this account on this phone. Call before signing out.
  static Future<void> forget() => _guard(() async {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        // ignore: deprecated_member_use
        await FirebaseMessaging.instance.deleteToken();
        if (uid != null) await _device(uid).delete();
      });

  static bool _allowed(NotificationSettings s) =>
      s.authorizationStatus == AuthorizationStatus.authorized;

  static Future<void> _saveToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // The newer register() is off by default on Android, so the token is used.
    // ignore: deprecated_member_use
    final token = await FirebaseMessaging.instance.getToken();
    if (uid == null || token == null) return;
    await _device(uid).set({'token': token, 'updatedAt': FieldValue.serverTimestamp()});
  }

  static Future<void> _guard(Future<void> Function() action) async {
    if (!_supported) return;
    try {
      await action().timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Push messages: $e');
    }
  }
}
