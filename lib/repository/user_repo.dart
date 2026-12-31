import 'package:urban_eye/model/user_model.dart';

/// Feature F01 - User Access & Security
/// US-01 Email login & registration (+ forget password)
/// US-02 Role-based login
abstract class UserRepo {
  //authentication
  Future<String> login(String email, String password);
  Future<String> register(String email, String password);
  Future<void> forgetPassword(String email);
  Future<void> logout();
  String? currentUserId();

  //staff (admins / field workers invited by email - US-65)
  Future<String> activateStaffAccount(String email, String password);

  //database
  Future<void> addUser(String id, UserModel model);
  Future<void> editProfile(String id, UserModel model);
  Future<UserModel?> getUserById(String id);

  //US-27 truck arrival alerts (home location of the citizen)
  Future<void> updateTruckAlerts(
      String id, bool enabled, double? latitude, double? longitude);
}
