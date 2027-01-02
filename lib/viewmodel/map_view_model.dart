import 'package:flutter/material.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/flood_area_repo.dart';
import 'package:urban_eye/repository/map_repo.dart';
import 'package:urban_eye/repository/parking_zone_repo.dart';
import 'package:urban_eye/services/parking_zone_geometry.dart';

/// Main city map (Sprint 5)
/// US-40 Road condition layer that can be turned on or off
/// US-44 Waterlogging layer (last 24 hours)
/// US-45 Flood-prone areas layer (Sprint 6)
class MapViewModel extends ChangeNotifier {
  final MapRepo _mapRepo;
  final FloodAreaRepo _floodRepo;

  MapViewModel({
    required MapRepo mapRepo,
    required FloodAreaRepo floodAreaRepo,
  })  : _mapRepo = mapRepo,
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
  bool _showFlood = false;

  bool get showRoad => _showRoad;
  bool get showWater => _showWater;
  bool get showFlood => _showFlood;

  void toggleRoad(bool value) {
    _showRoad = value;
    notifyListeners();
  }

  void toggleWater(bool value) {
    _showWater = value;
    notifyListeners();
  }

  void toggleFlood(bool value) {
    _showFlood = value;
    notifyListeners();
  }

  List<ReportModel> _roadReports = [];
  List<ReportModel> _waterReports = [];
  List<FloodAreaModel> _floodAreas = [];

  List<ReportModel> get roadReports => _showRoad ? _roadReports : [];
  List<ReportModel> get waterReports => _showWater ? _waterReports : [];
  List<FloodAreaModel> get floodAreas => _showFlood ? _floodAreas : [];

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
      _floodAreas = await _floodRepo.getFloodProneAreas();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }
}
