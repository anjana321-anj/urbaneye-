import 'package:flutter/material.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/flood_area_repo.dart';

/// US-45 Flood-prone area map (Water & Drainage Admin side)
///  1. areas with repeated waterlogging reports are marked automatically
///  2. the admin can add or remove areas
///  3. the layer is turned on or off on the city map (MapViewModel)
class FloodAreaViewModel extends ChangeNotifier {
  final FloodAreaRepo _repo;

  FloodAreaViewModel({required FloodAreaRepo floodAreaRepo})
      : _repo = floodAreaRepo;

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

  List<FloodAreaModel> _areas = [];

  List<FloodAreaModel> get areas => _areas;

  Future<void> loadAreas() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _areas = await _repo.getFloodProneAreas();
      _areas.sort((a, b) => b.reportCount.compareTo(a.reportCount));
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> addArea({
    required String name,
    required double latitude,
    required double longitude,
    required double radiusMeters,
    required UserModel admin,
  }) async {
    if (name.trim().length < 3) {
      setErrorMessage("Enter the name of the area");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _repo.addArea(FloodAreaModel(
        id: '',
        name: name.trim(),
        latitude: latitude,
        longitude: longitude,
        radiusMeters: radiusMeters,
        source: FloodAreaModel.admin,
        createdBy: admin.name,
        createdAt: DateTime.now(),
      ));
      await loadAreas();
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> removeArea(FloodAreaModel area, UserModel admin) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _repo.removeArea(area, admin);
      await loadAreas();
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
