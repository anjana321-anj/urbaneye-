import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/schedule_model.dart';

/// One weekday row: truck icon + time slot, or "No collection".
class DayScheduleTile extends StatelessWidget {
  final String day;
  final List<ScheduleSlot> slots;
  final bool isToday;

  const DayScheduleTile({
    super.key,
    required this.day,
    required this.slots,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final hasCollection = slots.isNotEmpty;
    return Card(
      color: isToday && hasCollection
          ? AppColors.success.withValues(alpha: 0.08)
          : Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          hasCollection ? Icons.local_shipping_outlined : Icons.remove_circle_outline,
          color: hasCollection ? AppColors.success : AppColors.textGrey,
        ),
        title: Text(
          isToday ? "${tr(day)}  (${tr("today")})" : tr(day),
          style: TextStyle(fontWeight: isToday ? FontWeight.w800 : FontWeight.w600),
        ),
        trailing: Text(
          hasCollection ? slots.map((s) => s.timeSlot).join("\n") : tr("No collection"),
          textAlign: TextAlign.right,
          style: TextStyle(
            color: hasCollection ? AppColors.textDark : AppColors.textGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
