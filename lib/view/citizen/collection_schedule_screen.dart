import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/services/local_notification_service.dart';

/// US-26: Citizen view for waste collection schedules & reminder settings.
class CollectionScheduleScreen extends StatefulWidget {
  final int ward;

  const CollectionScheduleScreen({super.key, this.ward = 4});

  @override
  State<CollectionScheduleScreen> createState() => _CollectionScheduleScreenState();
}

class _CollectionScheduleScreenState extends State<CollectionScheduleScreen> {
  bool _remindersEnabled = true;

  late final ScheduleModel _schedule = ScheduleModel(
    ward: widget.ward,
    slots: [
      CollectionSlot(dayName: "Monday", weekdayNumber: 1, timeSlot: "07:00 AM - 09:00 AM", wasteType: "Organic Waste"),
      CollectionSlot(dayName: "Wednesday", weekdayNumber: 3, timeSlot: "07:00 AM - 09:00 AM", wasteType: "Recyclables (Plastic/Paper)"),
      CollectionSlot(dayName: "Saturday", weekdayNumber: 6, timeSlot: "08:00 AM - 10:00 AM", wasteType: "General & Hazardous"),
    ],
  );

  void _toggleReminders(bool value) async {
    setState(() => _remindersEnabled = value);
    if (value) {
      await LocalNotificationService.scheduleCollectionReminders(_schedule);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Collection reminders set for 7:00 AM on pickup days.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ward ${widget.ward} Waste Schedule")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text("7:00 AM Collection Reminders"),
            subtitle: const Text("Receive notifications before pickup trucks arrive"),
            value: _remindersEnabled,
            onChanged: _toggleReminders,
            activeColor: AppColors.primary,
          ),
          const Divider(),
          const SizedBox(height: 8),
          const Text("Weekly Pickup Timetable", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._schedule.slots.map(
            (slot) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withAlpha(30),
                  child: Text(slot.dayName.substring(0, 3)),
                ),
                title: Text("${slot.dayName} (${slot.timeSlot})"),
                subtitle: Text("Type: ${slot.wasteType}"),
                trailing: const Icon(Icons.alarm_on, color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
