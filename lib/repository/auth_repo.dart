import 'package:urban_eye/model/user_model.dart';

/// Feature F01 - User Access & Security
/// US-01 OTP login and registration
/// US-02 Role-based login
abstract class AuthRepo {
  //authentication - citizen (phone OTP)
  Future<String> sendOtp(String phoneNumber);
  Future<String> verifyOtp(String verificationId, String smsCode);

  //authentication - staff (admins, field workers, super admin)
  Future<String> staffLogin(String email, String password);
  Future<String> activateStaffAccount(String email, String password);

  Future<void> logout();
  String? currentUserId();
  String? currentUserPhone();

  //database
  Future<UserModel?> getUserById(String id);
  Future<void> saveUser(UserModel model);
  Future<void> updateProfile(String id, String name, int ward);
}
