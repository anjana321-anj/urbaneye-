import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/map_repo.dart';

/// Manual pin drop & location picker map viewmodel (Sprint 2)
class MapViewModel extends ChangeNotifier {
  final MapRepo _mapRepo;

  MapViewModel({required MapRepo mapRepo}) : _mapRepo = mapRepo;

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
  bool get showRoad => _showRoad;

  void toggleRoad(bool value) {
    _showRoad = value;
    notifyListeners();
  }

  List<ReportModel> _roadReports = [];
  List<ReportModel> get roadReports => _showRoad ? _roadReports : [];

  Future<void> loadLayers() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _roadReports = await _mapRepo.getRoadReports();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }
}
