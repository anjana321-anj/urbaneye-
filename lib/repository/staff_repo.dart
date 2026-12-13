import 'package:urban_eye/model/staff_model.dart';

/// Feature F12 - Admin Panel
/// US-65 Add department admin by email (and field workers)
/// US-66 Deactivate, replace or assign wards to department admins
abstract class StaffRepo {
  Future<List<StaffModel>> getStaff({String? department, String? role});
  Future<void> addStaff(StaffModel model);
  Future<void> editStaff(String oldEmail, StaffModel model);
  Future<void> removeStaff(StaffModel model);
  Future<void> setActive(StaffModel model, bool active);
  Future<void> updateWards(StaffModel model, List<int> wards);
  Future<int> moveOpenReports(StaffModel from, StaffModel to);
}
