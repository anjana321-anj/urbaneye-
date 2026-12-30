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

  /// US-20.3: is the tapped point inside a no-parking zone?
  /// Ray casting on [lat, lng] pairs (good for small city areas).
  static bool pointInPolygon(double lat, double lng, List<List<double>> polygon) {
    if (polygon.length < 3) return false;
    bool inside = false;
    for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final yi = polygon[i][0], xi = polygon[i][1];
      final yj = polygon[j][0], xj = polygon[j][1];
      final crosses = (yi > lat) != (yj > lat) &&
          lng < (xj - xi) * (lat - yi) / (yj - yi) + xi;
      if (crosses) inside = !inside;
    }
    return inside;
  }

  static String formatDistance(double meters) {
    if (meters < 1000) return "${meters.round()} m";
    return "${(meters / 1000).toStringAsFixed(1)} km";
  }
}
