import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/rating_repo.dart';

class RatingViewModel extends ChangeNotifier {
  final RatingRepo _ratingRepo;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  RatingViewModel({required RatingRepo ratingRepo}) : _ratingRepo = ratingRepo;

  Future<bool> submitRating(ReportModel report, int rating, String feedback, UserModel user) async {
    if (rating < 1 || rating > 5) {
      _error = "Rating must be between 1 and 5 stars.";
      notifyListeners();
      return false;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _ratingRepo.submitRating(report, rating, feedback, user);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll("Exception: ", "");
      _loading = false;
      notifyListeners();
      return false;
    }
  }
}
