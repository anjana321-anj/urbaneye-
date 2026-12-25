import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

abstract class RatingRepo {
  Future<void> submitRating(ReportModel report, int rating, String feedback, UserModel user);
}
