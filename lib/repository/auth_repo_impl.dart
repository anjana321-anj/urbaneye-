import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// Value returned by [sendOtp] when Android verified the SMS by itself.
  static const String autoVerified = "AUTO_VERIFIED";

  // ---------------- US-01: OTP ----------------

  @override
  Future<String> sendOtp(String phoneNumber) async {
    final completer = Completer<String>();

    await auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: AppRules.otpTimeoutSeconds),
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Android can read the SMS automatically
        try {
          await auth.signInWithCredential(credential);
          if (!completer.isCompleted) completer.complete(autoVerified);
        } catch (_) {}
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.completeError(Exception(e.message ?? "Could not send OTP"));
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
    );

    return completer.future;
  }

  @override
  Future<String> verifyOtp(String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final user = await auth.signInWithCredential(credential);
    final userId = user.user?.uid;
    if (userId == null) {
      throw Exception("Invalid OTP");
    }
    return userId;
  }

  // ---------------- US-02 / US-65: staff login ----------------

  @override
  Future<String> staffLogin(String email, String password) async {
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

  /// First login of an invited admin / field worker. The account is created
  /// only if the Super Admin (or department admin) invited this email.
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
      phone: '',
      email: cleanEmail,
      role: staff.role,
      department: staff.department,
      wards: staff.wards,
      isActive: true,
      isDefaultAdmin: staff.isDefault,
      createdAt: DateTime.now(),
    );
    await firestore.collection(Collections.users).doc(uid).set(model.toMap());
    await firestore
        .collection(Collections.staff)
        .doc(cleanEmail)
        .update({'uid': uid});
    return uid;
  }

  @override
  Future<void> logout() async {
    return await auth.signOut();
  }

  @override
  String? currentUserId() => auth.currentUser?.uid;

  @override
  String? currentUserPhone() => auth.currentUser?.phoneNumber;

  // ---------------- database ----------------

  @override
  Future<UserModel?> getUserById(String id) async {
    final response =
        await firestore.collection(Collections.users).doc(id).get();
    final user = response.data();
    if (user == null) return null; // new phone number -> registration
    return UserModel.fromMap(user);
  }

  @override
  Future<void> saveUser(UserModel model) async {
    return await firestore
        .collection(Collections.users)
        .doc(model.id)
        .set(model.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> updateProfile(String id, String name, int ward) async {
    return await firestore
        .collection(Collections.users)
        .doc(id)
        .update({'name': name, 'homeWard': ward});
  }
}
