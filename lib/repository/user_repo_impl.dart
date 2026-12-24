import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/user_repo.dart';
import 'package:urban_eye/services/firestore_service.dart';

class UserRepoImpl implements UserRepo {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = appFirestore;

  // ---------------- authentication ----------------

  @override
  Future<String> login(String email, String password) async {
    final user = await auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final userId = user.user?.uid;
    if (userId == null) {
      throw Exception("Invalid login");
    }
    return userId;
  }

  @override
  Future<String> register(String email, String password) async {
    final user = await auth.createUserWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final userId = user.user?.uid;
    if (userId == null) {
      throw Exception("Unable to register");
    }
    // a verification link is emailed to the citizen
    await user.user?.sendEmailVerification();
    return userId;
  }

  @override
  Future<void> forgetPassword(String email) async {
    return await auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
  }

  @override
  Future<void> logout() async {
    return await auth.signOut();
  }

  @override
  String? currentUserId() => auth.currentUser?.uid;

  // ---------------- staff activation (US-65) ----------------

  /// First login of an invited admin / field worker. The account is created
  /// only if the Super Admin (or a department admin) invited this email.
  @override
  Future<String> activateStaffAccount(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final credential = await auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
    final uid = credential.user?.uid;
    if (uid == null) throw Exception("Unable to create account");

    final invite =
        await firestore.collection(Collections.staff).doc(cleanEmail).get();
    final data = invite.data();
    if (data == null || data['isActive'] == false) {
      await credential.user?.delete();
      throw Exception("This email has not been invited by Urban Eye.");
    }

    final staff = StaffModel.fromMap(data);
    final model = UserModel(
      id: uid,
      name: staff.name,
      contact: '',
      email: cleanEmail,
      role: staff.role,
      department: staff.department,
      wards: staff.wards,
      isDefaultAdmin: staff.isDefault,
      createdAt: DateTime.now(),
    );
    await addUser(uid, model);
    await firestore
        .collection(Collections.staff)
        .doc(cleanEmail)
        .update({'uid': uid});
    return uid;
  }

  // ---------------- database ----------------

  @override
  Future<void> addUser(String id, UserModel model) async {
    return await firestore
        .collection(Collections.users)
        .doc(id)
        .set(model.toMap());
  }

  @override
  Future<void> editProfile(String id, UserModel model) async {
    return await firestore.collection(Collections.users).doc(id).update({
      'name': model.name,
      'contact': model.contact,
      'homeWard': model.homeWard,
    });
  }

  @override
  Future<UserModel?> getUserById(String id) async {
    final response =
        await firestore.collection(Collections.users).doc(id).get();
    final user = response.data();
    if (user == null) return null;
    return UserModel.fromMap(user);
  }

  @override
  Future<void> updateTruckAlerts(
      String id, bool enabled, double? latitude, double? longitude) async {
    return await firestore.collection(Collections.users).doc(id).update({
      'truckAlerts': enabled,
      if (latitude != null) 'homeLatitude': latitude,
      if (longitude != null) 'homeLongitude': longitude,
    });
  }
}
