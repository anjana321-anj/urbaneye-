import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/model/report_draft.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/services/location_service.dart';
import 'package:urban_eye/services/media_check_service.dart';
import 'package:urban_eye/services/ocr_service.dart';

/// Citizen reporting flow.
/// US-05 media, US-06 GPS, US-07 pin, US-08 category, US-09 anonymous,
/// US-11 tracking ID, US-13 edit/withdraw, US-16 OCR, US-17 violation type,
/// US-18 watermark (applied in the repo), US-24 waste type, US-37 severity
/// Sprint 5: US-44 water depth, US-49 unsafe construction,
/// US-50 confidential mode, US-62 reopen
/// Sprint 6: US-32 pole QR scan fills the pole ID and location
/// (US-10 offline saving is in OfflineViewModel)
/// Sprint 7: US-53 AI photo attached, US-38 AI road suggestion applied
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

  // ---------------- draft ----------------

  ReportDraft? _draft;

  ReportDraft? get draft => _draft;

  ReportModel? _editing; // US-13

  ReportModel? get editing => _editing;

  bool get isEditing => _editing != null;

  ReportModel? _lastSubmitted; // US-11 success screen

  ReportModel? get lastSubmitted => _lastSubmitted;

  void startDraft(String category) {
    _draft = ReportDraft(category: category);
    _editing = null;
    _plateNotFound = false;
    _locationError = null;
    _outsideBoundary = false;
    notifyListeners();
  }

  /// US-13: edit keeps the same tracking ID; new media is optional.
  void startEdit(ReportModel report) {
    final d = ReportDraft(category: report.category)
      ..subCategory = report.subCategory
      ..description = report.description
      ..latitude = report.latitude
      ..longitude = report.longitude
      ..address = report.address
      ..ward = report.ward
      ..isAnonymous = report.isAnonymous
      ..violationType = report.violationType
      ..plateNumber = report.plateNumber ?? ''
      ..wasteTypes = List<String>.from(report.wasteTypes)
      ..poleId = report.poleId ?? ''
      ..poleVerified = true
      ..severity = report.severity
      ..waterDepth = report.waterDepth
      ..isConfidential = report.isConfidential
      ..capturedAt = report.capturedAt;
    _draft = d;
    _editing = report;
    _plateNotFound = false;
    _locationError = null;
    _outsideBoundary = false;
    notifyListeners();
  }

  bool get isParking => _draft?.category == Categories.parking;

  // ---------------- US-05 media ----------------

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
      // Parking gallery photos keep their EXIF so their age can be checked
      // (US-18); the watermark step compresses them before upload.
      final keepOriginal = isParking && source == ImageSource.gallery;
      if (source == ImageSource.camera) {
        final x = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 75,
          maxWidth: 1920,
        );
        if (x != null) picked = [x];
      } else {
        picked = keepOriginal
            ? await _picker.pickMultiImage()
            : await _picker.pickMultiImage(imageQuality: 75, maxWidth: 1920);
      }
      if (picked.isEmpty) return;

      for (final x in picked.take(remaining)) {
        final file = File(x.path);

        if (!keepOriginal && await file.length() > AppRules.maxPhotoSizeBytes) {
          setErrorMessage("Each photo must be 5 MB or smaller");
          continue;
        }

        if (keepOriginal) {
          final takenAt = await MediaCheckService.photoTakenAt(file);
          if (takenAt == null ||
              DateTime.now().difference(takenAt).inHours >=
                  AppRules.parkingGalleryMaxAgeHours) {
            setErrorMessage(
                "Parking photos from the gallery must be taken within the last 24 hours. Use the camera instead.");
            continue;
          }
        }

        d.photos.add(file);
        if (d.photos.length == 1) d.capturedAt = DateTime.now();
      }
      if (picked.length > remaining) {
        setErrorMessage("Only ${AppRules.maxPhotos} photos are allowed");
      }
      notifyListeners();

      // US-16: read the number plate from the first parking photo
      if (isParking && d.photos.isNotEmpty && d.plateNumber.isEmpty) {
        await readPlate(d.photos.first);
      }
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

  // ---------------- US-16 OCR ----------------

  bool _ocrLoading = false;

  bool get ocrLoading => _ocrLoading;

  bool _plateNotFound = false;

  bool get plateNotFound => _plateNotFound;

  Future<void> readPlate(File photo) async {
    _ocrLoading = true;
    _plateNotFound = false;
    notifyListeners();
    final plate = await OcrService.readPlate(photo);
    _ocrLoading = false;
    if (plate == null || plate.isEmpty) {
      _plateNotFound = true;
    } else {
      _draft?.plateNumber = plate;
    }
    notifyListeners();
  }

  // ---------------- US-06 / US-07 location ----------------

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

  // ---------------- form setters ----------------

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

  void setViolationType(String? value) {
    _draft?.violationType = value;
    notifyListeners();
  }

  void setPlateNumber(String value) => _draft?.plateNumber = value;

  void setPoleId(String value) {
    final d = _draft;
    if (d == null) return;
    if (d.poleId != value) d.poleVerified = false;
    d.poleId = value;
  }

  /// US-32.1: a valid QR code / pole ID fills the pole ID and location.
  void applyPole(PoleModel pole) {
    final d = _draft;
    if (d == null) return;
    d.poleId = pole.poleId;
    d.poleVerified = true;
    _applyLocation(LocationResult(
      latitude: pole.latitude,
      longitude: pole.longitude,
      address: pole.address.isEmpty ? "${tr("Pole")} ${pole.poleId}" : pole.address,
      ward: pole.ward,
    ));
    notifyListeners();
  }

  /// US-53: the photo used for the AI category suggestion becomes the
  /// first photo of the report.
  void attachPhoto(File photo) {
    final d = _draft;
    if (d == null || d.photos.length >= AppRules.maxPhotos) return;
    d.photos.add(photo);
    d.capturedAt = DateTime.now();
    notifyListeners();
  }

  /// US-38: the user accepts the AI pothole suggestion.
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

  /// A typed pole ID that was not checked yet (checked before submit).
  bool get needsPoleCheck {
    final d = _draft;
    return d != null &&
        d.category == Categories.streetLight &&
        d.poleId.trim().isNotEmpty &&
        !d.poleVerified;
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

  // US-44 waterlogging depth
  void setWaterDepth(String? value) {
    _draft?.waterDepth = value;
    notifyListeners();
  }

  bool get isWaterlogging => _draft?.subCategory == Categories.waterlogging;

  // US-50 confidential whistleblower (construction reports only)
  void setConfidential(bool value) {
    _draft?.isConfidential = value;
    notifyListeners();
  }

  bool get canBeConfidential =>
      _draft?.category == Categories.construction && !isEditing;

  bool get willBeUrgent {
    final d = _draft;
    if (d == null) return false;
    return Categories.isUrgent(
      subCategory: d.subCategory,
      wasteTypes: d.wasteTypes,
      waterDepth: d.waterDepth,
    );
  }

  /// Returns the first problem with the form, or null when ready.
  String? validate() {
    final d = _draft;
    if (d == null) return "Choose a category first";
    if (!isEditing && !d.hasMedia) {
      return "Add at least one photo or video"; // US-05.3
    }
    if (d.subCategory.isEmpty) return "Choose a sub-category"; // US-08.3
    if (!d.hasLocation) return "Add the location of the problem"; // US-06
    if (d.ward == null) return "Select the ward number";
    if (d.category == Categories.parking && d.violationType == null) {
      return "Select the type of parking violation"; // US-17.2
    }
    if (d.category == Categories.road && d.severity == null) {
      return "Rate how serious the road damage is"; // US-37
    }
    if (d.subCategory == Categories.waterlogging && d.waterDepth == null) {
      return "Select how deep the water is"; // US-44
    }
    return null;
  }

  // ---------------- submit / edit / withdraw ----------------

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

  // ---------------- US-62 reopen ----------------

  File? _reopenPhoto;

  File? get reopenPhoto => _reopenPhoto;

  void clearReopen() {
    _reopenPhoto = null;
    notifyListeners();
  }

  /// A new photo is required to reopen; taken with the camera.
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

  // ---------------- my reports / tracking ----------------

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
