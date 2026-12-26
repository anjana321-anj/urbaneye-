import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/truck_repo.dart';

/// US-27 Garbage truck arrival notification
///  - Waste Admin adds trucks and the wards on their route
///  - the driver (waste field worker) starts duty; the phone shares the
///    truck position at least every 30 seconds while the screen is open
///  - the Cloud Function `truckArrivalAlert` notifies citizens of those
///    wards when the truck is about 1 km or 10 minutes away
class TruckViewModel extends ChangeNotifier {
  final TruckRepo _truckRepo;

  TruckViewModel({required TruckRepo truckRepo}) : _truckRepo = truckRepo;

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

  Stream<List<TruckModel>> watchTrucks() => _truckRepo.watchTrucks();

  // ---------------- Waste Admin ----------------

  Future<bool> saveTruck(TruckModel truck) async {
    if (truck.truckNumber.trim().length < 3) {
      setErrorMessage("Enter the truck number");
      return false;
    }
    if (truck.routeWards.isEmpty) {
      setErrorMessage("Select at least one ward on the route");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      truck.truckNumber = truck.truckNumber.trim().toUpperCase();
      await _truckRepo.saveTruck(truck);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> deleteTruck(TruckModel truck) async {
    try {
      await _truckRepo.deleteTruck(truck.id);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    }
  }

  // ---------------- Driver duty ----------------

  StreamSubscription<Position>? _positionSub;
  DateTime? _lastSent;
  String? _dutyTruckId;
  Position? _lastPosition;

  String? get dutyTruckId => _dutyTruckId;

  bool get onDuty => _dutyTruckId != null;

  Position? get lastPosition => _lastPosition;

  DateTime? get lastSent => _lastSent;

  Future<bool> startDuty(TruckModel truck, UserModel driver) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception("Location permission is needed to share the truck position");
      }
      await _truckRepo.startDuty(truck, driver);
      _dutyTruckId = truck.id;
      _lastSent = null;

      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 20,
        ),
      ).listen(_onPosition);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Sends the position at most once every 30 seconds.
  Future<void> _onPosition(Position position) async {
    _lastPosition = position;
    final truckId = _dutyTruckId;
    if (truckId == null) return;
    final now = DateTime.now();
    if (_lastSent != null &&
        now.difference(_lastSent!).inSeconds < AppRules.truckLocationEverySeconds) {
      notifyListeners();
      return;
    }
    _lastSent = now;
    notifyListeners();
    try {
      await _truckRepo.updateLocation(
        truckId,
        position.latitude,
        position.longitude,
        position.speed < 0 ? 0 : position.speed,
      );
    } catch (_) {}
  }

  Future<void> endDuty(TruckModel truck) async {
    await _positionSub?.cancel();
    _positionSub = null;
    _dutyTruckId = null;
    notifyListeners();
    try {
      await _truckRepo.endDuty(truck);
    } catch (_) {}
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }
}
