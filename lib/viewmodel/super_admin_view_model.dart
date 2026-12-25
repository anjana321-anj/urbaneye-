import 'package:flutter/material.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/viewmodel/report_filter.dart';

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

  List<dynamic> _departmentStats = [];
  List<dynamic> get departmentStats => _departmentStats;

  String _statsRange = 'all';
  String get statsRange => _statsRange;

  void setStatsRange(String range) {
    _statsRange = range;
    notifyListeners();
  }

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
}
