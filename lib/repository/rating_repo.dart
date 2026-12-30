import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F10 - Citizen Engagement
/// US-61 Rate resolution quality (1 - 5 stars + optional comment).
abstract class RatingRepo {
  Future<void> rateReport(
    ReportModel report,
    int stars,
    String comment,
    UserModel user,
  );
}
