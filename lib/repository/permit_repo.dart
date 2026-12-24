import 'package:urban_eye/model/building_permit_model.dart';

/// Feature F08 - Illegal Construction & Encroachment
/// US-51 Building permit verification lookup.
abstract class PermitRepo {
  Future<List<BuildingPermitModel>> searchByPermitNumber(String number);
  Future<List<BuildingPermitModel>> searchByHouseNumber(String houseNumber);
  Future<List<BuildingPermitModel>> searchByWard(int ward);
  Stream<List<BuildingPermitModel>> watchAll();
  Future<void> savePermit(BuildingPermitModel permit);
  Future<void> deletePermit(String permitNumber);
}
