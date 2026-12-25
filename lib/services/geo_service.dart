import 'dart:math';

import 'package:urban_eye/constants/app_constants.dart';

/// Distance and arrival-time helpers used by the truck tracking (US-28),
/// road closures (US-39) and flood-prone areas (US-45).
class GeoService {
  /// Haversine distance in metres (pure Dart, also used in unit tests).
  static double distanceMeters(
      double lat1, double lng1, double lat2, double lng2) {
    const earthRadius = 6371000.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLng = rad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(rad(lat1)) * cos(rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return 2 * earthRadius * asin(sqrt(a));
  }

  /// Roads are not straight: the straight distance is multiplied by 1.3.
  static const double roadFactor = 1.3;

  /// US-28.3 estimated arrival in minutes (at least 1).
  static int etaMinutes(double meters, double speedMetersPerSecond) {
    final speed = speedMetersPerSecond > 1.5
        ? speedMetersPerSecond
        : AppRules.truckDefaultSpeed;
    final minutes = (meters * roadFactor) / speed / 60;
    return minutes < 1 ? 1 : minutes.round();
  }

  static String formatDistance(double meters) {
    if (meters < 1000) return "${meters.round()} m";
    return "${(meters / 1000).toStringAsFixed(1)} km";
  }
}
