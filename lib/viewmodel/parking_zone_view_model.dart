import 'package:flutter/material.dart';
import 'package:urban_eye/constants/parking_zone_rules.dart';
import 'package:urban_eye/model/parking_zone_model.dart';
import 'package:urban_eye/repository/parking_zone_repo.dart';

/// US-20 No-parking zone map layer
///  1. zones are red areas on the map
///  2. the Parking Admin adds, edits and removes zones
///  3. tapping a zone shows its name and rules
class ParkingZoneViewModel extends ChangeNotifier {
  final ParkingZoneRepo _repo;

  ParkingZoneViewModel({required ParkingZoneRepo parkingZoneRepo})
      : _repo = parkingZoneRepo;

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

  Stream<List<ParkingZoneModel>> watchZones() => _repo.watchZones();

  Future<bool> saveZone(ParkingZoneModel zone) async {
    if (zone.name.trim().length < ParkingZoneRules.minNameLength) {
      setErrorMessage("Enter the name of the zone");
      return false;
    }
    if (zone.rules.trim().length < ParkingZoneRules.minRulesLength) {
      setErrorMessage("Enter the parking rules of the zone");
      return false;
    }
    if (zone.points.length < ParkingZoneRules.minCorners) {
      setErrorMessage("Tap at least 3 corners of the zone on the map");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      zone.name = zone.name.trim();
      zone.rules = zone.rules.trim();
      await _repo.saveZone(zone);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deleteZone(ParkingZoneModel zone) async {
    try {
      await _repo.deleteZone(zone.id);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    }
  }
}
