import 'package:flutter_test/flutter_test.dart';
import 'package:urbaneye/models/collection_schedule.dart';

void main() {
  const sun = ScheduleSlot(day: 'Sunday', startTime: '07:00', endTime: '09:00');
  const wedLate = ScheduleSlot(day: 'Wednesday', startTime: '16:00', endTime: '17:00');
  const wedEarly = ScheduleSlot(day: 'Wednesday', startTime: '06:30', endTime: '08:00');

  test('US-25 weekday mapping', () {
    expect(sun.weekday, DateTime.sunday);
    expect(const ScheduleSlot(day: 'Monday', startTime: '07:00', endTime: '08:00').weekday, DateTime.monday);
    expect(wedLate.weekday, DateTime.wednesday);
  });

  test('US-25 slots are sorted by day then start time', () {
    const s = CollectionSchedule(ward: 4, slots: [wedLate, sun, wedEarly]);
    expect(s.sorted, [sun, wedEarly, wedLate]);
    expect(s.slotsOn('Wednesday'), [wedEarly, wedLate]);
    expect(s.collectsOn(DateTime(2026, 12, 9)), true); // a Wednesday
    expect(s.collectsOn(DateTime(2026, 12, 8)), false); // a Tuesday
  });

  test('US-25 validation: end after start, no overlaps', () {
    expect(CollectionSchedule.validate([sun, wedEarly, wedLate]), isNull);
    expect(CollectionSchedule.validate([const ScheduleSlot(day: 'Friday', startTime: '09:00', endTime: '08:00')]),
        contains('end time'));
    expect(CollectionSchedule.validate([wedEarly, const ScheduleSlot(day: 'Wednesday', startTime: '07:30', endTime: '09:00')]),
        contains('overlap'));
  });

  test('US-25 map round trip and document id', () {
    final s = CollectionSchedule.fromMap({'ward': 7, 'slots': [sun.toMap()], 'updatedBy': 'Waste Admin'});
    expect(s.ward, 7);
    expect(s.slots.single.label, '07:00 - 09:00');
    expect(CollectionSchedule.docId(7), 'ward_7');
  });
}
