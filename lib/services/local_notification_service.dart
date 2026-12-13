import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/services/navigation_service.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';

/// Shows push messages while the app is open (US-63) and schedules the
/// 7:00 AM garbage collection reminders (US-26).
class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String updatesChannelId = "urban_eye_updates";
  static const String reminderChannelId = "urban_eye_collection";
  static const int reminderBaseId = 7000; // ids 7000..7006 = weekdays

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kathmandu'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        openReport(response.payload);
      },
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// US-63: tapping a notification opens the report.
  static void openReport(String? reportId) {
    if (reportId == null || reportId.isEmpty) return;
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => ReportDetailScreen(reportId: reportId)),
    );
  }

  static Future<void> show({
    required String title,
    required String body,
    String? reportId,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        updatesChannelId,
        "Report updates",
        channelDescription: "Status changes of your reports",
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: reportId,
    );
  }

  /// US-26: one weekly reminder at 7:00 AM for every collection day.
  static Future<void> scheduleCollectionReminders(ScheduleModel schedule) async {
    await cancelCollectionReminders();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        reminderChannelId,
        "Collection day reminder",
        channelDescription: "Reminds you to put out waste on collection day",
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (final slot in schedule.slots) {
      await _plugin.zonedSchedule(
        reminderBaseId + slot.weekdayNumber,
        "Garbage collection today",
        "Ward ${schedule.ward}: truck expected ${slot.timeSlot}. Please put out your waste on time.",
        _next7am(slot.weekdayNumber),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  static Future<void> cancelCollectionReminders() async {
    for (int day = 1; day <= 7; day++) {
      await _plugin.cancel(reminderBaseId + day);
    }
  }

  static tz.TZDateTime _next7am(int weekday) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      AppRules.reminderHour,
      AppRules.reminderMinute,
    );
    while (date.weekday != weekday || !date.isAfter(now)) {
      date = date.add(const Duration(days: 1));
    }
    return date;
  }
}
