import 'package:flutter/material.dart';
import 'package:urban_eye/model/comment_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/comment_repo.dart';

/// US-59 Comments on reports
class CommentViewModel extends ChangeNotifier {
  final CommentRepo _commentRepo;

  CommentViewModel({required CommentRepo commentRepo})
      : _commentRepo = commentRepo;

  bool _loading = false;

  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";

  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  // US-59.2: comment with name or as "Anonymous Citizen"
  bool _anonymous = false;

  bool get anonymous => _anonymous;

  void setAnonymous(bool value) {
    _anonymous = value;
    notifyListeners();
  }

  Stream<List<CommentModel>> watchComments(String reportId) =>
      _commentRepo.watchComments(reportId);

  Future<bool> addComment(ReportModel report, UserModel user, String text) async {
    if (text.trim().isEmpty) {
      setErrorMessage("Write a comment first");
      return false;
    }
    if (text.trim().length > 500) {
      setErrorMessage("Comment is too long (max 500 characters)");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _commentRepo.addComment(report, user, text, anonymous: _anonymous);
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// US-59.3: admins hide abusive comments.
  Future<bool> setHidden(ReportModel report, CommentModel comment, bool hidden) async {
    try {
      await _commentRepo.setHidden(report, comment, hidden);
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
      return false;
    }
  }
}
