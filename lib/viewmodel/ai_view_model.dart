import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urban_eye/model/ai_suggestion.dart';
import 'package:urban_eye/services/ai_vision_service.dart';

/// Feature F09 - Smart / AI (and F06 Road Condition)
/// US-53 AI auto-categorization: category suggested from the photo within
///       5 seconds; the user accepts or changes it.
/// US-38 AI pothole detection: sub-category + severity suggested from a
///       road photo within 5 seconds; the user accepts or changes it.
class AiViewModel extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();

  bool _analyzing = false;

  bool get analyzing => _analyzing;

  String? _error = "";

  String? get error => _error;

  setErrorMessage(String? value) {
    _error = value;
    notifyListeners();
  }

  // ---------------- US-53 category from a photo ----------------

  File? _photo;

  File? get photo => _photo;

  AiSuggestion? _category;

  AiSuggestion? get categorySuggestion => _category;

  void resetCategory() {
    _photo = null;
    _category = null;
    _error = "";
  }

  Future<void> pickAndSuggest(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 75, maxWidth: 1920);
    if (x == null) return;
    _photo = File(x.path);
    _category = null;
    _analyzing = true;
    notifyListeners();
    _category = await AiVisionService.suggestCategory(_photo!);
    _analyzing = false;
    notifyListeners();
  }

  // ---------------- US-38 pothole from a road photo ----------------

  AiSuggestion? _pothole;
  String? _potholePhotoPath;
  bool _potholeDismissed = false;

  AiSuggestion? get potholeSuggestion => _potholeDismissed ? null : _pothole;

  bool get potholeAnalyzing => _analyzing && _potholePhotoPath != null && _pothole == null;

  void resetPothole() {
    _pothole = null;
    _potholePhotoPath = null;
    _potholeDismissed = false;
  }

  void dismissPothole() {
    _potholeDismissed = true;
    notifyListeners();
  }

  /// Runs once per first road photo.
  Future<void> detectPothole(File photo) async {
    if (_potholePhotoPath == photo.path) return;
    _potholePhotoPath = photo.path;
    _pothole = null;
    _potholeDismissed = false;
    _analyzing = true;
    notifyListeners();
    _pothole = await AiVisionService.detectPothole(photo);
    _analyzing = false;
    notifyListeners();
  }
}
