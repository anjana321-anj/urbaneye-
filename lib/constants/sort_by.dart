import 'package:urban_eye/constants/app_language.dart';

/// Sort options for dashboards (US-35, US-56).
enum SortBy { priority, severity, upvotes, newest }

extension SortByLabel on SortBy {
  String get label {
    switch (this) {
      case SortBy.priority:
        return tr("Priority score");
      case SortBy.severity:
        return tr("Severity");
      case SortBy.upvotes:
        return tr("Upvotes");
      case SortBy.newest:
        return tr("Newest");
    }
  }
}
