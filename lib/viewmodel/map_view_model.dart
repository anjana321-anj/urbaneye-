import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/parking_zone_model.dart';
import 'package:urban_eye/repository/map_repo.dart';
import 'package:urban_eye/repository/parking_zone_repo.dart';
import 'package:urban_eye/services/parking_zone_geometry.dart';

/// Main city map (Sprint 5)
/// US-40 Road condition layer that can be turned on or off
/// US-44 Waterlogging layer (last 24 hours)
class MapViewModel extends ChangeNotifier {
  final MapRepo _mapRepo;
  final ParkingZoneRepo _parkingZoneRepo;

  MapViewModel({required MapRepo mapRepo, required ParkingZoneRepo parkingZoneRepo})
      : _mapRepo = mapRepo,
        _parkingZoneRepo = parkingZoneRepo;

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
  bool _showZones = true;

  bool get showRoad => _showRoad;
  bool get showWater => _showWater;
  bool get showZones => _showZones;
  int get zoneCount => _zones.length;
  List<ParkingZoneModel> get zones => _showZones ? _zones : [];
  List<ParkingZoneModel> _zones = [];

  ParkingZoneModel? zoneAt(double lat, double lng) {
    for (final zone in zones) {
      if (ParkingZoneGeometry.contains(zone, lat, lng)) return zone;
    }
    return null;
  }

  void toggleZones(bool value) {
    _showZones = value;
    notifyListeners();
  }

  void toggleRoad(bool value) {
    _showRoad = value;
    notifyListeners();
  }

  void toggleWater(bool value) {
    _showWater = value;
    notifyListeners();
  }

  List<ReportModel> _roadReports = [];
  List<ReportModel> _waterReports = [];

  List<ReportModel> get roadReports => _showRoad ? _roadReports : [];
  List<ReportModel> get waterReports => _showWater ? _waterReports : [];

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
      _zones = await _parkingZoneRepo.getZones();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }
}
