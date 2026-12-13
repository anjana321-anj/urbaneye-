import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';

/// Shared by the admin dashboards and the field worker app so every status
/// change behaves the same way:
///  - adds a timeline step with date, time and who updated it (US-12)
///  - publishes verified reports to the public feed (US-14)
///  - notifies every reporter, including merged ones (US-55, US-63)
class ReportStatusHelper {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final NotificationRepo notificationRepo;

  ReportStatusHelper({required this.notificationRepo});

  Future<void> changeStatus({
    required ReportModel report,
    required String status,
    required UserModel actor,
    String? remark,
    Map<String, dynamic> extra = const {},
  }) async {
    final entry = TimelineEntry(
      status: status,
      at: DateTime.now(),
      byId: actor.id,
      byName: "${actor.name} (${Roles.label(actor.role)})",
      remark: remark,
    );

    final update = <String, dynamic>{
      'status': status,
      'timeline': FieldValue.arrayUnion([entry.toMap()]),
      'updatedAt': Timestamp.now(),
      ...extra,
    };

    // US-14: an admin who assigns or moves a report on has accepted it, so it
    // is published too. Field workers may not write this field (rules).
    if (!actor.isFieldWorker &&
        (ReportStatus.active.contains(status) ||
            status == ReportStatus.resolved)) {
      update['isPublished'] = !report.isConfidential;
    }
    if (status == ReportStatus.verified) {
      update['rejectReason'] = null;
    }
    if (status == ReportStatus.rejected) {
      update['isPublished'] = false;
      update['rejectReason'] = remark;
    }

    await firestore
        .collection(Collections.reports)
        .doc(report.id)
        .update(update);

    final body = status == ReportStatus.rejected
        ? "${report.trackingId} was rejected: ${remark ?? ''}"
        : "${report.trackingId} is now ${ReportStatus.label(status)}";

    final reporters = report.reporterIds.isEmpty
        ? [report.reporterId]
        : report.reporterIds;

    await notificationRepo.sendToMany(
      userIds: reporters.where((id) => id != actor.id).toList(),
      title: "Report ${ReportStatus.label(status)}",
      body: body,
      reportId: report.id,
    );
  }
}
