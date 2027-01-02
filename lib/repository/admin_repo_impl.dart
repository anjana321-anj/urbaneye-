import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/report_status_helper.dart';
import 'package:urban_eye/repository/spam_repo.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/services/priority_service.dart';

class AdminRepoImpl implements AdminRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final NotificationRepo notificationRepo;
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

  // ---------------- dashboards ----------------

  /// US-15/22/30/35/41/47: each dashboard lists only its own department,
  /// plus reports shared with it (US-49: debris on road -> Road Admin).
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

  /// US-69: Super Admin sees a copy of every report from all departments.
  @override
  Future<List<ReportModel>> getAllReports() async {
    final data = await firestore.collection(Collections.reports).get();
    return _toReports(data);
  }

  // ---------------- status / severity ----------------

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
    final all = await getDepartmentReports(report.department);
    final closed = [
      ReportStatus.merged,
      ReportStatus.withdrawn,
      ReportStatus.rejected,
      ReportStatus.resolved,
    ];

    return all.where((other) {
      if (other.id == report.id) return false;
      if (other.category != report.category) return false;
      if (closed.contains(other.status)) return false;
      final days = other.createdAt.difference(report.createdAt).inHours.abs() / 24;
      if (days > AppRules.duplicateDays) return false;
      final meters = LocationService.distanceInMeters(
        report.latitude,
        report.longitude,
        other.latitude,
        other.longitude,
      );
      return meters <= AppRules.duplicateRadiusMeters;
    }).toList();
  }

  /// The merged issue shows the number of reporters and every merged
  /// reporter receives the same status updates from now on.
  @override
  Future<void> mergeReports(
      ReportModel parent, List<ReportModel> duplicates, UserModel actor) async {
    if (duplicates.isEmpty) return;

    final batch = firestore.batch();
    final now = DateTime.now();
    final reporterIds = <String>{...parent.reporterIds};
    int reportCount = parent.reportCount;
    int upvotes = parent.upvotes;
    final upvoterIds = <String>{...parent.upvoterIds};
    final isUrgent = parent.isUrgent || duplicates.any((d) => d.isUrgent);

    for (final dup in duplicates) {
      reporterIds.addAll(dup.reporterIds.isEmpty ? [dup.reporterId] : dup.reporterIds);
      reportCount += dup.reportCount;
      for (final id in dup.upvoterIds) {
        if (upvoterIds.add(id)) upvotes++;
      }

      final entry = TimelineEntry(
        status: ReportStatus.merged,
        at: now,
        byId: actor.id,
        byName: "${actor.name} (${Roles.englishLabel(actor.role)})",
        remark: "Merged into ${parent.trackingId}",
      );
      batch.update(firestore.collection(Collections.reports).doc(dup.id), {
        'status': ReportStatus.merged,
        'mergedInto': parent.id,
        'isPublished': false,
        'timeline': FieldValue.arrayUnion([entry.toMap()]),
        'updatedAt': Timestamp.fromDate(now),
      });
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
      'updatedAt': Timestamp.fromDate(now),
    });
    await batch.commit();

    for (final dup in duplicates) {
      await notificationRepo.sendToMany(
        userIds: dup.reporterIds.isEmpty ? [dup.reporterId] : dup.reporterIds,
        title: "Report merged",
        body:
            "${dup.trackingId} was merged into ${parent.trackingId}. You will get the same updates.",
        reportId: parent.id,
      );
    }
  }

  // ---------------- US-21 traffic police ----------------

  @override
  Future<String?> getTrafficPoliceEmail() async {
    final snap =
        await firestore.collection(Collections.settings).doc('app').get();
    return snap.data()?['trafficPoliceEmail'] as String?;
  }

  @override
  Future<void> saveTrafficPoliceEmail(String email) async {
    return await firestore
        .collection(Collections.settings)
        .doc('app')
        .set({'trafficPoliceEmail': email.trim().toLowerCase()},
            SetOptions(merge: true));
  }

  @override
  Future<void> forwardToTrafficPolice(
      ReportModel report, UserModel actor) async {
    final email = await getTrafficPoliceEmail();
    if (email == null || email.isEmpty) {
      throw Exception("Traffic police email is not saved yet. Add it in dashboard settings.");
    }

    final mapLink =
        "https://www.google.com/maps?q=${report.latitude},${report.longitude}";
    final time = DateFormat('yyyy-MM-dd HH:mm').format(report.capturedAt);
    final photos =
        report.mediaUrls.map((u) => '<p><img src="$u" width="480"/></p>').join();

    await firestore.collection(Collections.mail).add({
      'to': [email],
      'reportId': report.id,
      'type': 'traffic_police',
      'createdAt': FieldValue.serverTimestamp(),
      'message': {
        'subject': "Illegal parking ${report.plateNumber ?? ''} - ${report.trackingId}",
        'html': '''
<h2>Illegal parking report forwarded by Kathmandu Metropolitan City</h2>
<p><b>Tracking ID:</b> ${report.trackingId}</p>
<p><b>Plate number:</b> ${report.plateNumber ?? 'Not read'}</p>
<p><b>Violation:</b> ${report.violationType ?? report.subCategory}</p>
<p><b>Time:</b> $time</p>
<p><b>Location:</b> Ward ${report.ward}, ${report.address} - <a href="$mapLink">map</a></p>
$photos
''',
      },
    });

    await statusHelper.changeStatus(
      report: report,
      status: ReportStatus.forwarded,
      actor: actor,
      remark: "Forwarded to traffic police ($email)",
      extra: {'forwardedAt': Timestamp.now()},
    );
  }

  // ---------------- US-09 / US-68 ----------------

  /// US-09: Department Admin and Super Admin can still see the reporter.
  /// US-47 / US-50: confidential (whistleblower) reports stay hidden.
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

  /// US-68: Super Admin can reassign a report manually.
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
