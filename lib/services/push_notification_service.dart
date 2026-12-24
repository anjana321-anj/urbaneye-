import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/services/firestore_service.dart';
import 'package:urban_eye/services/local_notification_service.dart';

/// Runs when a push arrives while the app is closed. The system tray shows
/// the notification by itself, so nothing else is needed here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

/// US-63: push notifications on status updates.
/// The app saves its FCM token on the user document; the Cloud Function in
/// functions/index.js sends a push for every new `notifications` document.
class PushNotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static bool _listening = false;

  static Future<void> init(String uid) async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    final token = await _messaging.getToken();
    if (token != null) await _saveToken(uid, token);
    _messaging.onTokenRefresh.listen((t) => _saveToken(uid, t));

    if (_listening) return;
    _listening = true;

    // app open: show it as a local notification
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      LocalNotificationService.show(
        title: n.title ?? "Urban Eye",
        body: n.body ?? "",
        reportId: message.data['reportId'] as String?,
      );
    });

    // app in background and user taps the notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      LocalNotificationService.openReport(message.data['reportId'] as String?);
    });

    // app was closed and opened from the notification
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      LocalNotificationService.openReport(initial.data['reportId'] as String?);
    }
  }

  static Future<void> _saveToken(String uid, String token) async {
    await appFirestore
        .collection(Collections.users)
        .doc(uid)
        .set({'fcmToken': token}, SetOptions(merge: true));
  }
}
