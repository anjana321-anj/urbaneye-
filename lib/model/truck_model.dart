import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/user_model.dart';

/// One stop of the truck route drawn by the Waste Admin (US-28).
class RoutePoint {
  final double latitude;
  final double longitude;

  const RoutePoint(this.latitude, this.longitude);

  Map<String, dynamic> toMap() => {'lat': latitude, 'lng': longitude};

  factory RoutePoint.fromMap(Map<String, dynamic> map) => RoutePoint(
        (map['lat'] as num?)?.toDouble() ?? 0,
        (map['lng'] as num?)?.toDouble() ?? 0,
      );
}

/// US-27: garbage truck with its route (wards) and live position.
/// The driver's phone shares the position while on duty; a Cloud Function
/// notifies citizens of the route wards when the truck is ~1 km / 10 min away.
/// US-28 (Sprint 6): the route drawn on the map, working hours (GPS is
/// shared only inside them) and live tracking for citizens.
class TruckModel {
  String id;
  String truckNumber; // e.g. "BA 2 KHA 1234"
  List<int> routeWards;
  bool onDuty;
  String? driverId;
  String? driverName;
  String? tripId; // new id every time duty starts (one alert per trip)
  double? latitude;
  double? longitude;
  double speed; // metres per second, from GPS
  DateTime? updatedAt;
  List<RoutePoint> routePoints; // US-28 route drawn by the Waste Admin
  String workStart; // US-28.2 "06:00"
  String workEnd; // "18:00"

  TruckModel({
    required this.id,
    required this.truckNumber,
    required this.routeWards,
    this.onDuty = false,
    this.driverId,
    this.driverName,
    this.tripId,
    this.latitude,
    this.longitude,
    this.speed = 0,
    this.updatedAt,
    this.routePoints = const [],
    this.workStart = AppRules.defaultWorkStart,
    this.workEnd = AppRules.defaultWorkEnd,
  });

  static int _minutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  /// US-28.2: GPS is shared only during working hours.
  bool isWorkingTime(DateTime time) {
    final now = time.hour * 60 + time.minute;
    return now >= _minutes(workStart) && now < _minutes(workEnd);
  }

  /// On duty and sent a position in the last few minutes.
  bool get isLive =>
      onDuty &&
      latitude != null &&
      longitude != null &&
      updatedAt != null &&
      DateTime.now().difference(updatedAt!).inMinutes < AppRules.truckStaleMinutes;

  String get workingHours => "$workStart - $workEnd";

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'truckNumber': truckNumber,
      'routeWards': routeWards,
      'onDuty': onDuty,
      'driverId': driverId,
      'driverName': driverName,
      'tripId': tripId,
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed,
      'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
      'routePoints': routePoints.map((p) => p.toMap()).toList(),
      'workStart': workStart,
      'workEnd': workEnd,
    };
  }

  factory TruckModel.fromMap(Map<String, dynamic> map) {
    return TruckModel(
      id: map['id'] as String? ?? '',
      truckNumber: map['truckNumber'] as String? ?? '',
      routeWards: (map['routeWards'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      onDuty: map['onDuty'] as bool? ?? false,
      driverId: map['driverId'] as String?,
      driverName: map['driverName'] as String?,
      tripId: map['tripId'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      speed: (map['speed'] as num?)?.toDouble() ?? 0,
      updatedAt: readDate(map['updatedAt']),
      routePoints: (map['routePoints'] as List<dynamic>? ?? [])
          .map((e) => RoutePoint.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      workStart: map['workStart'] as String? ?? AppRules.defaultWorkStart,
      workEnd: map['workEnd'] as String? ?? AppRules.defaultWorkEnd,
    );
  }
}
