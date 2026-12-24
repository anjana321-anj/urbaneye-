import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/feed_repo.dart';
import 'package:urban_eye/services/firestore_service.dart';
import 'package:urban_eye/services/priority_service.dart';

class FeedRepoImpl implements FeedRepo {
  final FirebaseFirestore firestore = appFirestore;

  /// US-14: only reports verified by the Department Admin are published.
  /// Filtering by category / ward / status is done in the ViewModel so no
  /// composite Firestore index is needed.
  @override
  Future<List<ReportModel>> getPublicFeed() async {
    final data = await firestore
        .collection(Collections.reports)
        .where('isPublished', isEqualTo: true)
        .get();

    List<ReportModel> feed = [];
    for (int i = 0; i < data.docs.length; i++) {
      final report = ReportModel.fromMap(data.docs[i].data());
      if (report.status == ReportStatus.withdrawn ||
          report.status == ReportStatus.merged ||
          report.isConfidential) {
        continue;
      }
      feed.add(report);
    }
    feed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return feed;
  }

  /// US-58: one upvote per user per report; upvotes raise the priority
  /// score (US-56), which is recalculated here.
  @override
  Future<ReportModel> upvote(String reportId, String userId) async {
    final ref = firestore.collection(Collections.reports).doc(reportId);

    return await firestore.runTransaction<ReportModel>((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) throw Exception("Report not found");
      final report = ReportModel.fromMap(data);

      if (report.upvoterIds.contains(userId)) {
        throw Exception("You have already upvoted this report");
      }
      if (report.reporterIds.contains(userId)) {
        throw Exception("You cannot upvote your own report");
      }

      final upvotes = report.upvotes + 1;
      final score = PriorityService.calculate(
        isUrgent: report.isUrgent,
        severity: report.severity,
        reportCount: report.reportCount,
        upvotes: upvotes,
      );

      tx.update(ref, {
        'upvotes': upvotes,
        'upvoterIds': FieldValue.arrayUnion([userId]),
        'priorityScore': score,
      });

      report.upvotes = upvotes;
      report.upvoterIds = [...report.upvoterIds, userId];
      report.priorityScore = score;
      return report;
    });
  }
}
