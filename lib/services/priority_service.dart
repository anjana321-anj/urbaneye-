import 'package:urban_eye/constants/report_categories.dart';

/// US-56: priority score from urgency, severity, number of reports and upvotes.
/// Recalculated whenever upvotes (US-58) or merges (US-55) change.
class PriorityService {
  static const int urgentPoints = 40;
  static const int perExtraReporter = 10;
  static const int perUpvote = 2;

  static int severityPoints(String? severity) {
    switch (severity) {
      case Categories.severityDangerous:
        return 30;
      case Categories.severityMajor:
        return 20;
      case Categories.severityMinor:
        return 10;
      default:
        return 10; // categories without a severity count as minor
    }
  }

  static int calculate({
    required bool isUrgent,
    String? severity,
    int reportCount = 1,
    int upvotes = 0,
  }) {
    final extraReporters = reportCount > 1 ? reportCount - 1 : 0;
    return (isUrgent ? urgentPoints : 0) +
        severityPoints(severity) +
        extraReporters * perExtraReporter +
        upvotes * perUpvote;
  }
}
