import 'package:cloud_firestore/cloud_firestore.dart';

/// A road closure or repair notice, stored in `road_alerts`.
class RoadAlertModel {
  static const String collection = 'road_alerts';
  static const String closure = 'Closure';
  static const String repair = 'Repair';

  final String id; // empty until saved
  final String type;
  final String roadName;
  final String description;
  final int ward;
  final DateTime startsAt;
  final DateTime endsAt;

  RoadAlertModel({
    this.id = '',
    required this.type,
    required this.roadName,
    required this.description,
    required this.ward,
    required this.startsAt,
    required this.endsAt,
  });

  bool get isExpired => DateTime.now().isAfter(endsAt);
  bool get isUpcoming => DateTime.now().isBefore(startsAt);

  Map<String, dynamic> toMap() => {
        'type': type,
        'roadName': roadName,
        'description': description,
        'ward': ward,
        'startsAt': Timestamp.fromDate(startsAt),
        'endsAt': Timestamp.fromDate(endsAt),
      };

  factory RoadAlertModel.fromMap(String id, Map<String, dynamic> map) {
    return RoadAlertModel(
      id: id,
      type: map['type'] as String? ?? repair,
      roadName: map['roadName'] as String? ?? '',
      description: map['description'] as String? ?? '',
      ward: (map['ward'] as num?)?.toInt() ?? 0,
      startsAt: (map['startsAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endsAt: (map['endsAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
