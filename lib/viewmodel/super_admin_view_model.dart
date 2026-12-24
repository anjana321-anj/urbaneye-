import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/department_stats.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/viewmodel/rating_view_model.dart';
import 'package:urban_eye/viewmodel/report_filter.dart';

/// US-70 Department-wise dashboard (Sprint 5)
/// US-69 Super Admin copy of all reports (filters: department, ward,
/// status, date, priority) and US-68 manual reassignment.
class SuperAdminViewModel extends ChangeNotifier {
  final AdminRepo _adminRepo;

  SuperAdminViewModel({required AdminRepo adminRepo}) : _adminRepo = adminRepo;

  bool _loading = false;

  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";

  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  List<ReportModel> _all = [];

  final ReportFilter filter = ReportFilter();

  List<ReportModel> get reports => filter.apply(_all);

  int get total => _all.length;
  int get pending => _all.where((r) => r.isOpen).length;
  int get resolved =>
      _all.where((r) => r.status == ReportStatus.resolved).length;
  int get urgent => _all.where((r) => r.isUrgent && r.isOpen).length;

  Future<void> getAllReports() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _all = await _adminRepo.getAllReports();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }

  void applyFilter(void Function(ReportFilter f) change) {
    change(filter);
    notifyListeners();
  }

  // ---------------- US-68 reassign ----------------

  List<UserModel> _admins = [];

  List<UserModel> get admins => _admins;

  Future<void> loadAdmins(String department) async {
    try {
      _admins = await _adminRepo.getDepartmentAdmins(department);
      notifyListeners();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  Future<bool> reassign(ReportModel report, UserModel admin) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _adminRepo.reassignAdmin(report, admin);
      _all = await _adminRepo.getAllReports();
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // ---------------- US-70 department-wise dashboard ----------------

  DateTimeRange? _statsRange;

  DateTimeRange? get statsRange => _statsRange;

  void setStatsRange(DateTimeRange? range) {
    _statsRange = range;
    notifyListeners();
  }

  /// Total, pending, resolved and overdue reports plus the average
  /// resolution time for each department, inside the chosen date range.
  List<DepartmentStats> get departmentStats {
    final range = _statsRange;
    final inRange = _all.where((r) {
      if (r.status == ReportStatus.withdrawn || r.status == ReportStatus.merged) {
        return false;
      }
      if (range == null) return true;
      final end = range.end.add(const Duration(days: 1));
      return !r.createdAt.isBefore(range.start) && r.createdAt.isBefore(end);
    }).toList();

    final now = DateTime.now();
    return Categories.all.map((category) {
      final reports = inRange.where((r) => r.department == category.key).toList();
      final resolved =
          reports.where((r) => r.status == ReportStatus.resolved).toList();
      final pending = reports.where((r) => r.isOpen).toList();
      final overdue = pending
          .where((r) => now.difference(r.createdAt).inDays >= AppRules.overdueDays)
          .length;

      Duration? average;
      final times = resolved
          .where((r) => r.resolvedAt != null)
          .map((r) => r.resolvedAt!.difference(r.createdAt))
          .toList();
      if (times.isNotEmpty) {
        final totalMinutes = times.fold<int>(0, (sum, d) => sum + d.inMinutes);
        average = Duration(minutes: totalMinutes ~/ times.length);
      }

      return DepartmentStats(
        department: category.key,
        total: reports.length,
        pending: pending.length,
        resolved: resolved.length,
        overdue: overdue,
        averageResolution: average,
        averageRating: RatingViewModel.averageOf(resolved), // US-61
        ratingCount: RatingViewModel.ratedCount(resolved),
      );
    }).toList();
  }
}
