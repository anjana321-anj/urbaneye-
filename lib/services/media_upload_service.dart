import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// US-05: Handles picking photos and videos for waste and infrastructure reports.
class MediaUploadService {
  final ImagePicker _picker = ImagePicker();

  /// Picks a photo from camera or gallery.
  Future<File?> pickPhoto({ImageSource source = ImageSource.camera}) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      if (file == null) return null;
      return File(file.path);
    } catch (e) {
      debugPrint('Error picking photo: $e');
      return null;
    }
  }

  /// Picks a short video (max 30s) from camera or gallery.
  Future<File?> pickVideo({ImageSource source = ImageSource.camera}) async {
    try {
      final XFile? file = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 30),
      );
      if (file == null) return null;
      return File(file.path);
    } catch (e) {
      debugPrint('Error picking video: $e');
      return null;
    }
  }
}
