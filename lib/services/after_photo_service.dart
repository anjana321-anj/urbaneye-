import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/after_photo.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/services/location_service.dart';

/// US-57: the "after" photo is taken with the camera and must be taken
/// within 100 m of the report location.
class AfterPhotoService {
  static final ImagePicker _picker = ImagePicker();

  /// Returns null if the user cancels the camera.
  /// Throws a readable message if the phone is too far from the report.
  static Future<AfterPhoto?> captureNear(ReportModel report) async {
    final here = await LocationService.getCurrentLocation();
    final distance = LocationService.distanceInMeters(
      here.latitude,
      here.longitude,
      report.latitude,
      report.longitude,
    );
    if (distance > AppRules.afterPhotoMaxMeters) {
      throw Exception(
          "You are ${distance.round()} m away. The after photo must be taken within ${AppRules.afterPhotoMaxMeters.round()} m of the report.");
    }

    final x = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
      maxWidth: 1920,
    );
    if (x == null) return null;

    return AfterPhoto(
      file: File(x.path),
      latitude: here.latitude,
      longitude: here.longitude,
      distanceMeters: distance,
    );
  }
}
