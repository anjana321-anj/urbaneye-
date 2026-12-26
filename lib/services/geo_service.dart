import 'dart:math';

/// Distance helper used by the flood-prone areas (US-45).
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
}
