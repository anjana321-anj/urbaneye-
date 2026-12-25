import 'package:flutter/material.dart';
import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/offline_repo.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/services/auto_sync_service.dart';
import 'package:urban_eye/services/connectivity_service.dart';

class OfflineViewModel extends ChangeNotifier {
  final OfflineRepo _offlineRepo;
  final ReportRepo _reportRepo;

  bool _loading = false;
  bool get loading => _loading;

  List<PendingReport> _pendingReports = [];
  List<PendingReport> get pendingReports => _pendingReports;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  OfflineViewModel({required OfflineRepo offlineRepo, required ReportRepo reportRepo})
      : _offlineRepo = offlineRepo,
        _reportRepo = reportRepo {
    checkConnectivity();
    loadPending();
  }

  Future<void> checkConnectivity() async {
    _isOnline = await ConnectivityService.isOnline();
    notifyListeners();
  }

  Future<void> loadPending() async {
    _loading = true;
    notifyListeners();
    _pendingReports = await _offlineRepo.fetchPending();
    _loading = false;
    notifyListeners();
  }

  Future<void> syncNow(UserModel user) async {
    _loading = true;
    notifyListeners();
    await AutoSyncService.syncPendingReports(_reportRepo, user);
    await loadPending();
    _loading = false;
    notifyListeners();
  }
}
