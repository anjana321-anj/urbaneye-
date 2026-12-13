import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:urban_eye/model/user_model.dart';

/// US-25: garbage collection slot (day + time window).
class ScheduleSlot {
  String day; // Sunday .. Saturday
  String startTime; // "07:00"
  String endTime; // "09:00"

  ScheduleSlot({
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  static const List<String> weekDays = [
    "Sunday",
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
  ];

  /// Dart weekday number (Monday = 1 ... Sunday = 7).
  int get weekdayNumber {
    final index = weekDays.indexOf(day);
    return index == 0 ? DateTime.sunday : index;
  }

  String get timeSlot => "$startTime - $endTime";

  Map<String, dynamic> toMap() {
    return {'day': day, 'startTime': startTime, 'endTime': endTime};
  }

  factory ScheduleSlot.fromMap(Map<String, dynamic> map) {
    return ScheduleSlot(
      day: map['day'] as String? ?? 'Sunday',
      startTime: map['startTime'] as String? ?? '07:00',
      endTime: map['endTime'] as String? ?? '09:00',
    );
  }
}

/// US-25: one document per ward in `collection_schedules`.
class ScheduleModel {
  int ward;
  List<ScheduleSlot> slots;
  String updatedBy;
  DateTime updatedAt;

  ScheduleModel({
    required this.ward,
    required this.slots,
    required this.updatedBy,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'ward': ward,
      'slots': slots.map((s) => s.toMap()).toList(),
      'updatedBy': updatedBy,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      ward: (map['ward'] as num?)?.toInt() ?? 1,
      slots: (map['slots'] as List<dynamic>? ?? [])
          .map((e) => ScheduleSlot.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      updatedBy: map['updatedBy'] as String? ?? '',
      updatedAt: readDate(map['updatedAt']) ?? DateTime.now(),
    );
  }
}
