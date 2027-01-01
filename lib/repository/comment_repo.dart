import 'package:urban_eye/model/comment_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F10 - Citizen Engagement
/// US-59 Comments on reports (admins can hide abusive comments)
/// US-63 a notification is sent when a comment is added
abstract class CommentRepo {
  Stream<List<CommentModel>> watchComments(String reportId);
  Future<void> addComment(
    ReportModel report,
    UserModel user,
    String text, {
    bool anonymous = false,
  });
  Future<void> setHidden(ReportModel report, CommentModel comment, bool hidden);
}
