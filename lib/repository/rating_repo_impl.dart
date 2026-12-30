import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/rating_repo.dart';

class RatingRepoImpl implements RatingRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final NotificationRepo notificationRepo;

  RatingRepoImpl({required this.notificationRepo});

  /// The rating is saved on the report, so each department dashboard can
  /// show the average (US-61.3). The assigned admin is told about it.
  @override
  Future<void> rateReport(
    ReportModel report,
    int stars,
    String comment,
    UserModel user,
  ) async {
    await firestore.collection(Collections.reports).doc(report.id).update({
      'rating': stars,
      'ratingComment': comment.trim().isEmpty ? null : comment.trim(),
      'ratedAt': Timestamp.now(),
    });
    if (report.assignedAdminId != null) {
      try {
        await notificationRepo.send(
          userId: report.assignedAdminId!,
          title: "New rating: $stars/5",
          body: "${report.trackingId} was rated $stars star(s) by the reporter.",
          reportId: report.id,
        );
      } catch (_) {}
    }
  }
}
