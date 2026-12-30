import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/comment_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/comment_repo.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/services/profanity_filter.dart';

class CommentRepoImpl implements CommentRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final NotificationRepo notificationRepo;

  CommentRepoImpl({required this.notificationRepo});

  CollectionReference<Map<String, dynamic>> _comments(String reportId) {
    return firestore
        .collection(Collections.reports)
        .doc(reportId)
        .collection(Collections.comments);
  }

  /// Oldest first, like a conversation. Live updates.
  @override
  Stream<List<CommentModel>> watchComments(String reportId) {
    return _comments(reportId).snapshots().map((data) {
      final list = data.docs.map((d) => CommentModel.fromMap(d.data())).toList();
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  /// US-59.1: logged-in users comment on published reports.
  /// US-59.2: shown with the name or "Anonymous Citizen".
  @override
  Future<void> addComment(
    ReportModel report,
    UserModel user,
    String text, {
    bool anonymous = false,
  }) async {
    if (!report.isPublished) {
      throw Exception("Comments are allowed only on published reports");
    }
    final doc = _comments(report.id).doc();
    final comment = CommentModel(
      id: doc.id,
      reportId: report.id,
      userId: user.id,
      userName: user.name,
      isAnonymous: anonymous,
      text: ProfanityFilter.clean(text.trim()), // US-04.4
      createdAt: DateTime.now(),
    );

    final batch = firestore.batch();
    batch.set(doc, comment.toMap());
    batch.update(firestore.collection(Collections.reports).doc(report.id), {
      'commentCount': FieldValue.increment(1),
    });
    await batch.commit();

    // US-63: reporters are notified when a comment is added
    final reporters =
        report.reporterIds.isEmpty ? [report.reporterId] : report.reporterIds;
    await notificationRepo.sendToMany(
      userIds: reporters.where((id) => id != user.id).toList(),
      title: "New comment on ${report.trackingId}",
      body: "${comment.displayName}: ${comment.text}",
      reportId: report.id,
    );
  }

  /// US-59.3: admins can hide (or show again) an abusive comment.
  @override
  Future<void> setHidden(
      ReportModel report, CommentModel comment, bool hidden) async {
    return await _comments(report.id)
        .doc(comment.id)
        .update({'isHidden': hidden});
  }
}
