import 'package:urban_eye/model/parking_zone_model.dart';

/// Geometry helpers for the US-20 no-parking zone polygons.
class ParkingZoneGeometry {
  /// Returns whether [lat], [lng] is inside a zone using ray casting.
  static bool contains(ParkingZoneModel zone, double lat, double lng) {
    final points = zone.points;
    if (points.length < 3) return false;

    var inside = false;
    for (var i = 0, j = points.length - 1; i < points.length; j = i++) {
      final yi = points[i].latitude;
      final xi = points[i].longitude;
      final yj = points[j].latitude;
      final xj = points[j].longitude;
      if ((yi > lat) != (yj > lat) &&
          lng < (xj - xi) * (lat - yi) / (yj - yi) + xi) {
        inside = !inside;
      }
    }
    return inside;
  }
}
