import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/services/reminder_snooze_service.dart';

void main() {
  group('Collection Reminder Tests', () {
    test('snooze adds 15 minutes to current time', () {
      final now = DateTime(2026, 12, 10, 7, 0);
      final snoozed = ReminderSnoozeService.calculateSnoozeTime(now, minutes: 15);
      expect(snoozed, equals(DateTime(2026, 12, 10, 7, 15)));
    });

    test('schedule model holds ward slots properly', () {
      final sched = ScheduleModel(
        ward: 4,
        slots: [
          CollectionSlot(dayName: 'Monday', weekdayNumber: 1, timeSlot: '07:00 AM', wasteType: 'Organic'),
        ],
      );
      expect(sched.ward, equals(4));
      expect(sched.slots.first.weekdayNumber, equals(1));
    });
  });
}
