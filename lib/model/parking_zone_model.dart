import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-20 No-parking zone map layer.
/// A red area on the map (polygon) with a name and its rules, managed by
/// the Parking Admin.
class ParkingZoneModel {
  String id;
  String name;
  String rules; // e.g. "No parking 8 AM - 8 PM, towing applies"
  List<RoutePoint> points; // corners of the area, at least 3
  String updatedBy;
  DateTime updatedAt;

  ParkingZoneModel({
    required this.id,
    required this.name,
    required this.rules,
    required this.points,
    required this.updatedBy,
    required this.updatedAt,
  });

  /// Middle of the area, used for the label marker.
  RoutePoint get centre {
    double lat = 0, lng = 0;
    for (final p in points) {
      lat += p.latitude;
      lng += p.longitude;
    }
    return RoutePoint(lat / points.length, lng / points.length);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rules': rules,
      'points': points.map((p) => p.toMap()).toList(),
      'updatedBy': updatedBy,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ParkingZoneModel.fromMap(Map<String, dynamic> map) {
    return ParkingZoneModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      rules: map['rules'] as String? ?? '',
      points: (map['points'] as List<dynamic>? ?? [])
          .map((e) => RoutePoint.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      updatedBy: map['updatedBy'] as String? ?? '',
      updatedAt: readDate(map['updatedAt']) ?? DateTime.now(),
    );
  }
}
