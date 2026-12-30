import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:video_player/video_player.dart';

/// Checks used by the media picker:
///  - US-05 video must be 30 seconds or shorter
///  - US-18 gallery photos older than 24 hours are rejected for parking
class MediaCheckService {
  static Future<Duration?> videoDuration(File video) async {
    final controller = VideoPlayerController.file(video);
    try {
      await controller.initialize();
      return controller.value.duration;
    } catch (_) {
      return null;
    } finally {
      await controller.dispose();
    }
  }

  /// Reads the EXIF "DateTimeOriginal" of a photo; falls back to the file
  /// modified time when the photo has no EXIF data.
  static Future<DateTime?> photoTakenAt(File photo) async {
    try {
      final bytes = await photo.readAsBytes();
      final exif = img.decodeJpgExif(bytes);
      final raw = exif?.exifIfd['DateTimeOriginal']?.toString() ??
          exif?.imageIfd['DateTime']?.toString();
      if (raw != null && raw.length >= 19) {
        // EXIF format: "2026:12:08 10:20:30"
        final normal =
            "${raw.substring(0, 4)}-${raw.substring(5, 7)}-${raw.substring(8, 10)}T${raw.substring(11, 19)}";
        final parsed = DateTime.tryParse(normal);
        if (parsed != null) return parsed;
      }
    } catch (_) {}
    try {
      return await photo.lastModified();
    } catch (_) {
      return null;
    }
  }
}
