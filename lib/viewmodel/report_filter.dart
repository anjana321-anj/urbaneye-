import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';

/// Filters shared by the department dashboards and the Super Admin view.
/// US-15/22/30 filters: ward, date, status and type
/// US-35 sort by severity / upvotes    US-56 sort by priority by default
/// US-41 urgent reports on top        US-69 filter by department + priority
class ReportFilter {
  String? department;
  int? ward;
  String? status;
  bool activeOnly = false; // "In Progress" card: every status it counts
  String? type; // violation type / waste type / fault type (sub-category)
  DateTime? from;
  DateTime? to;
  bool urgentOnly = false;
  SortBy sortBy = SortBy.priority;

  bool get isEmpty =>
      department == null &&
      ward == null &&
      status == null &&
      !activeOnly &&
      type == null &&
      from == null &&
      to == null &&
      !urgentOnly;

  /// Shows one status (null = all) and leaves the "In Progress" group.
  void showStatus(String? value) {
    status = value;
    activeOnly = false;
  }

  /// Shows every status counted by the "In Progress" card.
  void showActive() {
    status = null;
    activeOnly = true;
  }

  void clear() {
    department = null;
    ward = null;
    showStatus(null);
    type = null;
    from = null;
    to = null;
    urgentOnly = false;
  }

  bool _matchesType(ReportModel r) {
    if (type == null) return true;
    if (r.subCategory == type) return true;
    if (r.violationType == type) return true;
    if (r.wasteTypes.contains(type)) return true;
    if (r.severity == type) return true;
    return false;
  }

  List<ReportModel> apply(List<ReportModel> reports,
      {bool urgentOnTop = false}) {
    final result = reports.where((r) {
      if (department != null && r.department != department) return false;
      if (ward != null && r.ward != ward) return false;
      if (status != null && r.status != status) return false;
      if (activeOnly && !ReportStatus.active.contains(r.status)) return false;
      if (urgentOnly && !r.isUrgent) return false;
      if (!_matchesType(r)) return false;
      if (from != null && r.createdAt.isBefore(from!)) return false;
      if (to != null &&
          r.createdAt.isAfter(to!.add(const Duration(days: 1)))) {
        return false;
      }
      return true;
    }).toList();

    int severityRank(String? s) {
      switch (s) {
        case Categories.severityDangerous:
          return 3;
        case Categories.severityMajor:
          return 2;
        case Categories.severityMinor:
          return 1;
        default:
          return 0;
      }
    }

    result.sort((a, b) {
      if (urgentOnTop && a.isUrgent != b.isUrgent) {
        return a.isUrgent ? -1 : 1;
      }
      switch (sortBy) {
        case SortBy.priority:
          return b.priorityScore.compareTo(a.priorityScore);
        case SortBy.severity:
          final s = severityRank(b.severity).compareTo(severityRank(a.severity));
          return s != 0 ? s : b.priorityScore.compareTo(a.priorityScore);
        case SortBy.upvotes:
          return b.upvotes.compareTo(a.upvotes);
        case SortBy.newest:
          return b.createdAt.compareTo(a.createdAt);
      }
    });
    return result;
  }
}
