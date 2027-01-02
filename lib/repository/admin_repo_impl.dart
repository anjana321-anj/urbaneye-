import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/repository/report_status_helper.dart';
import 'package:urban_eye/repository/spam_repo.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/services/priority_service.dart';

class AdminRepoImpl implements AdminRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final ReportStatusHelper statusHelper;
  final SpamRepo spamRepo; // US-04 (Sprint 7)

  AdminRepoImpl({required this.notificationRepo, required this.spamRepo})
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
    if (fake && !report.rejectedAsFake) {
      try {
        await spamRepo.recordFakeReport(report.reporterId);
      } catch (_) {}
    }
  }

  List<ReportModel> _toReports(QuerySnapshot<Map<String, dynamic>> data) {
    List<ReportModel> reports = [];
    for (int i = 0; i < data.docs.length; i++) {
      reports.add(ReportModel.fromMap(data.docs[i].data()));
    }
    return reports;
  }

  @override
  Future<List<ReportModel>> getAdminReports({
    required String department,
    int? ward,
  }) async {
    Query<Map<String, dynamic>> query = firestore
        .collection(Collections.reports)
        .where('category', isEqualTo: department);

    if (ward != null && ward > 0) {
      query = query.where('ward', isEqualTo: ward);
    }

    final data = await query.get();
    final reports = _toReports(data);
    reports.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return reports;
  }

  @override
  Future<List<ReportModel>> getUnassignedReports(String department) async {
    final data = await firestore
        .collection(Collections.reports)
        .where('category', isEqualTo: department)
        .where('status', isEqualTo: ReportStatus.verified)
        .where('assignedWorkerId', isNull: true)
        .get();

    final reports = _toReports(data);
    reports.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return reports;
  }

  @override
  Future<void> verifyReport(ReportModel report, UserModel actor) async {
    await statusHelper.changeStatus(
      report: report,
      status: ReportStatus.verified,
      actor: actor,
    );
  }

  @override
  Future<void> assignWorker({
    required ReportModel report,
    required String workerId,
    required String workerName,
    required UserModel actor,
  }) async {
    await statusHelper.changeStatus(
      report: report,
      status: ReportStatus.assigned,
      actor: actor,
      remark: "Assigned to $workerName",
      extra: {
        'assignedWorkerId': workerId,
        'assignedWorkerName': workerName,
      },
    );
  }

  @override
  Future<void> bulkAssign({
    required List<ReportModel> reports,
    required String workerId,
    required String workerName,
    required UserModel actor,
  }) async {
    for (final r in reports) {
      await assignWorker(
        report: r,
        workerId: workerId,
        workerName: workerName,
        actor: actor,
      );
    }
  }

  @override
  Future<void> reassignAdmin({
    required ReportModel report,
    required String newAdminId,
    required String newAdminEmail,
    required String newAdminName,
    required UserModel actor,
  }) async {
    await statusHelper.changeStatus(
      report: report,
      status: report.status,
      actor: actor,
      remark: "Forwarded to $newAdminName",
      extra: {
        'assignedAdminId': newAdminId,
        'assignedAdminEmail': newAdminEmail,
        'assignedAdminName': newAdminName,
      },
    );
  }

  @override
  Future<void> resolveWithAfterPhoto({
    required ReportModel report,
    required AfterPhoto photo,
    required UserModel actor,
  }) async {
    await statusHelper.resolveWithAfterPhoto(
      report: report,
      photo: photo,
      actor: actor,
    );
  }

  /// US-57: Resolved needs an after photo taken within 100 m.
  @override
  Future<void> resolveWithAfterPhoto(
      ReportModel report, AfterPhoto photo, UserModel actor) async {
    return await statusHelper.resolveWithAfterPhoto(
      report: report,
      photo: photo,
      actor: actor,
    );
  }

  /// US-37: Road Admin can change the severity after inspection.
  @override
  Future<void> changeSeverity(
      ReportModel report, String severity, UserModel actor) async {
    return await firestore
        .collection(Collections.reports)
        .doc(report.id)
        .update({
      'severity': severity,
      'priorityScore': PriorityService.calculate(
        isUrgent: report.isUrgent,
        severity: severity,
        reportCount: report.reportCount,
        upvotes: report.upvotes,
      ),
      'updatedAt': Timestamp.now(),
    });
  }

  // ---------------- assignment ----------------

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

  /// US-73: many reports to one field worker in one action, and the worker
  /// receives ONE notification listing all new tasks.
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
        'isPublished': !report.isConfidential, // US-14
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

  // ---------------- US-55 duplicates ----------------

  /// Same category, within 50 m and 7 days.
  @override
  Future<List<ReportModel>> findDuplicates(ReportModel report) async {
    final data = await firestore
        .collection(Collections.reports)
        .where('category', isEqualTo: report.category)
        .get();

    final reports = _toReports(data);
    return reports.where((other) {
      if (other.id == report.id) return false;
      if (other.status == ReportStatus.merged ||
          other.status == ReportStatus.rejected ||
          other.status == ReportStatus.withdrawn) {
        return false;
      }
      final dist = LocationService.distanceMeters(
        report.latitude,
        report.longitude,
        other.latitude,
        other.longitude,
      );
      final minutes =
          other.createdAt.difference(report.createdAt).inMinutes.abs();
      return dist <= 50 && minutes <= 1440;
    }).toList();
  }

  @override
  Future<void> mergeReports({
    required ReportModel primary,
    required List<ReportModel> duplicates,
    required UserModel actor,
  }) async {
    final batch = firestore.batch();
    final now = DateTime.now();
    final reporterIds = <String>{...parent.reporterIds};
    int reportCount = parent.reportCount;
    int upvotes = parent.upvotes;
    final upvoterIds = <String>{...parent.upvoterIds};
    final isUrgent = parent.isUrgent || duplicates.any((d) => d.isUrgent);

    for (final dup in duplicates) {
      final dupRef = firestore.collection(Collections.reports).doc(dup.id);
      final entry = TimelineEntry(
        status: ReportStatus.merged,
        at: DateTime.now(),
        byId: actor.id,
        byName: actor.name,
        remark: "Merged into ${primary.trackingId}",
      );
      batch.update(dupRef, {
        'status': ReportStatus.merged,
        'isPublished': false,
        'timeline': FieldValue.arrayUnion([entry.toMap()]),
        'updatedAt': Timestamp.now(),
      });
      reporterIds.addAll(dup.reporterIds);
      newCount += dup.reportCount;
    }

    batch.update(firestore.collection(Collections.reports).doc(parent.id), {
      'reporterIds': reporterIds.toList(),
      'reportCount': reportCount,
      'upvotes': upvotes,
      'upvoterIds': upvoterIds.toList(),
      'isUrgent': isUrgent,
      'priorityScore': PriorityService.calculate(
        isUrgent: isUrgent,
        severity: parent.severity,
        reportCount: reportCount,
        upvotes: upvotes,
      ),
      'updatedAt': Timestamp.now(),
    });

    await batch.commit();
  }

  @override
  Future<List<ReportModel>> getAllReports() async {
    final data = await firestore.collection(Collections.reports).get();
    final reports = _toReports(data);
    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return reports;
  }
}
