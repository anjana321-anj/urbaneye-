import 'package:flutter/material.dart';
import 'package:urban_eye/model/staff_model.dart';
import 'package:urban_eye/repository/staff_repo.dart';

/// US-65 Add department admin by email (one or more per department)
/// US-66 Deactivate, replace or assign wards to department admins
class StaffViewModel extends ChangeNotifier {
  final StaffRepo _staffRepo;

  StaffViewModel({required StaffRepo staffRepo}) : _staffRepo = staffRepo;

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

  String _clean(Object e) => e.toString().replaceFirst("Exception: ", "");

  static bool isValidEmail(String email) =>
      RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email.trim());

  List<StaffModel> _staff = [];

  List<StaffModel> get staff => _staff;

  String? _department;
  String? _role;

  Future<void> getStaff({String? department, String? role}) async {
    _department = department;
    _role = role;
    setLoading(true);
    setErrorMessage(null);
    try {
      _staff = await _staffRepo.getStaff(department: department, role: role);
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  Future<void> refresh() => getStaff(department: _department, role: _role);

  Future<bool> _run(Future<void> Function() action) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await action();
      _staff = await _staffRepo.getStaff(department: _department, role: _role);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> addStaff(StaffModel model) async {
    if (!isValidEmail(model.email)) {
      setErrorMessage("Enter a valid email address");
      return false;
    }
    if (model.name.trim().isEmpty) {
      setErrorMessage("Enter the name");
      return false;
    }
    return _run(() => _staffRepo.addStaff(model));
  }

  Future<bool> editStaff(String oldEmail, StaffModel model) async {
    if (!isValidEmail(model.email)) {
      setErrorMessage("Enter a valid email address");
      return false;
    }
    return _run(() => _staffRepo.editStaff(oldEmail, model));
  }

  Future<bool> removeStaff(StaffModel model) =>
      _run(() => _staffRepo.removeStaff(model));

  Future<bool> setActive(StaffModel model, bool active) =>
      _run(() => _staffRepo.setActive(model, active));

  Future<bool> updateWards(StaffModel model, List<int> wards) =>
      _run(() => _staffRepo.updateWards(model, wards));

  /// US-66: deactivate an admin and move their open reports to the
  /// replacement admin. Returns how many reports were moved.
  Future<int?> replace(StaffModel oldAdmin, StaffModel newAdmin) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      if (newAdmin.uid == null) {
        throw Exception("${newAdmin.name} has not activated their account yet");
      }
      final moved = await _staffRepo.moveOpenReports(oldAdmin, newAdmin);
      await _staffRepo.setActive(oldAdmin, false);
      _staff = await _staffRepo.getStaff(department: _department, role: _role);
      return moved;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return null;
    } finally {
      setLoading(false);
    }
  }
}
