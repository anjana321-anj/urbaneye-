import 'package:flutter/material.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/services/after_photo_service.dart';
import 'package:urban_eye/viewmodel/offender_view_model.dart';
import 'package:urban_eye/viewmodel/rating_view_model.dart';
import 'package:urban_eye/viewmodel/report_filter.dart';

/// Department Admin dashboards and report actions.
/// US-15 Parking, US-22 Waste, US-30 Street Light, US-35 Road,
/// US-41 Water & Drainage, US-47 Construction
/// US-21 forward to traffic police, US-37 severity, US-55 merge,
/// US-73 bulk assignment
/// Sprint 5: US-49 shared reports, US-57 after photo to resolve
/// Sprint 6: US-19 repeat offenders, US-61 average rating
class AdminViewModel extends ChangeNotifier {
  final AdminRepo _adminRepo;

  AdminViewModel({required AdminRepo adminRepo}) : _adminRepo = adminRepo;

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

  String _clean(Object e) => e.toString().replaceFirst("Exception: ", "");

  // ---------------- dashboard data ----------------

  String? _department;

  String? get department => _department;

  List<ReportModel> _reports = [];

  final ReportFilter filter = ReportFilter();

  bool urgentOnTop = false; // US-41

  List<ReportModel> get reports =>
      filter.apply(_reports, urgentOnTop: urgentOnTop);

  // US-15 / US-22 count cards: New, In Progress, Resolved
  int get newCount =>
      _reports.where((r) => r.status == ReportStatus.submitted).length;

  int get inProgressCount => _reports
      .where((r) => [
            ReportStatus.verified,
            ReportStatus.assigned,
            ReportStatus.inProgress,
            ReportStatus.forwarded,
          ].contains(r.status))
      .length;

  int get resolvedCount =>
      _reports.where((r) => r.status == ReportStatus.resolved).length;

  // US-61.3 average rating of the department (Sprint 6)
  double? get averageRating => RatingViewModel.averageOf(_reports);

  int get ratedCount => RatingViewModel.ratedCount(_reports);

  // US-19.1 verified violations per number plate (parking, Sprint 6)
  Map<String, int> get violationsByPlate => OffenderViewModel.countByPlate(_reports);

