import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/services/media_check_service.dart';

class ReportViewModel extends ChangeNotifier {
  final ReportRepo _reportRepo;
  final ImagePicker _picker = ImagePicker();

  ReportViewModel({required ReportRepo reportRepo}) : _reportRepo = reportRepo;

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

  ReportDraft? _draft;
  ReportDraft? get draft => _draft;

  ReportModel? _editing;
  ReportModel? get editing => _editing;
  bool get isEditing => _editing != null;

  ReportModel? _lastSubmitted;
  ReportModel? get lastSubmitted => _lastSubmitted;

  void startDraft(String category) {
    _draft = ReportDraft(category: category);
    _editing = null;
    _locationError = null;
    _outsideBoundary = false;
    notifyListeners();
  }

  void startEdit(ReportModel report) {
    final d = ReportDraft(category: report.category)
      ..subCategory = report.subCategory
      ..description = report.description
      ..latitude = report.latitude
      ..longitude = report.longitude
      ..address = report.address
      ..ward = report.ward
      ..isAnonymous = report.isAnonymous
      ..wasteTypes = List<String>.from(report.wasteTypes)
      ..severity = report.severity
      ..capturedAt = report.capturedAt;
    _draft = d;
    _editing = report;
    _locationError = null;
    _outsideBoundary = false;
    notifyListeners();
  }

