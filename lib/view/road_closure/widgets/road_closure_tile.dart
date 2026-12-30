import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-39: one road closure with its dates and alerted wards.
class RoadClosureTile extends StatelessWidget {
  final RoadClosureModel closure;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const RoadClosureTile({super.key, required this.closure, this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('d MMM yyyy');
    final active = closure.isActive;
    final started = closure.hasStarted;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.block, color: AppColors.danger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      closure.roadName,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                    ),
                  ),
                  Pill(
                    !active ? "Ended" : (started ? "Closed now" : "Upcoming"),
                    color: !active
                        ? AppColors.textGrey
                        : (started ? AppColors.danger : AppColors.warning),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(closure.reason),
              const SizedBox(height: 4),
              Text(
                "${format.format(closure.startDate)} - ${format.format(closure.endDate)}",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                "${tr("Ward")} ${closure.ward} · ${tr("Alerted wards")}: ${closure.nearbyWards.join(', ')}",
                style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
              ),
              if (onDelete != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(tr("Remove")),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
