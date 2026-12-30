import 'package:urban_eye/model/notification_model.dart';

/// Feature F11 - Notifications
/// US-63 Push notifications on status updates (+ in-app notification centre)
abstract class NotificationRepo {
  Future<void> send({
    required String userId,
    required String title,
    required String body,
    String? reportId,
  });
  Future<void> sendToMany({
    required List<String> userIds,
    required String title,
    required String body,
    String? reportId,
  });
  Future<List<NotificationModel>> getMyNotifications(String userId);
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead(String userId);
}
