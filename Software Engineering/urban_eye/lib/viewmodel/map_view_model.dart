import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/repository/map_repo.dart';
import 'package:urban_eye/repository/road_closure_repo.dart';

class MapViewModel extends ChangeNotifier {
  final MapRepo _mapRepo;
  final RoadClosureRepo _closureRepo;

  MapViewModel({
    required MapRepo mapRepo,
    required RoadClosureRepo roadClosureRepo,
  })  : _mapRepo = mapRepo,
        _closureRepo = roadClosureRepo;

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

  bool _showRoad = true;
  bool _showClosures = true;

  bool get showRoad => _showRoad;
  bool get showClosures => _showClosures;

  void toggleRoad(bool value) {
    _showRoad = value;
    notifyListeners();
  }

  void toggleClosures(bool value) {
    _showClosures = value;
    notifyListeners();
  }

  List<ReportModel> _roadReports = [];
  List<RoadClosureModel> _closures = [];

  List<ReportModel> get roadReports => _showRoad ? _roadReports : [];
  List<RoadClosureModel> get closures => _showClosures ? _closures : [];

  int get closureCount => _closures.length;

  Future<void> loadLayers() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _roadReports = await _mapRepo.getRoadReports();
      _closures = await _closureRepo.getActiveClosures();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }
}