import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/field_worker_repo.dart';
import 'package:urban_eye/services/after_photo_service.dart';

/// US-71 Field worker app with tasks and navigation
/// US-57 after photo within 100 m to resolve
class FieldWorkerViewModel extends ChangeNotifier {
  final FieldWorkerRepo _fieldWorkerRepo;

  FieldWorkerViewModel({required FieldWorkerRepo fieldWorkerRepo})
      : _fieldWorkerRepo = fieldWorkerRepo;

  bool _loading = false;

  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";

  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  String _clean(Object e) => e.toString().replaceFirst("Exception: ", "");

  List<ReportModel> _tasks = [];

  List<ReportModel> get openTasks => _tasks.where((t) => t.isOpen).toList();

  List<ReportModel> get doneTasks => _tasks.where((t) => !t.isOpen).toList();

  Future<void> getMyTasks(String workerId) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _tasks = await _fieldWorkerRepo.getMyTasks(workerId);
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  /// Navigate button opens the route to the report location.
  Future<bool> navigateTo(ReportModel report) async {
    final uri = Uri.parse(
        "https://www.google.com/maps/dir/?api=1&destination=${report.latitude},${report.longitude}&travelmode=driving");
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) setErrorMessage("Could not open maps");
    return ok;
  }

  Future<bool> startWork(ReportModel report, UserModel worker) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _fieldWorkerRepo.startWork(report, worker);
      _tasks = await _fieldWorkerRepo.getMyTasks(worker.id);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// US-57: the "after" photo is taken with the camera within 100 m of
  /// the report location; then the task is marked Resolved.
  Future<bool> completeTask(ReportModel report, UserModel worker) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final photo = await AfterPhotoService.captureNear(report);
      if (photo == null) return false; // camera cancelled
      await _fieldWorkerRepo.completeWithAfterPhoto(report, photo, worker);
      _tasks = await _fieldWorkerRepo.getMyTasks(worker.id);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
