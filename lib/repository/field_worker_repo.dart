import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F12 - Field worker app
/// US-71 Field worker sees only their tasks, navigates to each location,
/// changes status to In Progress and uploads the after photo.
/// US-57 the after photo must be taken within 100 m of the report.
abstract class FieldWorkerRepo {
  Future<List<ReportModel>> getMyTasks(String workerId);
  Future<void> startWork(ReportModel report, UserModel worker);
  Future<void> completeWithAfterPhoto(
      ReportModel report, AfterPhoto afterPhoto, UserModel worker);
}
