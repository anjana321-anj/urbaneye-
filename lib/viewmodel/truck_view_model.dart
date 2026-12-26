import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/truck_repo.dart';
import 'package:urban_eye/services/geo_service.dart';

/// US-27 Garbage truck arrival notification
///  - Waste Admin adds trucks and the wards on their route
///  - the driver (waste field worker) starts duty; the phone shares the
///    truck position at least every 30 seconds while the screen is open
///  - the Cloud Function `truckArrivalAlert` notifies citizens of those
///    wards when the truck is about 1 km or 10 minutes away
/// US-28 Live garbage truck tracking (Sprint 6)
///  - the position is sent at least every 30 seconds while on duty
///  - GPS is shared only during the truck's working hours
///  - citizens see the truck, its route and the estimated arrival time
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

  /// US-28: trucks on duty that sent a position recently.
  Stream<List<TruckModel>> watchLiveTrucks() => _truckRepo
      .watchLiveTrucks()
      .map((list) => list.where((t) => t.isLive).toList());

  /// US-28.3 distance (m) and arrival time (min) of a truck to a place.
  static ({double meters, int minutes}) etaTo(
      TruckModel truck, double latitude, double longitude) {
    final meters = GeoService.distanceMeters(
        truck.latitude!, truck.longitude!, latitude, longitude);
    return (meters: meters, minutes: GeoService.etaMinutes(meters, truck.speed));
  }

  static bool isValidTime(String hhmm) =>
      RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(hhmm.trim());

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
    if (!isValidTime(truck.workStart) || !isValidTime(truck.workEnd)) {
      setErrorMessage("Working hours must look like 06:00");
      return false;
    }
    if (truck.workEnd.compareTo(truck.workStart) <= 0) {
      setErrorMessage("Working hours must end after they start");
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
  Timer? _heartbeat; // US-28.1 resend at least every 30 seconds
  TruckModel? _dutyTruck;
  DateTime? _lastSent;
  String? _dutyTruckId;
  Position? _lastPosition;

  String? get dutyTruckId => _dutyTruckId;

  bool get onDuty => _dutyTruckId != null;

  Position? get lastPosition => _lastPosition;

  DateTime? get lastSent => _lastSent;

  Future<bool> startDuty(TruckModel truck, UserModel driver) async {
    // US-28.2: GPS is shared only during working hours
    if (!truck.isWorkingTime(DateTime.now())) {
      setErrorMessage(
          "Outside working hours (${truck.workingHours}). Location is not shared.");
      return false;
    }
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
      _dutyTruck = truck;
      _lastSent = null;

      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 20,
        ),
      ).listen(_onPosition);

      // the stream only fires when the truck moves; the timer keeps the
      // position fresh while it is standing still and ends duty after hours
      _heartbeat?.cancel();
      _heartbeat = Timer.periodic(
        const Duration(seconds: AppRules.truckLocationEverySeconds),
        (_) => _onHeartbeat(),
      );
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

  Future<void> _onHeartbeat() async {
    final truck = _dutyTruck;
    if (truck == null) return;
    if (!truck.isWorkingTime(DateTime.now())) {
      setErrorMessage("Working hours are over. Location sharing stopped.");
      await endDuty(truck);
      return;
    }
    // the GPS stream already sent a position recently
    if (_lastSent != null &&
        DateTime.now().difference(_lastSent!).inSeconds <
            AppRules.truckLocationEverySeconds - 5) {
      return;
    }
    final position = _lastPosition ??
        await Geolocator.getLastKnownPosition().catchError((_) => null);
    if (position == null) return;
    _lastSent = null; // force a send
    await _onPosition(position);
  }

  Future<void> endDuty(TruckModel truck) async {
    _heartbeat?.cancel();
    _heartbeat = null;
    _dutyTruck = null;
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
    _heartbeat?.cancel();
    _positionSub?.cancel();
    super.dispose();
  }
}
