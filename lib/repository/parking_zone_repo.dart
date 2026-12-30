import 'package:urban_eye/model/parking_zone_model.dart';

/// Feature F03 - Illegal Parking
/// US-20 No-parking zone map layer (Parking Admin adds, edits, removes).
abstract class ParkingZoneRepo {
  Stream<List<ParkingZoneModel>> watchZones();
  Future<List<ParkingZoneModel>> getZones();
  Future<void> saveZone(ParkingZoneModel zone);
  Future<void> deleteZone(String id);
}