  Future<void> loadDepartment(String department, {bool urgentFirst = false}) async {
    if (_department != department) {
      filter.clear();
      _selected.clear();
    }
    _department = department;
    urgentOnTop = urgentFirst;
    setLoading(true);
    setErrorMessage(null);
    try {
      _reports = (await _adminRepo.getDepartmentReports(department))
          .where((r) => r.status != ReportStatus.merged)
          .toList();
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  Future<void> refresh() async {
    if (_department != null) {
      await loadDepartment(_department!, urgentFirst: urgentOnTop);
    }
  }

  void applyFilter(void Function(ReportFilter f) change) {
    change(filter);
    notifyListeners();
  }

  /// Replaces one report in the list after an action (keeps UI in sync).
  Future<ReportModel?> _reload(String id) async {
    try {
      await refresh();
      for (final r in _reports) {
        if (r.id == id) return r;
      }
    } catch (_) {}
    return null;
  }

  // ---------------- actions ----------------

  Future<bool> _run(Future<void> Function() action) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await action();
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> verify(ReportModel report, UserModel actor) async {
    final ok = await _run(() =>
        _adminRepo.updateStatus(report, ReportStatus.verified, actor));
    if (ok) await _reload(report.id);
    return ok;
  }

  /// US-04.2 (Sprint 7): [fake] counts towards flagging the account.
  Future<bool> reject(ReportModel report, String reason, UserModel actor,
      {bool fake = false}) async {
    if (reason.trim().isEmpty) {
      setErrorMessage("Enter the reason for rejection");
      return false;
    }
    final ok = await _run(() =>
        _adminRepo.rejectReport(report, reason.trim(), actor, fake: fake));
    if (ok) await _reload(report.id);
    return ok;
  }

  Future<bool> changeStatus(
      ReportModel report, String status, UserModel actor) async {
    if (status == ReportStatus.rejected) {
      setErrorMessage("Use Reject to give a reason");
      return false;
    }
    if (status == ReportStatus.resolved) {
      setErrorMessage("Take the after photo to mark it Resolved");
      return false;
    }
    final ok =
        await _run(() => _adminRepo.updateStatus(report, status, actor));
    if (ok) await _reload(report.id);
    return ok;
  }

  /// US-57: camera photo within 100 m of the report, then Resolved.
  Future<bool> resolveWithAfterPhoto(ReportModel report, UserModel actor) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final photo = await AfterPhotoService.captureNear(report);
      if (photo == null) return false; // camera cancelled
      await _adminRepo.resolveWithAfterPhoto(report, photo, actor);
      await _reload(report.id);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> changeSeverity(
      ReportModel report, String severity, UserModel actor) async {
    final ok =
        await _run(() => _adminRepo.changeSeverity(report, severity, actor));
    if (ok) await _reload(report.id);
    return ok;
  }

  // ---------------- field workers ----------------

  List<UserModel> _workers = [];

  List<UserModel> get workers => _workers;

  Future<void> loadWorkers(String department) async {
    try {
      _workers = await _adminRepo.getFieldWorkers(department);
      notifyListeners();
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    }
  }

  Future<bool> assignWorker(
      ReportModel report, UserModel worker, UserModel actor) async {
    final ok =
        await _run(() => _adminRepo.assignWorker(report, worker, actor));
    if (ok) await _reload(report.id);
    return ok;
  }

  // ---------------- US-73 bulk assignment ----------------

  final Set<String> _selected = {};

  Set<String> get selected => _selected;

  bool get selectionMode => _selected.isNotEmpty;

  void toggleSelect(String reportId) {
    if (!_selected.remove(reportId)) _selected.add(reportId);
    notifyListeners();
  }

  void clearSelection() {
    _selected.clear();
    notifyListeners();
  }

  Future<bool> bulkAssign(UserModel worker, UserModel actor) async {
    final chosen = _reports.where((r) => _selected.contains(r.id)).toList();
    if (chosen.isEmpty) {
      setErrorMessage("Select at least one report");
      return false;
    }
    final ok = await _run(() => _adminRepo.bulkAssign(chosen, worker, actor));
    if (ok) {
      _selected.clear();
      await refresh();
    }
    return ok;
  }

  // ---------------- US-55 duplicates ----------------

  List<ReportModel> _duplicates = [];

  List<ReportModel> get duplicates => _duplicates;

  Future<void> findDuplicates(ReportModel report) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _duplicates = await _adminRepo.findDuplicates(report);
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> merge(
      ReportModel parent, List<ReportModel> chosen, UserModel actor) async {
    final ok =
        await _run(() => _adminRepo.mergeReports(parent, chosen, actor));
    if (ok) {
      _duplicates = [];
      await _reload(parent.id);
    }
    return ok;
  }

  // ---------------- US-21 traffic police ----------------

  String? _trafficPoliceEmail;

  String? get trafficPoliceEmail => _trafficPoliceEmail;

  Future<void> loadTrafficPoliceEmail() async {
    try {
      _trafficPoliceEmail = await _adminRepo.getTrafficPoliceEmail();
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> saveTrafficPoliceEmail(String email) async {
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email.trim())) {
      setErrorMessage("Enter a valid email address");
      return false;
    }
    final ok = await _run(() => _adminRepo.saveTrafficPoliceEmail(email));
    if (ok) _trafficPoliceEmail = email.trim().toLowerCase();
    return ok;
  }

  Future<bool> forwardToTrafficPolice(
      ReportModel report, UserModel actor) async {
    final ok =
        await _run(() => _adminRepo.forwardToTrafficPolice(report, actor));
    if (ok) await _reload(report.id);
    return ok;
  }

  // ---------------- US-09 reporter identity ----------------

  Future<Map<String, dynamic>?> reporterIdentity(String reportId) async {
    try {
      return await _adminRepo.getReporterIdentity(reportId);
    } catch (_) {
      return null;
    }
  }
}
