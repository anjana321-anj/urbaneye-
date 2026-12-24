import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/field_worker_repo.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/report_status_helper.dart';
import 'package:urban_eye/services/firestore_service.dart';

class FieldWorkerRepoImpl implements FieldWorkerRepo {
  final FirebaseFirestore firestore = appFirestore;
  final ReportStatusHelper statusHelper;

  FieldWorkerRepoImpl({required NotificationRepo notificationRepo})
      : statusHelper = ReportStatusHelper(notificationRepo: notificationRepo);

  /// Field worker sees only tasks assigned to them.
  @override
  Future<List<ReportModel>> getMyTasks(String workerId) async {
    final data = await firestore
        .collection(Collections.reports)
        .where('assignedWorkerId', isEqualTo: workerId)
        .get();

    List<ReportModel> tasks = [];
    for (int i = 0; i < data.docs.length; i++) {
      tasks.add(ReportModel.fromMap(data.docs[i].data()));
    }
    // open tasks first, highest priority first
    tasks.sort((a, b) {
      if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
      return b.priorityScore.compareTo(a.priorityScore);
    });
    return tasks;
  }

  @override
  Future<void> startWork(ReportModel report, UserModel worker) async {
    return await statusHelper.changeStatus(
      report: report,
      status: ReportStatus.inProgress,
      actor: worker,
      remark: "Work started on site",
    );
  }

  @override
  Future<void> completeWithAfterPhoto(
      ReportModel report, AfterPhoto afterPhoto, UserModel worker) async {
    return await statusHelper.resolveWithAfterPhoto(
      report: report,
      photo: afterPhoto,
      actor: worker,
    );
  }
}
