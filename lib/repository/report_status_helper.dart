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

    if (status == ReportStatus.verified) {
      update['isPublished'] = !report.isConfidential;
      update['rejectReason'] = null;
    }
    if (status == ReportStatus.rejected) {
      update['isPublished'] = false;
      update['rejectReason'] = remark;
    }

    int points = 0;
    if (status != ReportStatus.rejected &&
        status != ReportStatus.withdrawn &&
        status != ReportStatus.merged &&
        status != ReportStatus.submitted &&
        !report.pointsVerified) {
      points += AppRules.pointsVerified;
      update['pointsVerified'] = true;
    }
    if (status == ReportStatus.resolved && !report.pointsResolved) {
      points += AppRules.pointsResolvedBonus;
      update['pointsResolved'] = true;
    }

    await firestore
        .collection(Collections.reports)
        .doc(report.id)
        .update(update);

    if (points > 0) await _givePoints(report, points);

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

  Future<void> _givePoints(ReportModel report, int points) async {
    try {
      await firestore.collection(Collections.users).doc(report.reporterId).update({
        'points': FieldValue.increment(points),
      });
      await notificationRepo.send(
        userId: report.reporterId,
        title: "You earned $points civic points",
        body: "Thank you for reporting ${report.trackingId}.",
        reportId: report.id,
      );
    } catch (_) {}
  }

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