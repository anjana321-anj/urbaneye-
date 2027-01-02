import 'dart:async';

import 'package:flutter/material.dart';
import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/offline_repo.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/services/connectivity_service.dart';

/// US-10 Offline report saving with auto-sync
///  1. no internet -> the report is saved on the phone as "Pending upload"
///  2. when internet returns, saved reports are uploaded automatically
///  3. the user gets a confirmation after each successful upload
///  4. the original capture time and location are kept
class OfflineViewModel extends ChangeNotifier {
  final OfflineRepo _offlineRepo;
  final ReportRepo _reportRepo;

  OfflineViewModel({
    required OfflineRepo offlineRepo,
    required ReportRepo reportRepo,
  })  : _offlineRepo = offlineRepo,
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

  String _clean(Object e) => e.toString().replaceFirst("Exception: ", "");

  bool _online = true;

  bool get online => _online;

  List<PendingReport> _pending = [];

  List<PendingReport> get pending => _pending;

  bool _syncing = false;

  bool get syncing => _syncing;

  UserModel? _user;
  StreamSubscription<bool>? _connectionSub;

  /// Called for every report that was uploaded (US-10.3 confirmation).
  void Function(ReportModel report)? onUploaded;

  /// Starts watching the connection for this user (citizen dashboard).
  Future<void> start(UserModel user) async {
    _user = user;
    await loadPending();
    _online = await ConnectivityService.isOnline();
    notifyListeners();
    await _connectionSub?.cancel();
    _connectionSub = ConnectivityService.onlineChanges.listen((isOnline) {
      _online = isOnline;
      notifyListeners();
      if (isOnline) syncNow(); // US-10.2 automatic upload
    });
    if (_online) await syncNow();
  }

  Future<void> stop() async {
    await _connectionSub?.cancel();
    _connectionSub = null;
    _user = null;
    _pending = [];
  }

  Future<void> loadPending() async {
    final user = _user;
    if (user == null) return;
    _pending = await _offlineRepo.getPending(user.id);
    notifyListeners();
  }

  Future<bool> isOnline() async {
    _online = await ConnectivityService.isOnline();
    notifyListeners();
    return _online;
  }

  /// US-10.1: keeps the report on the phone with "Pending upload".
  Future<bool> saveOffline(ReportDraft draft, UserModel user) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _user ??= user;
      await _offlineRepo.savePending(draft, user.id);
      await loadPending();
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Uploads saved reports one by one, oldest first.
  Future<void> syncNow() async {
    final user = _user;
    if (user == null || _syncing) return;
    _syncing = true;
    notifyListeners();
    try {
      final items = await _offlineRepo.getPending(user.id);
      for (final item in items) {
        try {
          final report = await _reportRepo.submitReport(item.toDraft(), user);
          await _offlineRepo.removePending(item);
          onUploaded?.call(report);
        } catch (e) {
          item.lastError = _clean(e);
          await _offlineRepo.updatePending(item);
          if (ConnectivityService.isNetworkError(e)) break; // offline again
        }
      }
    } finally {
      _syncing = false;
      await loadPending();
    }
  }

  Future<void> deletePending(PendingReport item) async {
    await _offlineRepo.removePending(item);
    await loadPending();
  }

  @override
  void dispose() {
    _connectionSub?.cancel();
    super.dispose();
  }
}
