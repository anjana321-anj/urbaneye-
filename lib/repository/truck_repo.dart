import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// Feature F04 - Waste Management
/// US-27 Garbage truck arrival notification.
/// Waste Admin manages trucks and their route wards; the driver (a waste
/// field worker) shares the truck position while on duty.
/// US-28 Live garbage truck tracking (Sprint 6).
abstract class TruckRepo {
  Stream<List<TruckModel>> watchTrucks();
  Stream<List<TruckModel>> watchLiveTrucks(); // US-28 trucks on duty
  Future<void> saveTruck(TruckModel truck);
  Future<void> deleteTruck(String truckId);

  Future<void> startDuty(TruckModel truck, UserModel driver);
  Future<void> updateLocation(
      String truckId, double latitude, double longitude, double speed);
  Future<void> endDuty(TruckModel truck);
}
