import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/missed_pickup_repo.dart';

/// The last collection slot whose end time has passed.
class PassedSlot {
  final ScheduleSlot slot;
  final DateTime date; // day of the slot
  final DateTime endsAt;

  PassedSlot({required this.slot, required this.date, required this.endsAt});
}

/// US-29 Missed pickup complaint
///  1. available only after the scheduled time has passed
///  2. linked to the ward schedule and sent to the Waste Admin
///  3. the Waste Admin reschedules and the citizen is notified
class MissedPickupViewModel extends ChangeNotifier {
  final MissedPickupRepo _repo;

  MissedPickupViewModel({required MissedPickupRepo missedPickupRepo})
      : _repo = missedPickupRepo;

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

  /// US-29.1: the most recent slot (today or the last 2 days) that has
  /// already ended. null = nothing to complain about yet.
  static PassedSlot? lastPassedSlot(ScheduleModel? schedule, DateTime now) {
    if (schedule == null || schedule.slots.isEmpty) return null;
    PassedSlot? best;
    for (int back = 0; back <= AppRules.missedPickupDays; back++) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: back));
      for (final slot in schedule.slots) {
        if (slot.weekdayNumber != day.weekday) continue;
        final parts = slot.endTime.split(':');
        final endsAt = day.add(Duration(
          hours: int.tryParse(parts.first) ?? 0,
          minutes: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
        ));
        if (endsAt.isAfter(now)) continue; // not finished yet
        if (best == null || endsAt.isAfter(best.endsAt)) {
          best = PassedSlot(slot: slot, date: day, endsAt: endsAt);
        }
      }
    }
    return best;
  }

  Stream<List<MissedPickupModel>> watchMine(String citizenId) =>
      _repo.watchMine(citizenId);

  Stream<List<MissedPickupModel>> watchAll() => _repo.watchAll();

  Future<bool> submit({
    required UserModel citizen,
    required int ward,
    required PassedSlot passed,
    required String address,
    required String note,
  }) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final now = DateTime.now();
      final complaint = MissedPickupModel(
        id: "${citizen.id}_${DateFormat('yyyyMMdd').format(passed.date)}",
        citizenId: citizen.id,
        citizenName: citizen.name,
        ward: ward,
        scheduledDay: passed.slot.day,
        scheduledSlot: passed.slot.timeSlot,
        scheduledDate: passed.date,
        address: address.trim(),
        note: note.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await _repo.submit(complaint);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> reschedule(
    MissedPickupModel complaint,
    DateTime newTime,
    String note,
    UserModel admin,
  ) async {
    if (newTime.isBefore(DateTime.now())) {
      setErrorMessage("Choose a time in the future");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _repo.reschedule(complaint, newTime, note, admin);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }
}
