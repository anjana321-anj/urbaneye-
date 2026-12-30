import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Department Admin dashboards (one per department) and Super Admin view.
/// US-15 Parking  US-22 Waste  US-30 Street Light  US-35 Road
/// US-41 Water & Drainage  US-47 Construction
/// US-21 Forward to traffic police   US-37 change severity
/// US-55 Duplicate merging           US-73 Bulk task assignment
/// US-68 Manual reassignment         US-69 Super Admin copy of all reports
/// Sprint 5: US-49 shared reports (debris -> Road Admin)
///           US-57 resolve only with an after photo
/// Sprint 7: US-04 reject as fake
abstract class AdminRepo {
  Future<List<ReportModel>> getDepartmentReports(String department);
  Future<List<ReportModel>> getAllReports();

  Future<void> updateStatus(
    ReportModel report,
    String status,
    UserModel actor, {
    String? remark,
  });
  /// US-04.2: reject; "fake" counts towards flagging the account.
  Future<void> rejectReport(
      ReportModel report, String reason, UserModel actor, {bool fake = false});
  Future<void> resolveWithAfterPhoto(
      ReportModel report, AfterPhoto photo, UserModel actor);
  Future<void> changeSeverity(
      ReportModel report, String severity, UserModel actor);

  Future<List<UserModel>> getFieldWorkers(String department);
  Future<void> assignWorker(
      ReportModel report, UserModel worker, UserModel actor);
  Future<void> bulkAssign(
      List<ReportModel> reports, UserModel worker, UserModel actor);

  Future<List<ReportModel>> findDuplicates(ReportModel report);
  Future<void> mergeReports(
      ReportModel parent, List<ReportModel> duplicates, UserModel actor);

  Future<String?> getTrafficPoliceEmail();
  Future<void> saveTrafficPoliceEmail(String email);
  Future<void> forwardToTrafficPolice(ReportModel report, UserModel actor);

  Future<Map<String, dynamic>?> getReporterIdentity(String reportId);
  Future<List<UserModel>> getDepartmentAdmins(String department);
  Future<void> reassignAdmin(ReportModel report, UserModel admin);
}
