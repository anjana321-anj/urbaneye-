class ReportStatus {
  static const String submitted = "submitted";
  static const String inProgress = "in_progress";
  static const String resolved = "resolved";
  static const String rejected = "rejected";
  static const String withdrawn = "withdrawn";
  static const String reopened = "reopened";
  static const String verified = "verified";
  static const String assigned = "assigned";
  static const String forwarded = "forwarded";
  static const String merged = "merged";
  static const String adminSelectable = "admin_selectable";

  static const List<String> open = [submitted, inProgress, reopened, verified, assigned, forwarded];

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
      case verified:
        return "Verified";
      case assigned:
        return "Assigned";
      case forwarded:
        return "Forwarded";
      case merged:
        return "Merged";
      default:
        return status;
    }
  }
}
