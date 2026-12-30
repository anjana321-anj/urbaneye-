import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-39 Road closure and repair alerts.
/// Posted by the Road Admin; citizens of the nearby wards are notified
/// (Cloud Function `roadClosureAlert`) and the road is shown on the city
/// map until the end date.
class RoadClosureModel {
  String id;
  String roadName;
  String reason;
  DateTime startDate;
  DateTime endDate;
  double latitude;
  double longitude;
  int ward;
  List<int> nearbyWards; // wards that receive the alert
  String createdBy;
  String createdByName;
  DateTime createdAt;

  RoadClosureModel({
    required this.id,
    required this.roadName,
    required this.reason,
    required this.startDate,
    required this.endDate,
    required this.latitude,
    required this.longitude,
    required this.ward,
    required this.nearbyWards,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
  });

  /// Shown on the map until the end of the end date (US-39.3).
  bool get isActive => DateTime.now().isBefore(_endOfDay(endDate));

  bool get hasStarted => !DateTime.now().isBefore(startDate);

  static DateTime _endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day).add(const Duration(days: 1));

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roadName': roadName,
      'reason': reason,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'latitude': latitude,
      'longitude': longitude,
      'ward': ward,
      'nearbyWards': nearbyWards,
      'createdBy': createdBy,
      'createdByName': createdByName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory RoadClosureModel.fromMap(Map<String, dynamic> map) {
    return RoadClosureModel(
      id: map['id'] as String? ?? '',
      roadName: map['roadName'] as String? ?? '',
      reason: map['reason'] as String? ?? '',
      startDate: readDate(map['startDate']) ?? DateTime.now(),
      endDate: readDate(map['endDate']) ?? DateTime.now(),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      ward: (map['ward'] as num?)?.toInt() ?? 0,
      nearbyWards: (map['nearbyWards'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      createdBy: map['createdBy'] as String? ?? '',
      createdByName: map['createdByName'] as String? ?? '',
      createdAt: readDate(map['createdAt']) ?? DateTime.now(),
    );
  }
}
