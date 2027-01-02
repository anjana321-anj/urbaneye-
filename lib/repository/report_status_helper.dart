import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/services/watermark_service.dart';

/// Shared by the admin dashboards and the field worker app so every status
/// change behaves the same way:
///  - adds a timeline step with date, time and who updated it (US-12)
///  - publishes verified reports to the public feed (US-14)
///  - notifies every reporter, including merged ones (US-55, US-63)
///  - "Resolved" only with an after photo taken near the report (US-57)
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
      byName: "${actor.name} (${Roles.englishLabel(actor.role)})",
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
        : "${report.trackingId} is now ${ReportStatus.englishLabel(status)}";

    final reporters = report.reporterIds.isEmpty
        ? [report.reporterId]
        : report.reporterIds;

    await notificationRepo.sendToMany(
      userIds: reporters.where((id) => id != actor.id).toList(),
      title: "Report ${ReportStatus.englishLabel(status)}",
      body: body,
      reportId: report.id,
    );
  }

  /// US-57: upload the after photo (stamped with date, time and GPS) and
  /// mark the report Resolved. Used by admins and field workers.
  Future<void> resolveWithAfterPhoto({
    required ReportModel report,
    required AfterPhoto photo,
    required UserModel actor,
  }) async {
    final bytes = await WatermarkService.stamp(
      photo: photo.file,
      capturedAt: DateTime.now(),
      latitude: photo.latitude,
      longitude: photo.longitude,
      trackingId: "${report.trackingId} AFTER",
    );
    final ref = FirebaseStorage.instance.ref(
        "reports/${report.id}/after_${DateTime.now().millisecondsSinceEpoch}.jpg");
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    final url = await ref.getDownloadURL();

    await changeStatus(
      report: report,
      status: ReportStatus.resolved,
      actor: actor,
      remark: "After photo taken ${photo.distanceMeters.round()} m from the report",
      extra: {
        'afterPhotoUrl': url,
        'afterPhotoDistance': photo.distanceMeters,
      },
    );
  }
}
