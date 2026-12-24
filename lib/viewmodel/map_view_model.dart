import 'package:flutter/material.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/repository/flood_area_repo.dart';
import 'package:urban_eye/repository/map_repo.dart';
import 'package:urban_eye/repository/road_closure_repo.dart';

/// Main city map
/// Sprint 5: US-40 Road condition layer, US-44 Waterlogging (last 24 hours)
/// Sprint 6: US-39 Road closures until their end date,
///           US-45 Flood-prone areas
/// Every layer can be turned on or off.
class MapViewModel extends ChangeNotifier {
  final MapRepo _mapRepo;
  final RoadClosureRepo _closureRepo;
  final FloodAreaRepo _floodRepo;

  MapViewModel({
    required MapRepo mapRepo,
    required RoadClosureRepo roadClosureRepo,
    required FloodAreaRepo floodAreaRepo,
  })  : _mapRepo = mapRepo,
        _closureRepo = roadClosureRepo,
        _floodRepo = floodAreaRepo;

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
  bool _showWater = true;
  bool _showClosures = true;
  bool _showFlood = false;

  bool get showRoad => _showRoad;
  bool get showWater => _showWater;
  bool get showClosures => _showClosures;
  bool get showFlood => _showFlood;

  void toggleRoad(bool value) {
    _showRoad = value;
    notifyListeners();
  }

  void toggleWater(bool value) {
    _showWater = value;
    notifyListeners();
  }

  void toggleClosures(bool value) {
    _showClosures = value;
    notifyListeners();
  }

  void toggleFlood(bool value) {
    _showFlood = value;
    notifyListeners();
  }

  List<ReportModel> _roadReports = [];
  List<ReportModel> _waterReports = [];
  List<RoadClosureModel> _closures = [];
  List<FloodAreaModel> _floodAreas = [];

  List<ReportModel> get roadReports => _showRoad ? _roadReports : [];
  List<ReportModel> get waterReports => _showWater ? _waterReports : [];
  List<RoadClosureModel> get closures => _showClosures ? _closures : [];
  List<FloodAreaModel> get floodAreas => _showFlood ? _floodAreas : [];

  int get closureCount => _closures.length;
  int get floodCount => _floodAreas.length;

  Future<void> loadLayers() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final results = await Future.wait([
        _mapRepo.getRoadReports(),
        _mapRepo.getRecentWaterlogging(),
      ]);
      _roadReports = results[0];
      _waterReports = results[1];
      _closures = await _closureRepo.getActiveClosures();
      _floodAreas = await _floodRepo.getFloodProneAreas();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }
}
