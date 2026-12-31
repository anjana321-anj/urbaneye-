import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/report_status_helper.dart';

class AdminRepoImpl implements AdminRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final NotificationRepo notificationRepo;
  final ReportStatusHelper statusHelper;

  AdminRepoImpl({required this.notificationRepo})
      : statusHelper = ReportStatusHelper(notificationRepo: notificationRepo);

  @override
  Future<void> rejectReport(
      ReportModel report, String reason, UserModel actor, {bool fake = false}) async {
    await statusHelper.changeStatus(
      report: report,
      status: ReportStatus.rejected,
      actor: actor,
      remark: reason,
      extra: {'rejectedAsFake': fake},
    );
  }

  List<ReportModel> _toReports(QuerySnapshot<Map<String, dynamic>> data) {
    List<ReportModel> reports = [];
    for (int i = 0; i < data.docs.length; i++) {
      reports.add(ReportModel.fromMap(data.docs[i].data()));
    }
    return reports;
  }

  @override
  Future<List<ReportModel>> getDepartmentReports(String department) async {
    final own = await firestore
        .collection(Collections.reports)
        .where('department', isEqualTo: department)
        .get();
    final shared = await firestore
        .collection(Collections.reports)
        .where('sharedDepartments', arrayContains: department)
        .get();
    return [..._toReports(own), ..._toReports(shared)]
        .where((r) => r.status != ReportStatus.withdrawn)
        .toList();
  }

  @override
  Future<List<ReportModel>> getAllReports() async {
    final data = await firestore.collection(Collections.reports).get();
    return _toReports(data);
  }

  @override
  Future<void> updateStatus(
    ReportModel report,
    String status,
    UserModel actor, {
    String? remark,
  }) async {
    return await statusHelper.changeStatus(
      report: report,
      status: status,
      actor: actor,
      remark: remark,
    );
  }

  @override
  Future<void> resolveWithAfterPhoto(
      ReportModel report, AfterPhoto photo, UserModel actor) async {
    return await statusHelper.resolveWithAfterPhoto(
      report: report,
      photo: photo,
      actor: actor,
    );
  }

  @override
  Future<void> changeSeverity(
      ReportModel report, String severity, UserModel actor) async {
    return await firestore
        .collection(Collections.reports)
        .doc(report.id)
        .update({
      'severity': severity,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<List<UserModel>> getFieldWorkers(String department) async {
    final data = await firestore
        .collection(Collections.users)
        .where('role', isEqualTo: Roles.fieldWorker)
        .where('department', isEqualTo: department)
        .get();
    return data.docs
        .map((d) => UserModel.fromMap(d.data()))
        .where((u) => u.isActive)
        .toList();
  }

  @override
  Future<void> assignWorker(
      ReportModel report, UserModel worker, UserModel actor) async {
    await statusHelper.changeStatus(
      report: report,
      status: ReportStatus.assigned,
      actor: actor,
      remark: "Assigned to ${worker.name}",
      extra: {
        'assignedWorkerId': worker.id,
        'assignedWorkerName': worker.name,
      },
    );
    await notificationRepo.send(
      userId: worker.id,
      title: "New task assigned",
      body: "${report.trackingId} - ${report.subCategory}, Ward ${report.ward}",
      reportId: report.id,
    );
  }

  @override
  Future<void> bulkAssign(
      List<ReportModel> reports, UserModel worker, UserModel actor) async {
    final batch = firestore.batch();
    final now = DateTime.now();

    for (final report in reports) {
      final entry = TimelineEntry(
        status: ReportStatus.assigned,
        at: now,
        byId: actor.id,
        byName: "${actor.name} (${Roles.englishLabel(actor.role)})",
        remark: "Assigned to ${worker.name}",
      );
      batch.update(firestore.collection(Collections.reports).doc(report.id), {
        'status': ReportStatus.assigned,
        'assignedWorkerId': worker.id,
        'assignedWorkerName': worker.name,
        'timeline': FieldValue.arrayUnion([entry.toMap()]),
        'updatedAt': Timestamp.fromDate(now),
      });
    }
    await batch.commit();

    final ids = reports.map((r) => r.trackingId).join(", ");
    await notificationRepo.send(
      userId: worker.id,
      title: "${reports.length} new tasks assigned",
      body: ids,
    );

    for (final report in reports) {
      final reporters =
          report.reporterIds.isEmpty ? [report.reporterId] : report.reporterIds;
      await notificationRepo.sendToMany(
        userIds: reporters,
        title: "Report Assigned",
        body: "${report.trackingId} is now Assigned",
        reportId: report.id,
      );
    }
  }

  @override
  Future<Map<String, dynamic>?> getReporterIdentity(String reportId) async {
    final report = await firestore
        .collection(Collections.reports)
        .doc(reportId)
        .get();
    if (report.data()?['isConfidential'] == true) return null;
    final snap = await firestore
        .collection(Collections.reports)
        .doc(reportId)
        .collection('private')
        .doc('reporter')
        .get();
    return snap.data();
  }

  @override
  Future<List<UserModel>> getDepartmentAdmins(String department) async {
    final data = await firestore
        .collection(Collections.users)
        .where('role', isEqualTo: Roles.deptAdmin)
        .where('department', isEqualTo: department)
        .get();
    return data.docs
        .map((d) => UserModel.fromMap(d.data()))
        .where((u) => u.isActive)
        .toList();
  }

  @override
  Future<void> reassignAdmin(ReportModel report, UserModel admin) async {
    await firestore.collection(Collections.reports).doc(report.id).update({
      'assignedAdminId': admin.id,
      'assignedAdminEmail': admin.email,
      'assignedAdminName': admin.name,
      'updatedAt': Timestamp.now(),
    });
    await notificationRepo.send(
      userId: admin.id,
      title: "Report reassigned to you",
      body: "${report.trackingId} - Ward ${report.ward}",
      reportId: report.id,
    );
  }
}