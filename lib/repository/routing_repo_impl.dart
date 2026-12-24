import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/routing_repo.dart';
import 'package:urban_eye/services/firestore_service.dart';

class RoutingRepoImpl implements RoutingRepo {
  final FirebaseFirestore firestore = appFirestore;
  final NotificationRepo notificationRepo;

  RoutingRepoImpl({required this.notificationRepo});

  // ---------------- US-68 ----------------

  @override
  Future<StaffModel?> findAdminFor(String category, int ward) async {
    final data = await firestore
        .collection(Collections.staff)
        .where('department', isEqualTo: category)
        .where('role', isEqualTo: Roles.deptAdmin)
        .where('isActive', isEqualTo: true)
        .get();

    final admins = data.docs.map((d) => StaffModel.fromMap(d.data())).toList();
    if (admins.isEmpty) return null;

    // 1. admin who covers exactly this ward
    for (final admin in admins) {
      if (admin.wards.contains(ward)) return admin;
    }
    // 2. department default admin
    for (final admin in admins) {
      if (admin.isDefault) return admin;
    }
    // 3. admin who covers all wards
    for (final admin in admins) {
      if (admin.wards.isEmpty) return admin;
    }
    return admins.first;
  }

  // ---------------- US-67 ----------------

  @override
  Future<void> forwardToAdmin(ReportModel report, StaffModel admin) async {
    final category = Categories.byKey(report.category);
    final mapLink =
        "https://www.google.com/maps?q=${report.latitude},${report.longitude}";
    final photo = report.coverImage;
    final reporter = report.isConfidential
        ? "Confidential"
        : (report.isAnonymous
            ? "Anonymous Citizen (identity visible in dashboard)"
            : report.reporterName);

    // Email is delivered by the Firebase "Trigger Email" extension, which
    // watches the `mail` collection and retries failed sends.
    await firestore.collection(Collections.mail).add({
      'to': [admin.email],
      'reportId': report.id,
      'type': 'new_report',
      'createdAt': FieldValue.serverTimestamp(),
      'message': {
        'subject':
            "${report.isUrgent ? '[URGENT] ' : ''}New ${category.nameEn} report ${report.trackingId}",
        'html': '''
<h2>New ${category.nameEn} report</h2>
<p><b>Tracking ID:</b> ${report.trackingId}</p>
<p><b>Sub-category:</b> ${report.subCategory}</p>
<p><b>Ward:</b> ${report.ward} &nbsp; <b>Address:</b> ${report.address}</p>
<p><b>Description:</b> ${report.description.isEmpty ? '-' : report.description}</p>
<p><b>Reporter:</b> $reporter</p>
<p><b>Priority score:</b> ${report.priorityScore}${report.isUrgent ? ' (URGENT)' : ''}</p>
<p><a href="$mapLink">Open location on map</a></p>
${photo != null ? '<p><img src="$photo" width="480"/></p>' : ''}
<p>Open the Urban Eye app to verify and act on this report.</p>
''',
      },
    });

    // Report also appears in the department dashboard (it is queried by
    // department), and the admin gets a push straight away (US-43 urgent).
    if (admin.uid != null) {
      await notificationRepo.send(
        userId: admin.uid!,
        title: report.isUrgent
            ? "URGENT: ${report.subCategory}"
            : "New ${category.nameEn} report",
        body: "${report.trackingId} - Ward ${report.ward}, ${report.address}",
        reportId: report.id,
      );
    }
  }
}
