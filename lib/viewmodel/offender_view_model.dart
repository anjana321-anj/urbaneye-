import 'package:flutter/material.dart';
import 'package:urban_eye/model/plate_history.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/offender_repo.dart';

/// US-19 Repeat offender vehicle tracking
///  1. each plate shows its total number of verified violations
///  2. 3 or more violations = "Repeat Offender"
///  3. the admin can view the full violation history of a plate
class OffenderViewModel extends ChangeNotifier {
  final OffenderRepo _offenderRepo;

  OffenderViewModel({required OffenderRepo offenderRepo})
      : _offenderRepo = offenderRepo;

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

  PlateHistory? _history;

  PlateHistory? get history => _history;

  Future<void> loadHistory(String plateNumber) async {
    if (ReportModel.plateKeyOf(plateNumber).length < 3) {
      setErrorMessage("Enter a valid number plate");
      return;
    }
    setLoading(true);
    setErrorMessage(null);
    _history = null;
    try {
      _history = await _offenderRepo.getPlateHistory(plateNumber);
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }

  void clear() {
    _history = null;
    _error = "";
    notifyListeners();
  }

  /// US-19.1 on the dashboard: verified violations per plate in a list.
  static Map<String, int> countByPlate(List<ReportModel> reports) {
    final counts = <String, int>{};
    for (final r in reports) {
      final key = r.plateKey;
      if (key == null || key.isEmpty) continue;
      if (!PlateHistory.isVerifiedViolation(r)) continue;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }
}
