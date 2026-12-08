import 'package:cloud_firestore/cloud_firestore.dart';

/// US-25: one garbage collection slot in a ward (day + time window).
class ScheduleSlot {
  final String day; // Sunday .. Saturday
  final String startTime; // "07:00" (24h)
  final String endTime; // "09:00" (24h)

  const ScheduleSlot({required this.day, required this.startTime, required this.endTime});

  static const weekDays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

  /// Dart weekday number (Monday = 1 ... Sunday = 7).
  int get weekday {
    final i = weekDays.indexOf(day);
    return i == 0 ? DateTime.sunday : i;
  }

  /// Minutes since midnight, used for sorting and validation.
  static int minutes(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  String get label => '$startTime - $endTime';

  ScheduleSlot copyWith({String? day, String? startTime, String? endTime}) =>
      ScheduleSlot(day: day ?? this.day, startTime: startTime ?? this.startTime, endTime: endTime ?? this.endTime);

  Map<String, dynamic> toMap() => {'day': day, 'startTime': startTime, 'endTime': endTime};

  factory ScheduleSlot.fromMap(Map<String, dynamic> m) => ScheduleSlot(
        day: m['day'] ?? 'Sunday',
        startTime: m['startTime'] ?? '07:00',
        endTime: m['endTime'] ?? '09:00',
      );
}

/// US-25: the weekly collection schedule of one ward.
/// Stored as `collection_schedules/ward_<n>`.
class CollectionSchedule {
  final int ward;
  final List<ScheduleSlot> slots;
  final String updatedBy;
  final DateTime? updatedAt;

  const CollectionSchedule({required this.ward, required this.slots, this.updatedBy = '', this.updatedAt});

  static String docId(int ward) => 'ward_$ward';

  /// Slots ordered Sunday -> Saturday, then by start time.
  List<ScheduleSlot> get sorted => [...slots]
    ..sort((a, b) {
      final d = ScheduleSlot.weekDays.indexOf(a.day).compareTo(ScheduleSlot.weekDays.indexOf(b.day));
      return d != 0 ? d : ScheduleSlot.minutes(a.startTime).compareTo(ScheduleSlot.minutes(b.startTime));
    });

  List<ScheduleSlot> slotsOn(String day) => sorted.where((s) => s.day == day).toList();

  bool collectsOn(DateTime date) => slots.any((s) => s.weekday == date.weekday);

  /// Returns an error message, or null when every slot is valid:
  /// end after start and no overlapping windows on the same day.
  static String? validate(List<ScheduleSlot> slots) {
    for (final s in slots) {
      if (ScheduleSlot.minutes(s.endTime) <= ScheduleSlot.minutes(s.startTime)) {
        return '${s.day}: end time must be after start time';
      }
    }
    for (var i = 0; i < slots.length; i++) {
      for (var j = i + 1; j < slots.length; j++) {
        final a = slots[i], b = slots[j];
        if (a.day == b.day &&
            ScheduleSlot.minutes(a.startTime) < ScheduleSlot.minutes(b.endTime) &&
            ScheduleSlot.minutes(b.startTime) < ScheduleSlot.minutes(a.endTime)) {
          return '${a.day}: time slots overlap';
        }
      }
    }
    return null;
  }

  Map<String, dynamic> toMap() => {
        'ward': ward,
        'slots': sorted.map((s) => s.toMap()).toList(),
        'updatedBy': updatedBy,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory CollectionSchedule.fromMap(Map<String, dynamic> m) => CollectionSchedule(
        ward: (m['ward'] as num?)?.toInt() ?? 0,
        slots: List<Map<String, dynamic>>.from((m['slots'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)))
            .map(ScheduleSlot.fromMap)
            .toList(),
        updatedBy: m['updatedBy'] ?? '',
        updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
      );
}
