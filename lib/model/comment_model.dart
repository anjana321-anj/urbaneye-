import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-59: comment on a published report.
/// Stored in reports/{reportId}/comments/{id}.
class CommentModel {
  String id;
  String reportId;
  String userId;
  String userName; // real name, or "Anonymous Citizen" when chosen
  bool isAnonymous;
  String text;
  bool isHidden; // admins can hide abusive comments
  DateTime createdAt;

  CommentModel({
    required this.id,
    required this.reportId,
    required this.userId,
    required this.userName,
    this.isAnonymous = false,
    required this.text,
    this.isHidden = false,
    required this.createdAt,
  });

  String get displayName => isAnonymous ? "Anonymous Citizen" : userName;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reportId': reportId,
      'userId': userId,
      'userName': isAnonymous ? "Anonymous Citizen" : userName,
      'isAnonymous': isAnonymous,
      'text': text,
      'isHidden': isHidden,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'] as String? ?? '',
      reportId: map['reportId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      isAnonymous: map['isAnonymous'] as bool? ?? false,
      text: map['text'] as String? ?? '',
      isHidden: map['isHidden'] as bool? ?? false,
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
    );
  }
}
