import 'dart:io';

/// US-05: Validates media attachments (max 15MB for images, max 50MB for video).
class MediaValidatorService {
  static const int maxImageSizeBytes = 15 * 1024 * 1024;
  static const int maxVideoSizeBytes = 50 * 1024 * 1024;

  static bool isImageSizeValid(File file) {
    if (!file.existsSync()) return false;
    return file.lengthSync() <= maxImageSizeBytes;
  }

  static bool isVideoSizeValid(File file) {
    if (!file.existsSync()) return false;
    return file.lengthSync() <= maxVideoSizeBytes;
  }

  static String? validatePhoto(File? photo) {
    if (photo == null) return "A photo proof is required for waste reports.";
    if (!isImageSizeValid(photo)) {
      return "Photo file size exceeds 15MB limit.";
    }
    return null;
  }
}
