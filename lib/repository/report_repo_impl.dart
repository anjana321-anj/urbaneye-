import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/timeline_entry.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/pole_repo.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/repository/routing_repo.dart';
import 'package:urban_eye/repository/sla_repo.dart';
import 'package:urban_eye/repository/spam_repo.dart';
import 'package:urban_eye/services/priority_service.dart';
import 'package:urban_eye/services/profanity_filter.dart';
import 'package:urban_eye/services/watermark_service.dart';

class ReportRepoImpl implements ReportRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;
  final RoutingRepo routingRepo;
  final NotificationRepo notificationRepo;
  final SpamRepo spamRepo; // US-04 (Sprint 7)
  final SlaRepo slaRepo; // US-72 (Sprint 7)
  final PoleRepo poleRepo; // US-33 (Sprint 7)

  ReportRepoImpl({
    required this.routingRepo,
    required this.notificationRepo,
    required this.spamRepo,
    required this.slaRepo,
    required this.poleRepo,
  });

  // ---------------- US-11 tracking ID ----------------

  /// UE-<CATEGORY>-<YEAR>-<NUMBER>, e.g. UE-ROD-2026-00042.
  /// A transaction on `counters/<CODE>-<YEAR>` keeps numbers unique.
  @override
  Future<String> generateTrackingId(String category) async {
    final code = Categories.byKey(category).code;
    final year = DateTime.now().year;
    final counterRef =
        firestore.collection(Collections.counters).doc("$code-$year");

    final number = await firestore.runTransaction<int>((tx) async {
      final snap = await tx.get(counterRef);
      final current = (snap.data()?['count'] as num?)?.toInt() ?? 0;
      final next = current + 1;
      tx.set(counterRef, {'count': next}, SetOptions(merge: true));
      return next;
    });

    return "UE-$code-$year-${number.toString().padLeft(5, '0')}";
  }

  // ---------------- US-05 + US-18 media upload ----------------

  Future<List<String>> _uploadMedia(
    String reportId,
    ReportDraft draft,
    String trackingId,
  ) async {
    final urls = <String>[];

    if (draft.video != null) {
      final ref = storage.ref("reports/$reportId/video.mp4");
      await ref.putFile(
        draft.video!,
        SettableMetadata(contentType: 'video/mp4'),
      );
      urls.add(await ref.getDownloadURL());
      return urls;
    }

    for (int i = 0; i < draft.photos.length; i++) {
      // US-18: date, time, GPS and tracking ID burnt into the photo
      final bytes = await WatermarkService.stamp(
        photo: draft.photos[i],
        capturedAt: draft.capturedAt,
        latitude: draft.latitude ?? 0,
        longitude: draft.longitude ?? 0,
        trackingId: trackingId,
      );
      final ref = storage.ref(
          "reports/$reportId/photo_${DateTime.now().millisecondsSinceEpoch}_$i.jpg");
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      urls.add(await ref.getDownloadURL());
    }
    return urls;
  }

  // ---------------- submit ----------------

  @override
  Future<ReportModel> submitReport(ReportDraft draft, UserModel user) async {
    // US-04.1 / 04.3: 10 reports per hour, blocked accounts cannot report
    await spamRepo.checkCanSubmit(user.id);

    final docRef = firestore.collection(Collections.reports).doc();
    final trackingId = await generateTrackingId(draft.category);
    final mediaUrls = await _uploadMedia(docRef.id, draft, trackingId);

    // US-68 automatic routing by category + ward
    final ward = draft.ward ?? 0;
    final admin = await routingRepo.findAdminFor(draft.category, ward);

    final isUrgent = Categories.isUrgent(
      subCategory: draft.subCategory,
      wasteTypes: draft.wasteTypes,
      waterDepth: draft.waterDepth,
    );
    final now = DateTime.now();
    final confidential =
        draft.isConfidential && draft.category == Categories.construction;
    final hideName = draft.isAnonymous || confidential;

    final report = ReportModel(
      id: docRef.id,
      trackingId: trackingId,
      category: draft.category,
      subCategory: draft.subCategory,
      description: ProfanityFilter.clean(draft.description.trim()), // US-04.4
      mediaUrls: mediaUrls,
      mediaType: draft.video != null ? 'video' : 'photo',
      latitude: draft.latitude ?? AppRules.defaultLat,
      longitude: draft.longitude ?? AppRules.defaultLng,
      address: draft.address,
      ward: ward,
      reporterId: user.id,
      // US-09: the public document never holds the real name of an
      // anonymous reporter; admins read it from the private sub-document.
      // US-50: a confidential report has no name anywhere.
      reporterName: hideName ? "Anonymous Citizen" : user.name,
      isAnonymous: hideName,
      isConfidential: confidential,
      reporterIds: [user.id],
      reportCount: 1,
      status: ReportStatus.submitted,
      timeline: [
        TimelineEntry(
          status: ReportStatus.submitted,
          at: now,
          byId: user.id,
          byName: hideName ? "Anonymous Citizen" : user.name,
        ),
      ],
      assignedAdminId: admin?.uid,
      assignedAdminEmail: admin?.email,
      assignedAdminName: admin?.name,
      violationType: draft.violationType,
      plateNumber: draft.plateNumber.trim().isEmpty
          ? null
          : draft.plateNumber.trim().toUpperCase(),
      wasteTypes: draft.wasteTypes,
      plateKey: draft.plateNumber.trim().isEmpty
          ? null
          : ReportModel.plateKeyOf(draft.plateNumber),
      poleId: draft.poleId.trim().isEmpty ? null : draft.poleId.trim().toUpperCase(),
      severity: draft.severity,
      waterDepth: draft.waterDepth,
      sharedDepartments: Categories.sharedDepartmentsFor(draft.subCategory),
      isUrgent: isUrgent,
      priorityScore: PriorityService.calculate(
        isUrgent: isUrgent,
        severity: draft.severity,
      ),
      capturedAt: draft.capturedAt,
      createdAt: now,
      updatedAt: now,
      // US-72: deadline from the Super Admin's SLA times
      dueAt: (await slaRepo.getSla()).dueFrom(now, draft.category, draft.subCategory),
    );

    await docRef.set(report.toMap());

    // US-33: the pole turns yellow ("Faulty") on the street light map
    if (report.poleId != null) {
      try {
        await poleRepo.markFaulty(report.poleId!, report.id);
      } catch (_) {}
    }

    // US-09: identity kept for Department Admin / Super Admin follow-up.
    // Phone and email never go into the public report (US-14).
    // US-50: confidential reports keep NO identity, not even for admins.
    if (!confidential) {
      await docRef.collection('private').doc('reporter').set({
        'uid': user.id,
        'name': user.name,
        'contact': user.contact,
        'email': user.email,
      });
    }

    // US-67 email + dashboard + push to the department admin
    if (admin != null) {
      try {
        await routingRepo.forwardToAdmin(report, admin);
      } catch (_) {
        // the report is saved; the admin still sees it in the dashboard
      }
    }

    // US-49: debris on the road is shared with the Road Admin as well
    for (final shared in report.sharedDepartments) {
      try {
        final sharedAdmin = await routingRepo.findAdminFor(shared, ward);
        if (sharedAdmin != null) {
          await routingRepo.forwardToAdmin(report, sharedAdmin);
        }
      } catch (_) {}
    }
    return report;
  }

  // ---------------- US-13 edit / withdraw ----------------

  @override
  Future<void> editReport(ReportModel report, ReportDraft draft) async {
    final ref = firestore.collection(Collections.reports).doc(report.id);

    List<String>? newMedia;
    if (draft.hasMedia) {
      newMedia = await _uploadMedia(report.id, draft, report.trackingId);
    }

    final isUrgent = Categories.isUrgent(
      subCategory: draft.subCategory,
      wasteTypes: draft.wasteTypes,
      waterDepth: draft.waterDepth,
    );

    String reporterName = "Anonymous Citizen";
    if (!draft.isAnonymous && !report.isConfidential) {
      final identity = await ref.collection('private').doc('reporter').get();
      reporterName = identity.data()?['name'] as String? ?? report.reporterName;
    }

    await firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final status = snap.data()?['status'];
      if (status != ReportStatus.submitted) {
        throw Exception("This report is already verified and can no longer be edited.");
      }
      // US-09 / US-14: the reporter's own timeline steps must follow the
      // anonymous choice, otherwise the real name stays public.
      final timeline = (snap.data()?['timeline'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .map((e) => e['byId'] == report.reporterId
              ? {...e, 'byName': reporterName}
              : e)
          .toList();
      tx.update(ref, {
        // tracking ID stays the same (US-13)
        'subCategory': draft.subCategory,
        'description': ProfanityFilter.clean(draft.description.trim()), // US-04.4
        'latitude': draft.latitude ?? report.latitude,
        'longitude': draft.longitude ?? report.longitude,
        'address': draft.address,
        'ward': draft.ward ?? report.ward,
        'isAnonymous': draft.isAnonymous || report.isConfidential,
        'reporterName': reporterName,
        'timeline': timeline,
        'violationType': draft.violationType,
        'plateNumber': draft.plateNumber.trim().isEmpty
            ? null
            : draft.plateNumber.trim().toUpperCase(),
        'wasteTypes': draft.wasteTypes,
        'plateKey': draft.plateNumber.trim().isEmpty
            ? null
            : ReportModel.plateKeyOf(draft.plateNumber),
        'poleId': draft.poleId.trim().isEmpty ? null : draft.poleId.trim().toUpperCase(),
        'severity': draft.severity,
        'waterDepth': draft.waterDepth,
        'sharedDepartments': Categories.sharedDepartmentsFor(draft.subCategory),
        'isUrgent': isUrgent,
        'priorityScore': PriorityService.calculate(
          isUrgent: isUrgent,
          severity: draft.severity,
          reportCount: report.reportCount,
          upvotes: report.upvotes,
        ),
        if (newMedia != null) 'mediaUrls': newMedia,
        if (newMedia != null)
          'mediaType': draft.video != null ? 'video' : 'photo',
        'updatedAt': Timestamp.now(),
      });
    });
  }

  @override
  Future<void> withdrawReport(ReportModel report, UserModel user) async {
    final ref = firestore.collection(Collections.reports).doc(report.id);
    final entry = TimelineEntry(
      status: ReportStatus.withdrawn,
      at: DateTime.now(),
      byId: user.id,
      byName: report.isAnonymous ? "Anonymous Citizen" : user.name,
      remark: "Withdrawn by reporter",
    );

    await firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.data()?['status'] != ReportStatus.submitted) {
        throw Exception("This report is already verified and can no longer be withdrawn.");
      }
      tx.update(ref, {
        'status': ReportStatus.withdrawn,
        'isPublished': false, // removed from public feed
        'timeline': FieldValue.arrayUnion([entry.toMap()]),
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // ---------------- US-62 reopen ----------------

  /// Reopen within 7 days of resolution with a reason and a new photo.
  /// The report goes back to "In Progress" and the admin is notified.
  @override
  Future<void> reopenReport(
      ReportModel report, String reason, File photo, UserModel user) async {
    final ref = firestore.collection(Collections.reports).doc(report.id);

    final bytes = await WatermarkService.stamp(
      photo: photo,
      capturedAt: DateTime.now(),
      latitude: report.latitude,
      longitude: report.longitude,
      trackingId: "${report.trackingId} REOPEN",
    );
    final photoRef = storage.ref(
        "reports/${report.id}/reopen_${DateTime.now().millisecondsSinceEpoch}.jpg");
    await photoRef.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    final photoUrl = await photoRef.getDownloadURL();

    final now = DateTime.now();
    final byName = report.isAnonymous ? "Anonymous Citizen" : user.name;
    final reopened = TimelineEntry(
      status: ReportStatus.reopened,
      at: now,
      byId: user.id,
      byName: byName,
      remark: reason.trim(),
    );
    final inProgress = TimelineEntry(
      status: ReportStatus.inProgress,
      at: now,
      byId: user.id,
      byName: byName,
      remark: "Reopened: ${reason.trim()}",
    );

    await firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) throw Exception("Report not found");
      if (!ReportModel.fromMap(data).canReopen) {
        throw Exception("This report can only be reopened within 7 days of being resolved.");
      }
      tx.update(ref, {
        'status': ReportStatus.inProgress,
        'timeline': FieldValue.arrayUnion([reopened.toMap(), inProgress.toMap()]),
        'reopenReason': reason.trim(),
        'reopenPhotoUrl': photoUrl,
        'reopenCount': FieldValue.increment(1),
        'afterPhotoUrl': null, // a new after photo is needed (US-57)
        'afterPhotoDistance': null,
        'updatedAt': Timestamp.fromDate(now),
      });
    });

    final notify = <String>[
      if (report.assignedAdminId != null) report.assignedAdminId!,
      if (report.assignedWorkerId != null) report.assignedWorkerId!,
    ];
    await notificationRepo.sendToMany(
      userIds: notify,
      title: "Report reopened",
      body: "${report.trackingId}: ${reason.trim()}",
      reportId: report.id,
    );
  }

  // ---------------- read ----------------

  @override
  Future<List<ReportModel>> getMyReports(String userId) async {
    // reporterIds also contains people whose reports were merged (US-55)
    final data = await firestore
        .collection(Collections.reports)
        .where('reporterIds', arrayContains: userId)
        .get();

    List<ReportModel> reports = [];
    for (int i = 0; i < data.docs.length; i++) {
      reports.add(ReportModel.fromMap(data.docs[i].data()));
    }
    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return reports;
  }

  @override
  Future<ReportModel> getReportById(String id) async {
    final response =
        await firestore.collection(Collections.reports).doc(id).get();
    final data = response.data();
    if (data == null) {
      throw Exception("Report not found");
    }
    return ReportModel.fromMap(data);
  }

  @override
  Stream<ReportModel?> watchReport(String id) {
    return firestore
        .collection(Collections.reports)
        .doc(id)
        .snapshots()
        .map((snap) {
      final data = snap.data();
      return data == null ? null : ReportModel.fromMap(data);
    });
  }

  /// US-11: anyone can search a report by its tracking ID.
  @override
  Future<ReportModel?> searchByTrackingId(String trackingId) async {
    final data = await firestore
        .collection(Collections.reports)
        .where('trackingId', isEqualTo: trackingId.trim().toUpperCase())
        .limit(1)
        .get();
    if (data.docs.isEmpty) return null;
    return ReportModel.fromMap(data.docs.first.data());
  }
}
