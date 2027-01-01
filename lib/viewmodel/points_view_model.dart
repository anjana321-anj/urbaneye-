import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/civic_badge.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/repository/user_repo.dart';

/// One report and the points it earned.
class PointsEntry {
  final ReportModel report;
  final int points;

  PointsEntry(this.report, this.points);
}

/// US-60 Civic points and badges
///  1. 10 points per verified report, 5 bonus points when resolved
///  2. badges unlock at 50, 200 and 500 points
///  3. rejected or fake reports earn no points
/// Points are added by ReportStatusHelper when an admin changes the status.
class PointsViewModel extends ChangeNotifier {
  final UserRepo _userRepo;
  final ReportRepo _reportRepo;

  PointsViewModel({required UserRepo userRepo, required ReportRepo reportRepo})
      : _userRepo = userRepo,
        _reportRepo = reportRepo;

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

  int _points = 0;

  int get points => _points;

  List<PointsEntry> _history = [];

  List<PointsEntry> get history => _history;

  List<CivicBadge> get unlocked => CivicBadge.unlocked(_points);

  CivicBadge? get nextBadge => CivicBadge.next(_points);

  double get progress => CivicBadge.progress(_points);

  /// Points one report earned (same rule as ReportStatusHelper).
  static int pointsFor(ReportModel r) =>
      (r.pointsVerified ? AppRules.pointsVerified : 0) +
      (r.pointsResolved ? AppRules.pointsResolvedBonus : 0);

  Future<void> load(String userId) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final user = await _userRepo.getUserById(userId);
      _points = user?.points ?? 0;
      final reports = await _reportRepo.getMyReports(userId);
      _history = reports
          .map((r) => PointsEntry(r, pointsFor(r)))
          .where((e) => e.points > 0)
          .toList();
    } on Exception catch (e) {
      setErrorMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      setLoading(false);
    }
  }
}
