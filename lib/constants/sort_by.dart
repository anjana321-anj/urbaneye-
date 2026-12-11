/// Sort options for dashboards (US-35, US-56).
enum SortBy { priority, severity, upvotes, newest }

extension SortByLabel on SortBy {
  String get label {
    switch (this) {
      case SortBy.priority:
        return "Priority score";
      case SortBy.severity:
        return "Severity";
      case SortBy.upvotes:
        return "Upvotes";
      case SortBy.newest:
        return "Newest";
    }
  }
}
