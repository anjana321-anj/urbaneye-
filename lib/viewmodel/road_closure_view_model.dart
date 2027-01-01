import 'package:flutter/material.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/repository/road_closure_repo.dart';

/// US-39 Road closure and repair alerts
///  1. Road Admin posts a closure with road name, reason, start and end date
///  2. citizens in nearby wards receive a notification (Cloud Function)
///  3. closed roads are shown on the map until the end date
class RoadClosureViewModel extends ChangeNotifier {
  final RoadClosureRepo _repo;

  RoadClosureViewModel({required RoadClosureRepo roadClosureRepo})
      : _repo = roadClosureRepo;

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

  Stream<List<RoadClosureModel>> watchClosures() => _repo.watchClosures();

  String? validate(RoadClosureModel c) {
    if (c.roadName.trim().length < 3) return "Enter the road name";
    if (c.reason.trim().length < 3) return "Enter the reason for the closure";
    if (c.endDate.isBefore(c.startDate)) {
      return "End date must be on or after the start date";
    }
    if (c.ward < 1) return "Select the ward of the road";
    if (c.nearbyWards.isEmpty) return "Select the wards to alert";
    return null;
  }

  Future<bool> saveClosure(RoadClosureModel closure) async {
    final problem = validate(closure);
    if (problem != null) {
      setErrorMessage(problem);
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      closure.roadName = closure.roadName.trim();
      closure.reason = closure.reason.trim();
      await _repo.saveClosure(closure);
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deleteClosure(RoadClosureModel closure) async {
    try {
      await _repo.deleteClosure(closure.id);
      return true;
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
      return false;
    }
  }
}
