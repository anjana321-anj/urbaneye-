import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/sla_config.dart';
import 'package:urban_eye/repository/sla_repo.dart';

/// US-72 SLA deadlines and auto-escalation
///  1. Super Admin sets the resolution time per category (and urgent
///     sub-categories, e.g. open manhole 24 hours)
///  2. reports past the deadline are marked "Overdue"
///  3. overdue reports are escalated to the Super Admin by email and a
///     dashboard alert (Cloud Function slaEscalation + overdueReports here)
class SlaViewModel extends ChangeNotifier {
  final SlaRepo _slaRepo;

  SlaViewModel({required SlaRepo slaRepo}) : _slaRepo = slaRepo;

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

  SlaConfig _sla = SlaConfig.defaults();

  SlaConfig get sla => _sla;

  bool _slaLoaded = false;

  bool get slaLoaded => _slaLoaded;

  Future<void> loadSla() async {
    setLoading(true);
    _sla = await _slaRepo.getSla();
    _slaLoaded = true;
    setLoading(false);
  }

  void setCategoryHours(String category, int hours) {
    _sla.categoryHours[category] = hours;
    notifyListeners();
  }

  void setSubCategoryHours(String subCategory, int? hours) {
    if (hours == null) {
      _sla.subCategoryHours.remove(subCategory);
    } else {
      _sla.subCategoryHours[subCategory] = hours;
    }
    notifyListeners();
  }

  /// Saves the times and gives open reports their new deadline.
  Future<int?> saveSla() async {
    final bad = [..._sla.categoryHours.values, ..._sla.subCategoryHours.values]
        .any((h) => h < 1 || h > 24 * 90);
    if (bad) {
      setErrorMessage("Each time must be between 1 hour and 90 days");
      return null;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _slaRepo.saveSla(_sla);
      return await _slaRepo.applyToOpenReports(_sla);
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return null;
    } finally {
      setLoading(false);
    }
  }

  // ---------------- overdue alert (Super Admin dashboard) ----------------

  List<ReportModel> _overdue = [];

  List<ReportModel> get overdue => _overdue;

  bool _overdueLoaded = false;

  bool get overdueLoaded => _overdueLoaded;

  Future<void> loadOverdue() async {
    try {
      _overdue = await _slaRepo.getOverdueReports();
    } catch (_) {
      _overdue = [];
    }
    _overdueLoaded = true;
    notifyListeners();
  }

  /// "3 days 4 hours late"
  static Duration lateBy(ReportModel report) {
    final due = report.dueAt ?? report.createdAt.add(const Duration(days: 7));
    return DateTime.now().difference(due);
  }
}
