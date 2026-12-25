import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/rating_repo.dart';
import 'package:urban_eye/repository/report_repo.dart';

class RatingRepoImpl implements RatingRepo {
  final ReportRepo _reportRepo;

  RatingRepoImpl({required ReportRepo reportRepo}) : _reportRepo = reportRepo;

  @override
  Future<void> submitRating(ReportModel report, int rating, String feedback, UserModel user) async {
    await _reportRepo.rateResolutionQuality(report, rating, feedback, user);
  }
}
