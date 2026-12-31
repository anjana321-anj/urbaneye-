import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

abstract class AdminRepo {
  Future<List<ReportModel>> getDepartmentReports(String department);
  Future<List<ReportModel>> getAllReports();

  Future<void> updateStatus(
    ReportModel report,
    String status,
    UserModel actor, {
    String? remark,
  });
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

  Future<Map<String, dynamic>?> getReporterIdentity(String reportId);
  Future<List<UserModel>> getDepartmentAdmins(String department);
  Future<void> reassignAdmin(ReportModel report, UserModel admin);
}