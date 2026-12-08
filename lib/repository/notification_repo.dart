/// Simple interface for sending push/in-app notifications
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
}
