import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/notification_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/services/firestore_service.dart';

class NotificationRepoImpl implements NotificationRepo {
  final FirebaseFirestore firestore = appFirestore;

  @override
  Future<void> send({
    required String userId,
    required String title,
    required String body,
    String? reportId,
  }) async {
    if (userId.isEmpty) return;
    final doc = firestore.collection(Collections.notifications).doc();
    final model = NotificationModel(
      id: doc.id,
      userId: userId,
      title: title,
      body: body,
      reportId: reportId,
      createdAt: DateTime.now(),
    );
    return await doc.set(model.toMap());
  }

  @override
  Future<void> sendToMany({
    required List<String> userIds,
    required String title,
    required String body,
    String? reportId,
  }) async {
    final batch = firestore.batch();
    for (final uid in userIds.toSet()) {
      if (uid.isEmpty) continue;
      final doc = firestore.collection(Collections.notifications).doc();
      batch.set(
        doc,
        NotificationModel(
          id: doc.id,
          userId: uid,
          title: title,
          body: body,
          reportId: reportId,
          createdAt: DateTime.now(),
        ).toMap(),
      );
    }
    return await batch.commit();
  }

  @override
  Future<List<NotificationModel>> getMyNotifications(String userId) async {
    final data = await firestore
        .collection(Collections.notifications)
        .where('userId', isEqualTo: userId)
        .get();

    List<NotificationModel> all = [];
    for (int i = 0; i < data.docs.length; i++) {
      all.add(NotificationModel.fromMap(data.docs[i].data()));
    }
    all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return all;
  }

  @override
  Future<void> markAsRead(String id) async {
    return await firestore
        .collection(Collections.notifications)
        .doc(id)
        .update({'isRead': true});
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    final data = await firestore
        .collection(Collections.notifications)
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = firestore.batch();
    for (final doc in data.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    return await batch.commit();
  }
}