  Future<void> addPhoto(ImageSource source) async {
    final d = _draft;
    if (d == null) return;
    setErrorMessage(null);
    if (d.video != null) {
      setErrorMessage("Remove the video first. A report has photos OR one video.");
      return;
    }
    final remaining = AppRules.maxPhotos - d.photos.length;
    if (remaining <= 0) {
      setErrorMessage("You can add up to ${AppRules.maxPhotos} photos");
      return;
    }

    try {
      List<XFile> picked = [];
      if (source == ImageSource.camera) {
        final x = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 75,
          maxWidth: 1920,
        );
        if (x != null) picked = [x];
      } else {
        picked = await _picker.pickMultiImage(imageQuality: 75, maxWidth: 1920);
      }
      if (picked.isEmpty) return;

      for (final x in picked.take(remaining)) {
        final file = File(x.path);

        if (await file.length() > AppRules.maxPhotoSizeBytes) {
          setErrorMessage("Each photo must be 5 MB or smaller");
          continue;
        }

        d.photos.add(file);
        if (d.photos.length == 1) d.capturedAt = DateTime.now();
      }
      if (picked.length > remaining) {
        setErrorMessage("Only ${AppRules.maxPhotos} photos are allowed");
      }
      notifyListeners();
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    }
  }

  Future<void> addVideo(ImageSource source) async {
    final d = _draft;
    if (d == null) return;
    setErrorMessage(null);
    if (d.photos.isNotEmpty) {
      setErrorMessage("Remove photos first. A report has photos OR one video.");
      return;
    }
    try {
      final x = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: AppRules.maxVideoSeconds),
      );
      if (x == null) return;
      final file = File(x.path);
      final duration = await MediaCheckService.videoDuration(file);
      if (duration != null &&
          duration.inMilliseconds > (AppRules.maxVideoSeconds + 1) * 1000) {
        setErrorMessage("Video must be ${AppRules.maxVideoSeconds} seconds or shorter");
        return;
      }
      d.video = file;
      d.capturedAt = DateTime.now();
      notifyListeners();
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    }
  }

  void removePhoto(int index) {
    _draft?.photos.removeAt(index);
    notifyListeners();
  }

  void removeVideo() {
    _draft?.video = null;
    notifyListeners();
  }

  bool _locationLoading = false;
  bool get locationLoading => _locationLoading;

  String? _locationError;
  String? get locationError => _locationError;

  bool _outsideBoundary = false;
  bool get outsideBoundary => _outsideBoundary;

  Future<void> detectLocation() async {
    final d = _draft;
    if (d == null) return;
    _locationLoading = true;
    _locationError = null;
    notifyListeners();
    try {
      final result = await LocationService.getCurrentLocation();
      _applyLocation(result);
    } on Exception catch (e) {
      _locationError = _clean(e);
    } finally {
      _locationLoading = false;
      notifyListeners();
    }
  }

  Future<void> setPinLocation(double lat, double lng) async {
    _locationLoading = true;
    notifyListeners();
    final result = await LocationService.reverseGeocode(lat, lng);
    _applyLocation(result);
    _locationLoading = false;
    notifyListeners();
  }

  void _applyLocation(LocationResult result) {
    final d = _draft;
    if (d == null) return;
    d.latitude = result.latitude;
    d.longitude = result.longitude;
    d.address = result.address;
    if (result.ward != null) d.ward = result.ward;
    _locationError = null;
    _outsideBoundary =
        !AppRules.isInsideMunicipality(result.latitude, result.longitude);
  }

  void setSubCategory(String value) {
    _draft?.subCategory = value;
    notifyListeners();
  }

  void setDescription(String value) => _draft?.description = value;

  void setWard(int? value) {
    _draft?.ward = value;
    notifyListeners();
  }

  void setAnonymous(bool value) {
    _draft?.isAnonymous = value;
    notifyListeners();
  }

  void attachPhoto(File photo) {
    final d = _draft;
    if (d == null || d.photos.length >= AppRules.maxPhotos) return;
    d.photos.add(photo);
    d.capturedAt = DateTime.now();
    notifyListeners();
  }

  void applyRoadSuggestion(String? subCategory, String? severity) {
    final d = _draft;
    if (d == null) return;
    if (subCategory != null &&
        Categories.byKey(d.category).subCategories.contains(subCategory)) {
      d.subCategory = subCategory;
    }
    if (severity != null) d.severity = severity;
    notifyListeners();
  }

  void toggleWasteType(String type) {
    final d = _draft;
    if (d == null) return;
    if (d.wasteTypes.contains(type)) {
      d.wasteTypes.remove(type);
    } else {
      d.wasteTypes.add(type);
    }
    notifyListeners();
  }

  void setSeverity(String? value) {
    _draft?.severity = value;
    notifyListeners();
  }

  bool get willBeUrgent {
    final d = _draft;
    if (d == null) return false;
    return Categories.isUrgent(
      subCategory: d.subCategory,
      wasteTypes: d.wasteTypes,
    );
  }

  String? validate() {
    final d = _draft;
    if (d == null) return "Choose a category first";
    if (!isEditing && !d.hasMedia) {
      return "Add at least one photo or video";
    }
    if (d.subCategory.isEmpty) return "Choose a sub-category";
    if (!d.hasLocation) return "Add the location of the problem";
    if (d.ward == null) return "Select the ward number";
    if (d.category == Categories.road && d.severity == null) {
      return "Rate how serious the road damage is";
    }
    return null;
  }

  Future<bool> submit(UserModel user) async {
    final problem = validate();
    if (problem != null) {
      setErrorMessage(problem);
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      if (isEditing) {
        await _reportRepo.editReport(_editing!, _draft!);
        _lastSubmitted = await _reportRepo.getReportById(_editing!.id);
      } else {
        _lastSubmitted = await _reportRepo.submitReport(_draft!, user);
      }
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> withdraw(ReportModel report, UserModel user) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      await _reportRepo.withdrawReport(report, user);
      await getMyReports(user.id);
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  File? _reopenPhoto;
  File? get reopenPhoto => _reopenPhoto;

  void clearReopen() {
    _reopenPhoto = null;
    notifyListeners();
  }

  Future<void> pickReopenPhoto() async {
    final x = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
      maxWidth: 1920,
    );
    if (x == null) return;
    _reopenPhoto = File(x.path);
    notifyListeners();
  }

  Future<bool> reopen(ReportModel report, String reason, UserModel user) async {
    if (reason.trim().length < 5) {
      setErrorMessage("Tell us why the problem is not fixed");
      return false;
    }
    if (_reopenPhoto == null) {
      setErrorMessage("Add a new photo of the problem");
      return false;
    }
    setLoading(true);
    setErrorMessage(null);
    try {
      await _reportRepo.reopenReport(report, reason, _reopenPhoto!, user);
      _reopenPhoto = null;
      return true;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  List<ReportModel> _myReports = [];
  List<ReportModel> get myReports => _myReports;

  Future<void> getMyReports(String userId) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      _myReports = await _reportRepo.getMyReports(userId);
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
    } finally {
      setLoading(false);
    }
  }

  Stream<ReportModel?> watchReport(String id) => _reportRepo.watchReport(id);

  Future<ReportModel?> searchByTrackingId(String trackingId) async {
    setLoading(true);
    setErrorMessage(null);
    try {
      final report = await _reportRepo.searchByTrackingId(trackingId);
      if (report == null) setErrorMessage("No report found with this tracking ID");
      return report;
    } on Exception catch (e) {
      setErrorMessage(_clean(e));
      return null;
    } finally {
      setLoading(false);
    }
  }
}