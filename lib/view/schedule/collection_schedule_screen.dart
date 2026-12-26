import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/view/missed_pickup/widgets/missed_pickup_card.dart';
import 'package:urban_eye/view/schedule/widgets/day_schedule_tile.dart';
import 'package:urban_eye/view/schedule/widgets/reminder_switch_card.dart';
import 'package:urban_eye/view/schedule/widgets/schedule_shimmer.dart';
import 'package:urban_eye/view/truck/widgets/live_tracking_card.dart';
import 'package:urban_eye/view/truck/widgets/truck_alert_card.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Feature F04 - Waste Management (citizen side)
/// US-25 Collection days and times for my ward (ward from location)
/// US-26 7:00 AM reminder on collection days (on / off)
/// US-27 garbage truck arrival alert (Sprint 5)
/// US-28 live truck tracking, US-29 missed pickup complaint (Sprint 6)
class CollectionScheduleScreen extends StatefulWidget {
  const CollectionScheduleScreen({super.key});

  @override
  State<CollectionScheduleScreen> createState() =>
      _CollectionScheduleScreenState();
}

class _CollectionScheduleScreenState extends State<CollectionScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserViewModel>().currentUser;
      context.read<ScheduleViewModel>().loadForCitizen(user?.homeWard);
    });
  }

  Widget _scheduleList(ScheduleViewModel vm) {
    final slots = vm.schedule?.slots ?? <ScheduleSlot>[];
    if (vm.loading) return const ScheduleShimmer();
    if (vm.ward == null) {
      return const EmptyState(
        icon: Icons.location_searching,
        title: "Choose your ward",
        message: "We could not detect your ward. Pick it above.",
      );
    }
    if (slots.isEmpty) {
      return const EmptyState(
        icon: Icons.event_busy,
        title: "No schedule published yet",
        message: "The Waste Admin has not added a schedule for this ward.",
      );
    }
    final today = DateFormat('EEEE').format(DateTime.now());
    return Column(
      children: [
        for (final day in ScheduleSlot.weekDays)
          DayScheduleTile(
            day: day,
            slots: slots.where((s) => s.day == day).toList(),
            isToday: day == today,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScheduleViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Garbage collection")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WardDropdown(
            value: vm.ward,
            label: "Ward",
            onChanged: (ward) {
              if (ward != null) vm.loadForWard(ward);
            },
          ),
          if (vm.wardFromLocation)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: TText(
                "Ward detected from your location",
                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
            ),
          const SizedBox(height: 12),
          ReminderSwitchCard(value: vm.reminderOn, onChanged: vm.setReminder),
          const TruckAlertCard(), // US-27 (Sprint 5)
          const LiveTrackingCard(), // US-28 (Sprint 6)
          MissedPickupCard(schedule: vm.schedule, ward: vm.ward), // US-29
          const SectionTitle("Weekly schedule"),
          _scheduleList(vm),
        ],
      ),
    );
  }
}
