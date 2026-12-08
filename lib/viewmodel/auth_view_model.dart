import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/auth_repo.dart';
import 'package:urban_eye/repository/auth_repo_impl.dart';

/// US-01 OTP login and registration
/// US-02 Role-based login
class AuthViewModel extends ChangeNotifier {
  final AuthRepo _authRepo;

  AuthViewModel({required AuthRepo authRepo}) : _authRepo = authRepo;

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

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  bool _isNewUser = false;

  bool get isNewUser => _isNewUser;

  // ---------------- OTP state (US-01) ----------------

  String _phone = "";

  String get phone => _phone;

  String? _verificationId;

  DateTime? _otpSentAt;

  int _wrongAttempts = 0;

  int get attemptsLeft => AppRules.otpMaxWrongAttempts - _wrongAttempts;

  bool get otpExpired =>
      _otpSentAt == null ||
      DateTime.now().difference(_otpSentAt!).inMinutes >=
          AppRules.otpExpiryMinutes;

  /// Valid Nepali mobile: 10 digits starting with 97 or 98.
  static bool isValidNepaliMobile(String digits) {
    return RegExp(r'^9[78]\d{8}$').hasMatch(digits.trim());
  }

  String _clean(Object e) => e.toString().replaceFirst("Exception: ", "");

  /// Returns true when the OTP screen should open, or when Android verified
  /// the SMS automatically (then [currentUser] / [isNewUser] are ready).
  Future<bool> sendOtp(String mobile) async {
    if (!isValidNepaliMobile(mobile)) {
      setErrorMessage("Enter a valid Nepali mobile number (98XXXXXXXX)");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      _phone = "${AppRules.nepalCountryCode}${mobile.trim()}";
      final id = await _authRepo.sendOtp(_phone);
      if (id == AuthRepoImpl.autoVerified) {
        _verificationId = null;
        _autoVerified = true;
        await loadCurrentUser();
      } else {
        _autoVerified = false;
        _verificationId = id;
      }
      _otpSentAt = DateTime.now();
      _wrongAttempts = 0;
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  bool _autoVerified = false;

  /// Android read the SMS by itself, so the OTP screen can be skipped.
  bool get autoVerified => _autoVerified;

  Future<bool> verifyOtp(String code) async {
    if (_verificationId == null) {
      setErrorMessage("Request a new OTP");
      return false;
    }
    if (otpExpired) {
      setErrorMessage("OTP expired. Request a new OTP.");
      return false;
    }
    if (_wrongAttempts >= AppRules.otpMaxWrongAttempts) {
      setErrorMessage("Too many wrong attempts. Request a new OTP.");
      return false;
    }

    setLoading(true);
    setErrorMessage(null);
    try {
      await _authRepo.verifyOtp(_verificationId!, code.trim());
      final ok = await loadCurrentUser();
      return ok;
    } on Exception catch (_) {
      // Android may have signed in by reading the SMS while the user typed
      if (_authRepo.currentUserId() != null) {
        return await loadCurrentUser();
      }
      _wrongAttempts++;
      if (_wrongAttempts >= AppRules.otpMaxWrongAttempts) {
        _verificationId = null;
        setErrorMessage("Too many wrong attempts. Request a new OTP.");
      } else {
        setErrorMessage("Wrong OTP. $attemptsLeft attempt(s) left.");
      }
      return false;
    } finally {
      setLoading(false);
    }
  }

  // ---------------- session (US-01.4 stay logged in) ----------------

  /// Loads the signed-in user. A new phone number has no document yet,
  /// so [isNewUser] becomes true and the profile setup screen is shown.
  Future<bool> loadCurrentUser() async {
    final uid = _authRepo.currentUserId();
    if (uid == null) {
      _currentUser = null;
      return false;
    }
    try {
      final user = await _authRepo.getUserById(uid);
      if (user == null) {
        _isNewUser = true;
        _currentUser = null;
        notifyListeners();
        return true;
      }
      // US-66: deactivated accounts cannot log in
      if (!user.isActive) {
        await _authRepo.logout();
        _currentUser = null;
        setErrorMessage("Your account has been deactivated. Contact the Super Admin.");
        return false;
      }
      _isNewUser = false;
      _currentUser = user;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    }
  }

  /// US-01.3: a new number creates a citizen account.
  Future<bool> registerCitizen(String name, int ward) async {
    final uid = _authRepo.currentUserId();
    if (uid == null) {
      setErrorMessage("Session expired. Log in again.");
      return false;
    }
    if (name.trim().length < 2) {
      setErrorMessage("Enter your full name");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      final model = UserModel(
        id: uid,
        name: name.trim(),
        phone: _authRepo.currentUserPhone() ?? _phone,
        email: '',
        role: Roles.citizen, // each account has exactly one role (US-02)
        homeWard: ward,
        createdAt: DateTime.now(),
      );
      await _authRepo.saveUser(model);
      _currentUser = model;
      _isNewUser = false;
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // ---------------- staff login (US-02, US-65) ----------------

  Future<bool> staffLogin(String email, String password) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _authRepo.staffLogin(email, password);
      final ok = await loadCurrentUser();
      if (ok && _currentUser == null) {
        await _authRepo.logout();
        setErrorMessage("No staff profile found for this email.");
        return false;
      }
      return ok;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> activateStaff(String email, String password) async {
    if (password.length < 6) {
      setErrorMessage("Password must be at least 6 characters");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _authRepo.activateStaffAccount(email, password);
      return await loadCurrentUser();
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> updateProfile(String name, int ward) async {
    final user = _currentUser;
    if (user == null) return false;
    setLoading(true);
    setErrorMessage(null);
    try {
      await _authRepo.updateProfile(user.id, name.trim(), ward);
      _currentUser = user.copyWith(name: name.trim(), homeWard: ward);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> logout() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _authRepo.logout();
      _currentUser = null;
      _verificationId = null;
      _isNewUser = false;
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
