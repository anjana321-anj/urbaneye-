/// US-26: Collection day slot model.
class CollectionSlot {
  final String dayName;
  final int weekdayNumber; // 1 (Mon) - 7 (Sun)
  final String timeSlot; // e.g. "07:00 AM - 09:00 AM"
  final String wasteType; // Organic, Recyclable, Hazardous

  CollectionSlot({
    required this.dayName,
    required this.weekdayNumber,
    required this.timeSlot,
    required this.wasteType,
  });

  Map<String, dynamic> toMap() => {
        'dayName': dayName,
        'weekdayNumber': weekdayNumber,
        'timeSlot': timeSlot,
        'wasteType': wasteType,
      };

  factory CollectionSlot.fromMap(Map<String, dynamic> map) => CollectionSlot(
        dayName: map['dayName'] ?? '',
        weekdayNumber: map['weekdayNumber'] ?? 1,
        timeSlot: map['timeSlot'] ?? '',
        wasteType: map['wasteType'] ?? 'General',
      );
}

class ScheduleModel {
  final int ward;
  final List<CollectionSlot> slots;

  ScheduleModel({required this.ward, required this.slots});

  Map<String, dynamic> toMap() => {
        'ward': ward,
        'slots': slots.map((s) => s.toMap()).toList(),
      };

  factory ScheduleModel.fromMap(Map<String, dynamic> map) => ScheduleModel(
        ward: map['ward'] ?? 1,
        slots: (map['slots'] as List? ?? [])
            .map((s) => CollectionSlot.fromMap(s as Map<String, dynamic>))
            .toList(),
      );
}
