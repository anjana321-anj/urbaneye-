class ReportStatus {
  static const String submitted = "submitted";
  static const String inProgress = "in_progress";
  static const String resolved = "resolved";
  static const String rejected = "rejected";
  static const String withdrawn = "withdrawn";
  static const String reopened = "reopened";

  static const List<String> open = [submitted, inProgress, reopened];

  static String label(String status) {
    switch (status) {
      case submitted:
        return "Submitted";
      case inProgress:
        return "In Progress";
      case resolved:
        return "Resolved";
      case rejected:
        return "Rejected";
      case withdrawn:
        return "Withdrawn";
      case reopened:
        return "Reopened";
      default:
        return status;
    }
  }
}
