import 'package:intl/intl.dart';

/// US-07: Formats timestamp and geolocation metadata for image/video watermarking.
class WatermarkService {
  /// Formats current date and time for Nepali municipal timestamp watermark.
  static String formatTimestamp(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  /// Formats GPS coordinates into standard readable location string.
  static String formatCoordinates(double latitude, double longitude, {int? ward}) {
    final latStr = latitude.toStringAsFixed(5);
    final lngStr = longitude.toStringAsFixed(5);
    if (ward != null && ward > 0) {
      return 'Ward $ward ($latStr, $lngStr)';
    }
    return '$latStr, $lngStr';
  }

  /// Generates complete watermark label text.
  static String generateWatermarkText({
    required DateTime dateTime,
    required double latitude,
    required double longitude,
    int? ward,
  }) {
    final time = formatTimestamp(dateTime);
    final loc = formatCoordinates(latitude, longitude, ward: ward);
    return 'URBAN EYE | $time | $loc';
  }
}
