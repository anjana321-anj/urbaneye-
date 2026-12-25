import 'dart:io';

import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F12 - Field worker app
/// US-71 Field worker sees only their tasks, navigates to each location,
/// changes status to In Progress and uploads the after photo.
abstract class FieldWorkerRepo {
  Future<List<ReportModel>> getMyTasks(String workerId);
  Future<void> startWork(ReportModel report, UserModel worker);
  Future<void> completeWithAfterPhoto(
      ReportModel report, File afterPhoto, UserModel worker);
}
