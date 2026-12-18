abstract class NotificationRepo {
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    String? reportId,
  });
}
