import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/user_repo.dart';
import 'package:urban_eye/services/location_service.dart';

/// US-01 Email login & registration, US-02 Role-based login
class UserViewModel extends ChangeNotifier {
  final UserRepo _userRepo;

  UserViewModel({required UserRepo userRepo}) : _userRepo = userRepo;

  static const String userIdKey = "userId";

  bool _visibility = true;

  bool get visibility => _visibility;

  updateVisibility(bool value) {
    _visibility = value;
    notifyListeners();
  }

  bool _loading = false;

  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _userId = "";

  String? get userId => _userId;

  setUserId(String value) {
    _userId = value;
    notifyListeners();
  }

  String? _error = "";

  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  // ---------------- validation ----------------

  static bool isValidEmail(String email) =>
      RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email.trim());

  static bool isValidContact(String contact) =>
      RegExp(r'^9[78]\d{8}$').hasMatch(contact.trim());

  /// Turns Firebase error codes into simple messages.
  String _message(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return "Email or password is incorrect";
        case 'email-already-in-use':
          return "An account already exists for this email";
        case 'weak-password':
          return "Password is too weak";
        case 'invalid-email':
          return "Enter a valid email address";
        case 'too-many-requests':
          return "Too many attempts. Try again later";
        case 'network-request-failed':
          return "No internet connection";
      }
      return e.message ?? "Authentication failed";
    }
    return e.toString().replaceFirst("Exception: ", "");
  }

  // ---------------- session ----------------

  Future<void> _saveToLocal(String uid) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(userIdKey, uid);
  }

  Future<void> _clearLocal() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(userIdKey);
  }

  /// US-01.4: user stays logged in until they log out.
  /// Returns true when a valid, active profile was loaded.
  Future<bool> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(userIdKey);
    final uid = _userRepo.currentUserId();
    if (uid == null || savedId == null) {
      // never logged in, or logged out: Firebase session and saved id must match
      if (savedId != null) await _clearLocal();
      return false;
    }

    try {
      final user = await _userRepo.getUserById(uid);
      if (user == null) {
        await logout();
        setErrorMessage("Profile not found. Please register again.");
        return false;
      }
      // US-66: deactivated accounts cannot log in
      if (!user.isActive) {
        await logout();
        setErrorMessage("Your account has been deactivated. Contact the Super Admin.");
        return false;
      }
      _currentUser = user;
      setUserId(uid);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    }
  }

  // ---------------- authentication ----------------

  Future<bool> login(String email, String password) async {
    if (!isValidEmail(email) || password.isEmpty) {
      setErrorMessage("Enter your email and password");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      final uid = await _userRepo.login(email, password);
      setUserId(uid);
      await _saveToLocal(uid);
      return await loadCurrentUser();
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// US-01.3: a new email creates a citizen account (role = citizen).
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String contact,
    required int? ward,
  }) async {
    if (name.trim().length < 2) {
      setErrorMessage("Enter your full name");
      return false;
    }
    if (!isValidEmail(email)) {
      setErrorMessage("Enter a valid email address");
      return false;
    }
    if (password.length < AppRules.minPasswordLength) {
      setErrorMessage("Password must be at least ${AppRules.minPasswordLength} characters");
      return false;
    }
    if (!isValidContact(contact)) {
      setErrorMessage("Enter a valid mobile number (98XXXXXXXX)");
      return false;
    }
    if (ward == null) {
      setErrorMessage("Select your ward");
      return false;
    }

    setLoading(true);
    setErrorMessage(null);
    try {
      final uid = await _userRepo.register(email, password);
      setUserId(uid);
      final model = UserModel(
        id: uid,
        name: name.trim(),
        contact: contact.trim(),
        email: email.trim().toLowerCase(),
        role: Roles.citizen, // each account has exactly one role (US-02)
        homeWard: ward,
        createdAt: DateTime.now(),
      );
      await _userRepo.addUser(uid, model);
      await _saveToLocal(uid);
      _currentUser = model;
      return true;
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> forgetPassword(String email) async {
    if (!isValidEmail(email)) {
      setErrorMessage("Enter a valid email address");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _userRepo.forgetPassword(email);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// US-65: invited admin / field worker sets a password the first time.
  Future<bool> activateStaff(String email, String password) async {
    if (!isValidEmail(email)) {
      setErrorMessage("Enter the email from your invitation");
      return false;
    }
    if (password.length < AppRules.minPasswordLength) {
      setErrorMessage("Password must be at least ${AppRules.minPasswordLength} characters");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      final uid = await _userRepo.activateStaffAccount(email, password);
      setUserId(uid);
      await _saveToLocal(uid);
      return await loadCurrentUser();
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> editProfile(String name, String contact, int ward) async {
    final user = _currentUser;
    if (user == null) return false;
    if (name.trim().length < 2) {
      setErrorMessage("Enter your full name");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      final updated =
          user.copyWith(name: name.trim(), contact: contact.trim(), homeWard: ward);
      await _userRepo.editProfile(user.id, updated);
      _currentUser = updated;
      return true;
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// US-27: turn garbage truck arrival alerts on (saves the current
  /// location as home, so the distance to the truck can be measured).
  Future<bool> setTruckAlerts(bool enabled) async {
    final user = _currentUser;
    if (user == null) return false;
    setLoading(true);
    setErrorMessage(null);
    try {
      double? lat;
      double? lng;
      if (enabled) {
        final here = await LocationService.getCurrentLocation();
        lat = here.latitude;
        lng = here.longitude;
      }
      await _userRepo.updateTruckAlerts(user.id, enabled, lat, lng);
      _currentUser = user.copyWith(
        truckAlerts: enabled,
        homeLatitude: lat,
        homeLongitude: lng,
      );
      return true;
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> logout() async {
    setLoading(true);
    try {
      await _userRepo.logout();
      await _clearLocal();
      _currentUser = null;
      _userId = "";
      return true;
    } on Exception catch (e) {
      setErrorMessage(_message(e));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
