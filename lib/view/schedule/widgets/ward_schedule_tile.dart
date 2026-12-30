import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/schedule_model.dart';

/// Ward row in the Waste Admin schedule list.
class WardScheduleTile extends StatelessWidget {
  final int ward;
  final ScheduleModel? schedule;
  final VoidCallback onTap;

  const WardScheduleTile({
    super.key,
    required this.ward,
    required this.schedule,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final slots = schedule?.slots ?? <ScheduleSlot>[];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.success.withValues(alpha: 0.12),
          child: Text(
            "$ward",
            style: const TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text("${tr("Ward")} $ward"),
        subtitle: Text(
          slots.isEmpty
              ? "No schedule yet"
              : slots.map((e) => "${e.day.substring(0, 3)} ${e.timeSlot}").join(" · "),
        ),
        trailing: const Icon(Icons.edit_outlined),
        onTap: onTap,
      ),
    );
  }
}
