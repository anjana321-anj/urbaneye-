import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-45 Flood-prone area map.
/// Two kinds of area:
///  - auto:  3+ waterlogging reports close together (worked out in the app)
///  - admin: added by the Water & Drainage Admin
/// When the admin removes an automatic area, a "hidden" document is saved
/// at that place so it is not shown again.
class FloodAreaModel {
  String id;
  String name;
  double latitude;
  double longitude;
  double radiusMeters;
  String source; // auto | admin
  int reportCount; // waterlogging reports inside (auto areas)
  bool hidden; // removed by the admin
  String? createdBy;
  DateTime createdAt;

  static const String auto = "auto";
  static const String admin = "admin";

  FloodAreaModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.source,
    this.reportCount = 0,
    this.hidden = false,
    this.createdBy,
    required this.createdAt,
  });

  bool get isAuto => source == auto;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'source': source,
      'reportCount': reportCount,
      'hidden': hidden,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory FloodAreaModel.fromMap(Map<String, dynamic> map) {
    return FloodAreaModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      radiusMeters: (map['radiusMeters'] as num?)?.toDouble() ?? 200,
      source: map['source'] as String? ?? admin,
      reportCount: (map['reportCount'] as num?)?.toInt() ?? 0,
      hidden: map['hidden'] as bool? ?? false,
      createdBy: map['createdBy'] as String?,
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
    );
  }
}
