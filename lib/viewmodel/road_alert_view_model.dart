import 'package:flutter/material.dart';
import 'package:urban_eye/model/road_alert_model.dart';
import 'package:urban_eye/repository/road_alert_repo.dart';

class RoadAlertViewModel extends ChangeNotifier {
  final RoadAlertRepo _repo;

  RoadAlertViewModel({required RoadAlertRepo roadAlertRepo})
      : _repo = roadAlertRepo;

  String? _error;
  String? get error => _error;

  Stream<List<RoadAlertModel>> watchAlerts() => _repo.watchAlerts();

  Future<bool> addAlert(RoadAlertModel alert) =>
      _run(() => _repo.addAlert(alert));

  Future<bool> deleteAlert(String id) => _run(() => _repo.deleteAlert(id));

  Future<bool> _run(Future<void> Function() action) async {
    _error = null;
    try {
      await action();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}
