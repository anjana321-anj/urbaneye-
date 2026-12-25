import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/services/connectivity_service.dart';

class ReportViewModel extends ChangeNotifier {
  final ReportRepo _reportRepo;
  final ImagePicker _picker = ImagePicker();

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  File? _reopenPhoto;
  File? get reopenPhoto => _reopenPhoto;

  ReportViewModel({required ReportRepo reportRepo}) : _reportRepo = reportRepo;

  void clearReopen() {
    _reopenPhoto = null;
    notifyListeners();
  }

  Future<void> pickReopenPhoto() async {
    final x = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (x != null) {
      _reopenPhoto = File(x.path);
      notifyListeners();
    }
  }

  Future<bool> submitReport(ReportDraft draft, UserModel user) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final online = await ConnectivityService.isOnline();
      if (online) {
        await _reportRepo.submitReport(draft, user);
      } else {
        await _reportRepo.saveReportOffline(draft);
      }
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      try {
        await _reportRepo.saveReportOffline(draft);
        _loading = false;
        notifyListeners();
        return true;
      } catch (err) {
        _error = err.toString().replaceAll("Exception: ", "");
        _loading = false;
        notifyListeners();
        return false;
      }
    }
  }

  Future<bool> reopen(ReportModel report, String reason, UserModel user) async {
    if (_reopenPhoto == null) {
      _error = "A new photo is required to reopen the issue.";
      notifyListeners();
      return false;
    }
    if (reason.trim().isEmpty) {
      _error = "Please provide a reason for reopening.";
      notifyListeners();
      return false;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _reportRepo.reopenReport(report, reason, _reopenPhoto!, user);
      _reopenPhoto = null;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll("Exception: ", "");
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> rateResolution(
      ReportModel report, int rating, String feedback, UserModel user) async {
    if (rating < 1 || rating > 5) {
      _error = "Please select a rating between 1 and 5 stars.";
      notifyListeners();
      return false;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _reportRepo.rateResolutionQuality(report, rating, feedback, user);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll("Exception: ", "");
      _loading = false;
      notifyListeners();
      return false;
    }
  }
}
