import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:urban_eye/model/schedule_model.dart';

/// US-26: Schedules weekly 7:00 AM collection day reminder notifications.
class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String reminderChannelId = "urban_eye_collection";
  static const int reminderBaseId = 7000;

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Kathmandu'));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Katmandu'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings);
  }

  /// US-26: Schedules 7:00 AM reminder for every garbage collection day.
  static Future<void> scheduleCollectionReminders(ScheduleModel schedule) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        reminderChannelId,
        "Waste Collection Reminder",
        channelDescription: "Reminds you on waste collection morning",
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (final slot in schedule.slots) {
      await _plugin.zonedSchedule(
        reminderBaseId + slot.weekdayNumber,
        "Waste Truck Collection Today",
        "Ward ${schedule.ward}: truck expected ${slot.timeSlot}. Please put out your ${slot.wasteType} waste.",
        _next7am(slot.weekdayNumber),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  static tz.TZDateTime _next7am(int weekday) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(tz.local, now.year, now.month, now.day, 7, 0);
    while (date.weekday != weekday || !date.isAfter(now)) {
      date = date.add(const Duration(days: 1));
    }
    return date;
  }
}
