import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-27: garbage truck with its route (wards) and live position.
/// The driver's phone shares the position while on duty; a Cloud Function
/// notifies citizens of the route wards when the truck is ~1 km / 10 min away.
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
  });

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
    );
  }
}
