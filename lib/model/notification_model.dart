import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-63: item in the in-app notification centre.
/// A Cloud Function (functions/index.js) sends each new document as a push.
class NotificationModel {
  String id;
  String userId;
  String title;
  String body;
  String? reportId;
  bool isRead;
  DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.reportId,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'reportId': reportId,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      reportId: map['reportId'] as String?,
      isRead: map['isRead'] as bool? ?? false,
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
    );
  }
}
