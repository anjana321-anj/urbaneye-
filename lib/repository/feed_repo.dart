import 'package:urban_eye/model/report_model.dart';

/// Feature F02 / F10
/// US-14 Public issue feed with name or anonymous
/// US-58 Upvote / "I face this too"
abstract class FeedRepo {
  Future<List<ReportModel>> getPublicFeed();
  Future<ReportModel> upvote(String reportId, String userId);
}
