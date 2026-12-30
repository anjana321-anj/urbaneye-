import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/repository/schedule_repo.dart';
import 'package:urban_eye/services/local_notification_service.dart';
import 'package:urban_eye/services/location_service.dart';

/// US-25 Ward-wise garbage collection schedule
/// US-26 Collection day reminder at 7:00 AM (can be turned on/off)
class ScheduleViewModel extends ChangeNotifier {
  final ScheduleRepo _scheduleRepo;

  ScheduleViewModel({required ScheduleRepo scheduleRepo})
      : _scheduleRepo = scheduleRepo;

  static const String reminderKey = "collection_reminder_on";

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

  int? _ward;

  int? get ward => _ward;

  ScheduleModel? _schedule;

  ScheduleModel? get schedule => _schedule;

  bool _wardFromLocation = false;

  bool get wardFromLocation => _wardFromLocation;

  /// US-25.3: the citizen's ward is selected automatically from their
  /// location; falls back to the ward saved in their profile.
  Future<void> loadForCitizen(int? profileWard) async {
    setLoading(true);
    setErrorMessage(null);
    int? ward;
    try {
      final here = await LocationService.getCurrentLocation();
      ward = here.ward;
    } catch (_) {}
    _wardFromLocation = ward != null;
    ward ??= profileWard;
    setLoading(false);
    if (ward != null) await loadForWard(ward);
    await _loadReminderSetting();
  }

  Future<void> loadForWard(int ward) async {
    _ward = ward;
    setLoading(true);
    setErrorMessage(null);
    try {
      _schedule = await _scheduleRepo.getSchedule(ward);
      if (_reminderOn && _schedule != null) {
        await LocalNotificationService.scheduleCollectionReminders(_schedule!);
      }
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  // ---------------- US-26 reminder toggle ----------------

  bool _reminderOn = true;

  bool get reminderOn => _reminderOn;

  Future<void> _loadReminderSetting() async {
    final prefs = await SharedPreferences.getInstance();
    _reminderOn = prefs.getBool(reminderKey) ?? true;
    notifyListeners();
  }

  Future<void> setReminder(bool value) async {
    _reminderOn = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(reminderKey, value);
    if (value && _schedule != null) {
      await LocalNotificationService.scheduleCollectionReminders(_schedule!);
    } else {
      await LocalNotificationService.cancelCollectionReminders();
    }
  }

  /// Called after login so reminders survive a reinstall / new phone.
  Future<void> syncReminders(int? ward) async {
    await _loadReminderSetting();
    if (!_reminderOn || ward == null) return;
    try {
      final s = await _scheduleRepo.getSchedule(ward);
      if (s != null) await LocalNotificationService.scheduleCollectionReminders(s);
    } catch (_) {}
  }

  // ---------------- Waste Admin editing (US-25.2) ----------------

  List<ScheduleModel> _all = [];

  List<ScheduleModel> get all => _all;

  Future<void> getAllSchedules() async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _all = await _scheduleRepo.getAllSchedules();
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  Future<bool> saveSchedule(
      int ward, List<ScheduleSlot> slots, String adminName) async {
    for (final s in slots) {
      if (s.startTime.compareTo(s.endTime) >= 0) {
        setErrorMessage("${s.day}: end time must be after start time");
        return false;
      }
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _scheduleRepo.saveSchedule(ScheduleModel(
        ward: ward,
        slots: slots,
        updatedBy: adminName,
        updatedAt: DateTime.now(),
      ));
      _all = await _scheduleRepo.getAllSchedules();
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
