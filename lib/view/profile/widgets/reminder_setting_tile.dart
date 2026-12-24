import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-26.3: turn the 7:00 AM collection-day reminder on or off.
class ReminderSettingTile extends StatelessWidget {
  const ReminderSettingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleViewModel>();
    final user = context.read<UserViewModel>().currentUser;

    return SwitchListTile(
      secondary: const Icon(Icons.alarm),
      title: const TText("Collection day reminder"),
      subtitle: const TText("7:00 AM on your ward's collection days"),
      value: schedule.reminderOn,
      onChanged: (value) async {
        if (value && schedule.schedule == null && user?.homeWard != null) {
          await schedule.loadForWard(user!.homeWard!);
        }
        await schedule.setReminder(value);
      },
    );
  }
}
