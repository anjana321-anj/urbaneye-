import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/rating_repo.dart';

/// US-61 Rate resolution quality
///  1. 1 to 5 stars with an optional comment
///  2. available for 7 days after resolution (ReportModel.canRate)
///  3. average rating on the department dashboard (averageOf)
class RatingViewModel extends ChangeNotifier {
  final RatingRepo _ratingRepo;

  RatingViewModel({required RatingRepo ratingRepo}) : _ratingRepo = ratingRepo;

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

  int _stars = 0;

  int get stars => _stars;

  void setStars(int value) {
    _stars = value;
    notifyListeners();
  }

  void reset() {
    _stars = 0;
    _error = "";
  }

  Future<bool> submit(ReportModel report, String comment, UserModel user) async {
    if (_stars < 1 || _stars > 5) {
      setErrorMessage("Tap the stars to give a rating");
      return false;
    }
    if (!report.canRate) {
      setErrorMessage("Rating is open for 7 days after the report is resolved");
      return false;
    }
    if (comment.trim().length > 300) {
      setErrorMessage("Comment can be up to 300 characters");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _ratingRepo.rateReport(report, _stars, comment, user);
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Average stars of the rated reports, or null when none is rated.
  static double? averageOf(List<ReportModel> reports) {
    final rated = reports.where((r) => r.rating != null).toList();
    if (rated.isEmpty) return null;
    final total = rated.fold<int>(0, (sum, r) => sum + r.rating!);
    return total / rated.length;
  }

  static int ratedCount(List<ReportModel> reports) =>
      reports.where((r) => r.rating != null).length;
}
